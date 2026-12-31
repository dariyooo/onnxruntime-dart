/// Runs the provider build hook for platforms a provider does not exist on.
library;

import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:onnxruntime_hook/onnxruntime_hook.dart';
import 'package:test/test.dart';

const _platforms = {
  'android-arm64-v8a': (OS.android, Architecture.arm64),
  'android-armeabi-v7a': (OS.android, Architecture.arm),
  'android-x86_64': (OS.android, Architecture.x64),
  'android-x86': (OS.android, Architecture.ia32),
  'ios-device-arm64': (OS.iOS, Architecture.arm64),
  'linux-arm64': (OS.linux, Architecture.arm64),
  'linux-x64': (OS.linux, Architecture.x64),
  'macos-arm64': (OS.macOS, Architecture.arm64),
  'macos-x86_64': (OS.macOS, Architecture.x64),
  'windows-arm64': (OS.windows, Architecture.arm64),
  'windows-x64': (OS.windows, Architecture.x64),
};

Future<List<CodeAsset>> _install(
  OrtProvider provider,
  String target, {
  Map<String, Object?> defines = const {},
}) async {
  final (os, architecture) = _platforms[target]!;
  final assets = <CodeAsset>[];
  await testCodeBuildHook(
    mainMethod: (args) => installProvider(args, provider),
    targetOS: os,
    targetArchitecture: architecture,
    userDefines: PackageUserDefines(
      workspacePubspec: PackageUserDefinesSource(
        defines: defines,
        basePath: Directory.current.uri,
      ),
    ),
    check: (_, output) => assets.addAll(output.assets.code),
  );
  return assets;
}

void main() {
  for (final provider in OrtProvider.values) {
    for (final target in _platforms.keys) {
      if (provider.isAvailableOn(target)) continue;
      test('${provider.name} installs nothing on $target', () async {
        expect(await _install(provider, target), isEmpty);
      });
    }
  }

  test('a build that does not exist for the platform is an error', () {
    expect(
      _install(OrtProvider.cuda, 'linux-arm64', defines: {'build': 'cuda12'}),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('Choose another build'),
        ),
      ),
    );
  });

  test('a local build is used even where none is published', () async {
    final directory = Directory.systemTemp.createTempSync('provider');
    addTearDown(() => directory.deleteSync(recursive: true));
    final name = OrtProvider.webgpu.libraryFileName(OS.android);
    File('${directory.path}/$name').writeAsStringSync('');

    final assets = await _install(
      OrtProvider.webgpu,
      'android-armeabi-v7a',
      defines: {'local_build': directory.path},
    );
    expect(assets.single.file!.pathSegments.last, name);
  });
}
