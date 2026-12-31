/// The build hook the runtime packages share.
///
/// There is one binaries package for the runtime, not two: `base` and `full`
/// are a user-define variant of it rather than separate packages. The work
/// lives here and each depending package is a few lines naming what it wants.
/// No package holds a binary: the library is fetched
/// from the release named for the package's own version, which is the ONNX
/// Runtime version.
library;

import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:code_assets/code_assets.dart';
import 'package:crypto/crypto.dart';
import 'package:hooks/hooks.dart';

import 'target.dart';

/// Declares the ONNX Runtime library for the target being built.
///
/// The variant comes from user-defines rather than from which package was
/// depended on, because exactly one may be installed and pub cannot express
/// that two packages are mutually exclusive:
///
/// ```yaml
/// hooks:
///   user_defines:
///     onnxruntime_binaries:
///       variant: full
/// ```
Future<void> installRuntime(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final variant = _variant(input);

    final code = input.config.code;
    final target = targetId(
      os: code.targetOS,
      architecture: code.targetArchitecture,
      iosSdk: code.targetOS == OS.iOS ? code.iOS.targetSdk : null,
      variant: variant,
    );

    final library = await _resolve(input, target, code.targetOS);
    if (library == null) return;

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'onnxruntime',
        linkMode: DynamicLoadingBundled(),
        file: library.uri,
      ),
    );
  });
}

/// The release tag a package version installs from.
///
/// Build metadata is dropped, and that is the whole point of it. A `+1` on a
/// binaries package means the same upstream binaries repackaged: a bad
/// archive, a missing library, a hook that resolved wrong. pub.dev will not
/// let a published version be replaced, so the fix ships as `1.29.0+1`, and
/// it has to keep pointing at `runtime-v1.29.0`, because there is no second
/// upstream release to point at.
///
/// Split rather than parsed. The version came out of a pubspec that pub has
/// already validated, and a regex here would be a second opinion about
/// something that is not in doubt.
String releaseTagFor(String version, {String component = 'runtime'}) =>
    '$component-v${version.split('+').first}';

/// The folder a package version caches its download in.
///
/// The full version, unlike [releaseTagFor]. A repackage exists because the
/// binaries changed under the same tag, so reusing the folder of the version
/// before it would keep the library it was published to replace.
String cacheFolderFor(String version, {String component = 'runtime'}) =>
    '$component-v${version.replaceFirst('+', '-')}';

/// The release this package installs from, named for its own version.
///
/// Every package here is versioned as the thing it contains, and the release it
/// downloads from is named the same way. The runtime packages carry the ONNX
/// Runtime version; each provider carries its own, because ONNX Runtime
/// versions its plugins separately and they outlive a runtime release. Nothing
/// is generated, and there is no second copy to drift.
String releaseTag(BuildInput input, {String component = 'runtime'}) =>
    releaseTagFor(_version(input), component: component);

String _cacheFolder(BuildInput input, {String component = 'runtime'}) =>
    cacheFolderFor(_version(input), component: component);

String _version(BuildInput input) {
  final pubspec = File.fromUri(input.packageRoot.resolve('pubspec.yaml'));
  final match = RegExp(
    r'^version:\s*(\d+\.\d+\.\d+\S*)\s*$',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());

  if (match == null) {
    throw StateError(
      '${input.packageName}: ${pubspec.path} has no version, so there is no '
      'way to tell which ONNX Runtime release to install.',
    );
  }
  return match.group(1)!;
}

/// Finds the library: a local build if one was configured, then a previous
/// download, then the release.
Future<File?> _resolve(BuildInput input, String target, OS os) async {
  final fileName = libraryFileName(os);

  final override = input.userDefines.path('local_build');
  if (override != null) {
    final file = File.fromUri(_asDirectory(override).resolve(fileName));
    if (file.existsSync()) return file;

    // Asking for a local build and not having one is a mistake, but failing
    // outright would also block `dart analyze` and the pure-Dart tests, which
    // is how someone gets far enough to build one.
    stderr.writeln(
      '${input.packageName}: local_build points at $override, which holds no '
      '$fileName. Expected a directory containing the shared library.\n'
      'Continuing without a native library.',
    );
    return null;
  }

  final tag = releaseTag(input);
  final folder = _cacheFolder(input);

  // Keyed by release, so bumping the package downloads that runtime rather
  // than reusing whatever the last one left here.
  final cached = File.fromUri(
    input.outputDirectoryShared.resolve('$folder/$target/$fileName'),
  );
  if (cached.existsSync()) return cached;

  return _download(
    url: assetUrl(releaseTag: tag, targetId: target),
    into: cached,
    fileName: fileName,
    target: target,
    package: input.packageName,
  );
}

