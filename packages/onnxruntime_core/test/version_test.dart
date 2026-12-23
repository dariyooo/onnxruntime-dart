@TestOn('vm')

/// Guards the versions against each other.
///
/// Four things must agree and only a test keeps them agreeing: the bindings'
/// `X.Y.Z+onnxruntime-<ORT version>`, the two runtime packages whose whole
/// version is the ONNX Runtime version, the pinned submodule, and the
/// `ORT_API_VERSION` the bindings were generated from.
///
/// The runtime packages matter most: their version is what names the release
/// their build hook downloads from, so a wrong one installs the wrong binaries
/// or none at all.
library;

import 'dart:io';

import 'package:onnxruntime_core/src/supported.dart';
import 'package:test/test.dart';

import 'src/paths.dart';

void main() {
  group('version scheme', () {
    late final String packageVersion =
        _field(fromPackage('pubspec.yaml'), 'version');
    late final String ortVersion =
        File(fromRoot('third_party/onnxruntime/VERSION_NUMBER'))
            .readAsStringSync()
            .trim();

    test('pubspec version carries onnxruntime build metadata', () {
      expect(
        packageVersion,
        matches(RegExp(r'^\d+\.\d+\.\d+\+onnxruntime-\d+\.\d+\.\d+$')),
        reason: 'expected X.Y.Z+onnxruntime-A.B.C, got "$packageVersion"',
      );
    });

    test('build metadata matches the pinned submodule', () {
      final declared = packageVersion.split('+onnxruntime-').last;
      expect(
        declared,
        ortVersion,
        reason: 'pubspec.yaml claims ORT $declared but the submodule at '
            'third_party/onnxruntime is $ortVersion. Bump one or the other.',
      );
    });

    test('the readme says which runtimes this version works with', () {
      final lines = File(fromPackage('README.md')).readAsLinesSync();
      List<String> cells(String line) => [
            for (final cell in line.split('|').skip(1)) cell.trim(),
          ]..removeLast();

      final header = cells(
        lines.singleWhere((l) => l.startsWith('| `onnxruntime_core` | 1.')),
      );
      final newest = int.parse(ortVersion.split('.')[1]);
      expect(header.skip(1), [
        for (var minor = minimumApiVersion; minor <= newest; minor++)
          '1.$minor',
      ]);

      // This version was generated from the newest runtime, so it can call
      // everything any of them has.
      final mine = packageVersion.split('+').first;
      final row = lines.where((l) => l.startsWith('| $mine')).toList();
      expect(row, hasLength(1), reason: 'the table has no row for $mine');
      expect(cells(row.single).skip(1), everyElement('✅'));
    });

    // Every package that delivers the runtime, not one package listed twice.
    // This loop named onnxruntime_binaries in both slots, and the test below
    // it compared that package's pubspec to itself, so between them they
    // asserted nothing at all. There is only ever one binaries package: base
    // and full are a user-define variant of it, not separate packages. The
    // three web packages do carry the runtime version and were unchecked.
    for (final package in [
      'onnxruntime_binaries',
      'onnxruntime_web',
      'onnxruntime_web_webgpu',
      'onnxruntime_web_webgpu_webnn',
    ]) {
      test('$package is versioned as the runtime it delivers', () {
        // Build metadata dropped before comparing: a `+1` means the same
        // upstream repackaged, which is the only room pub.dev leaves once a
        // version is published, and it must not read as a mismatch.
        final version =
            _field(fromRoot('packages/$package/pubspec.yaml'), 'version')
                .split('+')
                .first;
        expect(
          version,
          ortVersion,
          reason: '$package claims $version but the submodule is $ortVersion. '
              'That version names the release its hook downloads from, so it '
              'has to be the runtime version exactly.',
        );
      });
    }

    // Only what is built from the pinned tree. The mirrored providers move on
    // their own, and test_matrix.py checks those.
    for (final ep in ['webgpu']) {
      test('onnxruntime_ep_${ep}_binaries is versioned as its plugin', () {
        // ONNX Runtime versions each plugin separately from the runtime and
        // from each other, which is why they are separate packages: they
        // cannot share a version, so they cannot share a pubspec.
        //
        // The binaries package carries that version. The API beside it has one
        // of its own, so an application can move either without the other.
        // Build metadata dropped before comparing, as for the runtime
        // packages above: a `+1` is the same plugin repackaged and must not
        // read as a mismatch.
        final declared = _field(
          fromRoot('packages/onnxruntime_ep_${ep}_binaries/pubspec.yaml'),
          'version',
        ).split('+').first;
        final upstream = File(
          fromRoot('third_party/onnxruntime/plugin-ep-$ep/VERSION_NUMBER'),
        ).readAsStringSync().trim();

        expect(
          declared,
          upstream,
          reason: 'onnxruntime_ep_${ep}_binaries says $declared but the pinned '
              'tree says '
              '$upstream. That version names the release its hook downloads '
              'from.',
        );
      });
    }

    test('each provider inherits its minimum runtime, not invents it', () {
      // ONNX Runtime compiles each plugin's MIN_ONNXRUNTIME_VERSION into the
      // library and checks it on load. Each provider package keeps a copy so
      // the mismatch can be reported first and better, which is only useful
      // while it agrees with the pinned tree.
      //
      // Read from the packages rather than from a table here: this package
      // deliberately knows about no provider in particular.
      final packages = Directory(fromRoot('packages'))
          .listSync()
          .whereType<Directory>()
          // The API packages, not the binaries beside them: the minimum is
          // declared where it is reported from, which is the Dart side.
          .where((d) => d.path.endsWith('onnxruntime_ep_webgpu'));

      var checked = 0;
      for (final package in packages) {
        final name = package.path
            .split(Platform.pathSeparator)
            .last
            .replaceFirst('onnxruntime_ep_', '');
        // Searched across the package rather than read from one file. Each
        // provider is a conditional export now, so the constant lives beside
        // the halves rather than in the entry point, and where exactly is
        // not this test's business.
        String? declared;
        for (final source in Directory('${package.path}/lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
          declared ??= RegExp(r"minimumRuntime = '([^']+)'")
              .firstMatch(source.readAsStringSync())
              ?.group(1);
        }
        expect(declared, isNotNull, reason: '$name declares no minimumRuntime');

        final pinned = File(fromRoot(
            'third_party/onnxruntime/plugin-ep-$name/MIN_ONNXRUNTIME_VERSION'));
        if (!pinned.existsSync()) continue;

        expect(
          declared,
          pinned.readAsStringSync().trim(),
          reason: '$name claims it needs $declared, the pinned tree disagrees',
        );
        checked++;
      }

      expect(checked, greaterThan(0), reason: 'no provider package was read');
    });

    test('bindings were generated from the pinned headers', () {
      final header = File(
        fromRoot('third_party/onnxruntime/include/onnxruntime/core/session/'
            'onnxruntime_c_api.h'),
      ).readAsStringSync();
      final match = RegExp(r'^#define ORT_API_VERSION (\d+)', multiLine: true)
          .firstMatch(header);
      expect(match, isNotNull,
          reason: 'ORT_API_VERSION not found in the header');

      final headerApiVersion = int.parse(match!.group(1)!);
      final bindings = File(fromPackage('lib/src/bindings/ort_bindings.g.dart'))
          .readAsStringSync();
      expect(
        bindings,
        contains('const int ORT_API_VERSION = $headerApiVersion;'),
        reason: 'lib/src/bindings is stale relative to the submodule. '
            'Run `dart run ffigen --config ffigen.yaml`.',
      );

      // ORT's API version tracks its minor version.
      expect(headerApiVersion, int.parse(ortVersion.split('.')[1]));
    });
  });
}

/// Reads a top-level scalar without taking a YAML dependency for one field.
String _field(String path, String key) {
  final pattern = RegExp('^$key:\\s*(\\S+)\\s*\$', multiLine: true);
  final match = pattern.firstMatch(File(path).readAsStringSync());
  if (match == null) throw StateError('no top-level "$key" in $path');
  return match.group(1)!;
}