const _timeout = Duration(seconds: 30);

Future<File> _download({
  required Uri url,
  required File into,
  required String fileName,
  required String target,
  required String package,
  List<String> companions = const [],
  bool siblings = false,
}) async {
  final client = HttpClient()..connectionTimeout = _timeout;
  final Uint8List archive;
  try {
    final response = await (await client.getUrl(url)).close();
    if (response.statusCode == HttpStatus.notFound) {
      throw StateError(
        '$package publishes no $target build at $url.\n'
        'Either that release does not exist yet, or it does not cover this '
        'target. Point the hook at your own build instead:\n'
        '\n'
        '  # pubspec.yaml\n'
        '  hooks:\n'
        '    user_defines:\n'
        '      $package:\n'
        '        local_build: path/to/directory/containing/$fileName\n',
      );
    }
    if (response.statusCode != HttpStatus.ok) {
      throw StateError(
        '$package could not download $url: '
        'HTTP ${response.statusCode}',
      );
    }
    final builder = BytesBuilder(copy: false);
    await response.forEach(builder.add);
    archive = builder.takeBytes();
  } on IOException catch (e) {
    throw StateError('$package could not download $url: $e');
  } finally {
    client.close(force: true);
  }

  await _verify(archive, url: url, package: package, client: null);

  into.parent.createSync(recursive: true);

  // Companions first, the library last, and the order is the point. Several
  // hook builds run concurrently against one shared cache directory, and the
  // check that reuses a cache asks whether the library is there. Writing the
  // library first opens a window where another build sees it, takes the cache,
  // and then fails because the neighbour it needs has not been written yet.
  // Writing it last makes its presence mean the whole set is present.
  //
  // A DT_NEEDED neighbour is not something the bundler follows, so it has to
  // be a file on disk here before it can be declared as an asset. Missed the
  // first time because local_build gets a directory that was untarred whole
  // and already had it, while the download path takes one file out of the
  // archive and drops the rest.
  if (siblings) {
    // Everything the archive holds, not just the named library, because some
    // components are a set. Licence files travel too: the archives carry them
    // because redistribution is conditional on it, so dropping them on the
    // consumer's disk would not satisfy that condition.
    final entries = _extractAll(archive);
    if (!entries.containsKey(fileName)) {
      throw StateError('archive holds no $fileName');
    }
    for (final entry in entries.entries) {
      if (entry.key == fileName) continue;
      await File.fromUri(
        into.uri.resolve(entry.key),
      ).writeAsBytes(entry.value, flush: true);
    }
  } else {
    for (final companion in companions) {
      await File.fromUri(
        into.uri.resolve(companion),
      ).writeAsBytes(_extractLibrary(archive, companion), flush: true);
    }
  }
  // The named library last in both paths, so its presence means the whole set
  // is present and a concurrent build cannot take a half-written cache.
  await into.writeAsBytes(_extractLibrary(archive, fileName), flush: true);
  return into;
}

/// Checks an archive against the SHA-256 published beside it.
///
/// Every release carries a `.sha256` sidecar per asset. Without this the hook
/// installs whatever the network returned, which is the one step in the chain
/// where bytes we did not build could get in.
///
/// A missing sidecar is not fatal: releases cut before the sidecars existed
/// still have to install. A sidecar that disagrees is.
Future<void> _verify(
  Uint8List archive, {
  required Uri url,
  required String package,
  HttpClient? client,
}) async {
  final http = client ?? (HttpClient()..connectionTimeout = _timeout);
  String? published;
  try {
    final response = await (await http.getUrl(
      Uri.parse('$url.sha256'),
    )).close();
    if (response.statusCode != HttpStatus.ok) return;
    final builder = BytesBuilder(copy: false);
    await response.forEach(builder.add);
    published = utf8
        .decode(builder.takeBytes())
        .trim()
        .split(RegExp(r'\s+'))
        .first;
  } on IOException {
    return;
  } finally {
    if (client == null) http.close(force: true);
  }

  final actual = sha256.convert(archive).toString();
  if (published.isEmpty || published == actual) return;

  throw StateError(
    '$package: $url does not match the SHA-256 published beside it.\n'
    '  expected $published\n'
    '  actual   $actual\n'
    'Refusing to install it.',
  );
}

/// What to do about a build that asked for the x86_64 iOS simulator.
///
/// Two different situations produce the same request and they need opposite
/// instructions, so this decides which one the reader is in rather than
/// offering a flag that helps only half of them.
///
/// On Apple silicon it is almost always a universal simulator build. A
/// simulator build with no device to narrow it compiles arm64 and x86_64
/// together, so the hooks are asked for a library per architecture, and only
/// the host's is ever run. Narrowing it is the fix.
///
/// On an Intel Mac x86_64 IS the simulator's architecture, so there is nothing
/// to narrow and no flag that helps. Upstream publishes no GenAI library for
/// it, and saying "narrow your architectures" there would send someone to
/// build a slice their machine cannot run. That reader is the most stuck and
/// the least able to work it out, so it says so plainly instead.
///
/// Nothing cleverer is available to the hook itself. It cannot invent a
/// library, it cannot change ARCHS because the Xcode build's architecture list
/// is already fixed by the time a build phase runs, and dropping the
/// architecture quietly would turn a build error into an application that
/// links, ships, and dies at its first GenAI call.
String _simulatorArchAdvice(String target) {
  if (target != 'ios-sim-x86_64') return '';

  if (Abi.current() == Abi.macosX64) {
    return '\n'
        '\n'
        'x86_64 is this machine\'s own simulator architecture, so there is no '
        'build setting that avoids this. GenAI is unavailable on the iOS '
        'simulator on an Intel Mac. Use an Apple silicon Mac, or a physical '
        'device, which upstream does publish for.';
  }

  return '\n'
      '\n'
      'This usually means an iOS simulator build compiled for both '
      'architectures at once. A simulator runs the host architecture, so only '
      'that one is needed:\n'
      '\n'
      '  FLUTTER_XCODE_ARCHS=\$(uname -m) flutter build ios --simulator\n'
      '\n'
      'Running through a device, as `flutter test -d <udid>` and '
      '`flutter run` do, narrows it for you and does not hit this.';
}

/// Every regular file in a gzipped tar archive, by name.
///
/// Needed because some components are not one library. The QNN provider
/// dlopens the Qualcomm runtime by name, `libQnnHtp.so` and friends, and finds
/// it through a RUNPATH of $ORIGIN, so those libraries have to sit beside it
/// on disk and be declared as assets or the bundler leaves them out. The
/// archive carries eleven of them plus four licence files. Taking only the
/// named library, which is what this hook used to do, produces a provider that
/// registers and then fails at the first session with "Unable to load backend
/// libQnnHtp.so".
///
/// Invisible in CI for the same reason the GenAI companion was: local_build
/// points at a directory that was untarred whole, so the neighbours are
/// already there. Only the download path drops them.
Map<String, Uint8List> extractAllForTesting(Uint8List archive) =>
    _extractAll(archive);

Map<String, Uint8List> _extractAll(Uint8List archive) {
  const blockSize = 512;
  final tar = Uint8List.fromList(gzip.decode(archive));
  final out = <String, Uint8List>{};
  var offset = 0;

  while (offset + blockSize <= tar.length) {
    final header = Uint8List.sublistView(tar, offset, offset + blockSize);
    final name = _tarField(header, 0, 100);
    if (name.isEmpty) break;

    final typeFlag = header[156];
    final sizeField = _tarField(header, 124, 12);
    final size = sizeField.isEmpty ? 0 : int.parse(sizeField, radix: 8);
    offset += blockSize;

    if (offset + size > tar.length) {
      throw StateError('truncated archive at entry $name');
    }
    // '0' and a NUL both mean a regular file. Directories and anything else
    // are skipped rather than written.
    if (typeFlag == 0x30 || typeFlag == 0) {
      out[name.split('/').last] = Uint8List.fromList(
        Uint8List.sublistView(tar, offset, offset + size),
      );
    }
    offset += (size + blockSize - 1) & ~(blockSize - 1);
  }
  return out;
}

/// Pulls [fileName] out of a gzipped tar archive.
Uint8List extractLibraryForTesting(Uint8List archive, String fileName) =>
    _extractLibrary(archive, fileName);

Uint8List _extractLibrary(Uint8List archive, String fileName) {
  const blockSize = 512;
  final tar = Uint8List.fromList(gzip.decode(archive));
  var offset = 0;

  while (offset + blockSize <= tar.length) {
    final header = Uint8List.sublistView(tar, offset, offset + blockSize);
    final name = _tarField(header, 0, 100);
    if (name.isEmpty) break;

    final sizeField = _tarField(header, 124, 12);
    final size = sizeField.isEmpty ? 0 : int.parse(sizeField, radix: 8);
    offset += blockSize;

    if (offset + size > tar.length) {
      throw StateError('truncated archive at entry $name');
    }
    if (name.split('/').last == fileName) {
      return Uint8List.fromList(
        Uint8List.sublistView(tar, offset, offset + size),
      );
    }
    offset += (size + blockSize - 1) & ~(blockSize - 1);
  }
  throw StateError('archive holds no $fileName');
}

/// Uri.resolve replaces the last segment unless the base ends in a slash, so a
/// directory given without one would silently resolve against its parent.
Uri _asDirectory(Uri uri) =>
    uri.path.endsWith('/') ? uri : uri.replace(path: '${uri.path}/');

String _tarField(Uint8List header, int start, int maxLength) {
  var end = start;
  while (end < start + maxLength && header[end] != 0) {
    end++;
  }
  return utf8.decode(Uint8List.sublistView(header, start, end)).trim();
}

/// Declares the execution provider library this package installs.
///
/// Call from an `onnxruntime_ep_*` package's `hook/build.dart`. One provider
/// per package, chosen by depending on it, so there is no list to configure and
/// nothing is downloaded that was not asked for.
///
/// The asset is named for the calling package, which is what lets the bindings
/// tell which providers are installed: they declare one entry point per
/// provider, and only the installed ones resolve.
///
/// Installs nothing where the provider has no build. Its `register` function
/// then returns false, and the application runs without it.
Future<void> installProvider(List<String> args, OrtProvider provider) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final code = input.config.code;
    final target = targetId(
      os: code.targetOS,
      architecture: code.targetArchitecture,
      iosSdk: code.targetOS == OS.iOS ? code.iOS.targetSdk : null,
    );

    // Pub has no dependency for some platforms only, so this also runs for the
    // platforms a provider does not exist on. Failing there would block them.
    if (!provider.isAvailableOn(target) &&
        input.userDefines.path('local_build') == null) {
      stderr.writeln(
        '${input.packageName}: there is no ${provider.name} provider for '
        '$target, so none is installed.',
      );
      return;
    }

    final build = _build(input, provider, target);
    final available = provider.targetsFor(build);
    if (provider.isAvailableOn(target) && !available.contains(target)) {
      throw StateError(
        '${input.packageName}: there is no ${provider.name} $build provider '
        'for $target. It is published for ${available.join(', ')}. Choose '
        'another build.',
      );
    }

    final library = await _resolveProvider(
      input,
      provider,
      target,
      code.targetOS,
      build,
    );
    if (library == null) return;

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'provider',
        linkMode: DynamicLoadingBundled(),
        file: library.uri,
      ),
    );

    // Everything the provider loads beside itself. QNN's archive carries
    // eleven Qualcomm libraries that libonnxruntime_providers_qnn dlopens by
    // name, and a DT_NEEDED or a dlopen is not something the bundler follows,
    // so an undeclared neighbour is simply not packaged. Declaring only the
    // provider produced one that registers and then fails at the first
    // session with "Unable to load backend libQnnHtp.so". The other providers
    // ship alone and this loop finds nothing for them.
    // Only the cache directory, which holds exactly what this provider's
    // archive contained. Scanning wherever the library happens to live was
    // wrong: with a local_build override every package points at one shared
    // directory, so this claimed the runtime, the operator library and GenAI
    // as assets of the provider package and the build failed on duplicate
    // library names. A local_build means the caller staged the directory
    // themselves and the other packages declare their own, so there is
    // nothing here to add.
    for (final entry in _siblingsOf(library, input)) {
      final name = entry.uri.pathSegments.last;
      if (!isLibraryFileName(name)) continue;
      output.assets.code.add(
        CodeAsset(
          package: input.packageName,
          // Unique per file and stable across builds. The name is how the
          // asset is addressed, not how it is loaded, and these are loaded by
          // filename out of the bundle.
          name: 'provider/$name',
          linkMode: DynamicLoadingBundled(),
          file: entry.uri,
        ),
      );
    }
  });
}

/// The other files this provider's archive put beside [library].
///
/// Empty when a local_build override is in play. That directory belongs to
/// whoever staged it and commonly holds every component at once, so anything
/// found there is somebody else's asset.
List<File> _siblingsOf(File library, BuildInput input) {
  if (input.userDefines.path('local_build') != null) return const [];

  final directory = Directory.fromUri(library.parent.uri);
  if (!directory.existsSync()) return const [];
  return [
    for (final entry in directory.listSync().whereType<File>())
      if (entry.path != library.path) entry,
  ];
}

/// Whether [name] is a shared library rather than a licence or a notice.
///
/// Matched on the extension rather than a list, because the set differs per
/// target: the arm64 QNN archive carries eleven DSP libraries the x64 one does
/// not, and hardcoding either list would silently drop the other.
bool isLibraryFileName(String name) =>
    name.endsWith('.dll') || name.endsWith('.dylib') || name.contains('.so');

/// Which library to install, from user-defines. The default is the one almost
/// every application wants.
OrtVariant _variant(BuildInput input) {
  final name = input.userDefines['variant'];
  if (name == null) return OrtVariant.base;
  if (name is! String) {
    throw StateError(
      '${input.packageName}: variant must be a string, got '
      '${name.runtimeType}. For example: variant: full',
    );
  }
  return OrtVariant.byName(name);
}

/// Which build of [provider] to install, from user-defines.
///
/// Providers with one build ignore this. CUDA has two, differing in the driver
/// they need rather than in what they do, so the application chooses:
///
/// ```yaml
/// hooks:
///   user_defines:
///     onnxruntime_ep_cuda:
///       build: cuda13
/// ```
String? _build(BuildInput input, OrtProvider provider, String target) {
  if (provider.builds.isEmpty) return null;

  final requested = input.userDefines['build'];
  if (requested == null) return provider.buildFor(target);
  if (requested is! String || !provider.builds.contains(requested)) {
    throw StateError(
      '${input.packageName}: build must be one of '
      '${provider.builds.join(', ')}, got "$requested".',
    );
  }
  return requested;
}

/// Finds a provider library the same way the runtime is found.
/// Installs the onnxruntime-extensions operator library for this target.
///
/// Not a provider: it gives ONNX Runtime operators it does not have rather
/// than somewhere to run the ones it does, and it loads through
/// `RegisterCustomOpsLibrary_V2`. Same shape of work, so the same downloading,
/// caching and local_build override apply.
Future<void> installExtensions(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final code = input.config.code;
    final target = targetId(
      os: code.targetOS,
      architecture: code.targetArchitecture,
      iosSdk: code.targetOS == OS.iOS ? code.iOS.targetSdk : null,
    );

    if (!OrtExtensions.isAvailableOn(target)) {
      throw StateError(
        '${input.packageName}: there is no extensions library for $target. '
        'It is published for ${OrtExtensions.targets.join(', ')}.',
      );
    }

    final library = await _resolveExtensions(input, target, code.targetOS);
    if (library == null) return;

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'extensions',
        linkMode: DynamicLoadingBundled(),
        file: library.uri,
      ),
    );
  });
}

/// Declares the ONNX Runtime GenAI library for the target being built.
///
/// Shaped like [installExtensions] rather than [installProvider], because GenAI
/// is not something ONNX Runtime loads. It is a library an application links to
/// that drives a session itself, so it is installed as an asset of its own and
/// the runtime has to be there beside it.
Future<void> installGenAi(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final code = input.config.code;
    final target = targetId(
      os: code.targetOS,
      architecture: code.targetArchitecture,
      iosSdk: code.targetOS == OS.iOS ? code.iOS.targetSdk : null,
    );

    if (!OrtGenAi.isAvailableOn(target)) {
      throw StateError(
        '${input.packageName}: there is no GenAI library for $target.'
        '${_simulatorArchAdvice(target)}\n'
        '\n'
        'Upstream publishes it for ${OrtGenAi.targets.join(', ')}.',
      );
    }

    final library = await _resolveGenAi(input, target, code.targetOS);
    if (library == null) return;

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'genai',
        linkMode: DynamicLoadingBundled(),
        file: library.uri,
      ),
    );

    // Declared as assets of their own, because a DT_NEEDED entry is not
    // something the bundler follows: an undeclared neighbour is simply not
    // packaged, and the failure surfaces on device as a dlopen error naming a
    // library nobody asked for directly.
    for (final companion in OrtGenAi.companions(code.targetOS)) {
      final file = File.fromUri(library.uri.resolve(companion));
      if (!file.existsSync()) {
        throw StateError(
          '${input.packageName}: $companion is missing beside '
          '${library.path}. The GenAI library links it, so an application '
          'built without it fails at the first call rather than at build '
          'time.',
        );
      }
      output.assets.code.add(
        CodeAsset(
          package: input.packageName,
          name: companion.replaceAll(RegExp(r'^lib|\.so$'), ''),
          linkMode: DynamicLoadingBundled(),
          file: file.uri,
        ),
      );
    }
  });
}

Future<File?> _resolveGenAi(BuildInput input, String target, OS os) async {
  final fileName = OrtGenAi.fileName(os);

  final override = input.userDefines.path('local_build');
  if (override != null) {
    final file = File.fromUri(_asDirectory(override).resolve(fileName));
    if (file.existsSync()) return file;
    stderr.writeln(
      '${input.packageName}: local_build holds no $fileName, so the '
      'GenAI library is not installed.',
    );
    return null;
  }

  final tag = releaseTag(input, component: 'genai');
  final folder = _cacheFolder(input, component: 'genai');
  final cached = File.fromUri(
    input.outputDirectoryShared.resolve('$folder/$target/$fileName'),
  );
  // The companions have to be there too, not just the library. A cache
  // written before they were extracted holds the library alone, and taking it
  // would reintroduce the missing-neighbour failure on every later build.
  final companions = OrtGenAi.companions(os);
  final cacheIsComplete =
      cached.existsSync() &&
      companions.every(
        (name) => File.fromUri(cached.uri.resolve(name)).existsSync(),
      );
  if (cacheIsComplete) return cached;

  return _download(
    url: genAiAssetUrl(releaseTag: tag, targetId: target),
    into: cached,
    fileName: fileName,
    target: target,
    package: input.packageName,
    companions: companions,
  );
}

Future<File?> _resolveExtensions(BuildInput input, String target, OS os) async {
  final fileName = OrtExtensions.fileName(os);

  final override = input.userDefines.path('local_build');
  if (override != null) {
    final file = File.fromUri(_asDirectory(override).resolve(fileName));
    if (file.existsSync()) return file;
    stderr.writeln(
      '${input.packageName}: local_build holds no $fileName, so the '
      'extensions library is not installed.',
    );
    return null;
  }

  final tag = releaseTag(input, component: 'extensions');
  final folder = _cacheFolder(input, component: 'extensions');
  final cached = File.fromUri(
    input.outputDirectoryShared.resolve('$folder/$target/$fileName'),
  );
  if (cached.existsSync()) return cached;

  return _download(
    url: extensionsAssetUrl(releaseTag: tag, targetId: target),
    into: cached,
    fileName: fileName,
    target: target,
    package: input.packageName,
  );
}

Future<File?> _resolveProvider(
  BuildInput input,
  OrtProvider provider,
  String target,
  OS os,
  String? build,
) async {
  final fileName = provider.libraryFileName(os);

  final override = input.userDefines.path('local_build');
  if (override != null) {
    final file = File.fromUri(_asDirectory(override).resolve(fileName));
    if (file.existsSync()) return file;
    stderr.writeln(
      'onnxruntime_ep: local_build holds no $fileName, so ${provider.name} '
      'is not installed.',
    );
    return null;
  }

  final tag = releaseTag(input, component: 'ep-${provider.name}');
  final folder = _cacheFolder(input, component: 'ep-${provider.name}');
  final cached = File.fromUri(
    input.outputDirectoryShared.resolve(
      '$folder/${build ?? 'default'}/$target/$fileName',
    ),
  );
  if (cached.existsSync()) return cached;

  return _download(
    url: providerAssetUrl(
      releaseTag: tag,
      provider: provider.name,
      targetId: target,
      build: build,
    ),
    into: cached,
    fileName: fileName,
    target: target,
    package: input.packageName,
    // The whole archive. QNN is a set, not a library: the provider dlopens
    // the Qualcomm runtime by name and finds it through a RUNPATH of $ORIGIN,
    // so every one of those has to land beside it. The others are single
    // libraries and simply have no siblings to write.
    siblings: true,
  );
}
