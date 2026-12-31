/// What the generator does with the shapes the GenAI header uses.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

import '../tool/src/c_api.dart';
import '../tool/src/emit.dart';

Emitted _generate(String declarations) {
  final directory = Directory.systemTemp.createTempSync('genai_header');
  addTearDown(() => directory.deleteSync(recursive: true));
  final header = File('${directory.path}/header.h')
    ..writeAsStringSync(declarations);
  final (:functions, :constants) = readCApi(header);
  return emit(functions, constants);
}

String _function(String returns, String signature) =>
    'OGA_EXPORT $returns OGA_API_CALL $signature;\n';

void main() {
  final box = _function('void', 'OgaDestroyBox(OgaBox* box)');

  test('a const handle becomes a view of what returned it', () {
    final generated = _generate(box +
        _function(
            'const OgaItem*', 'OgaBoxGetItem(const OgaBox* box, size_t i)') +
        _function('const char*', 'OgaItemGetText(const OgaItem* item)'));

    expect(generated.skipped, isEmpty);
    expect(generated.files['item.g.dart'], contains('extends GenAiView'));
    expect(generated.files['box.g.dart'], contains('Item? getItem(int i)'));
  });

  test('a const handle of a type that can be owned offers no release', () {
    final generated = _generate(box +
        _function('OgaResult*',
            'OgaBoxGetPeer(const OgaBox* box, const OgaBox** out)'));

    expect(generated.files['box.g.dart'], contains('GenAiPtr getPeer()'));
  });

  test('a handle nothing owns is reported and not wrapped', () {
    final generated = _generate(box +
        _function('OgaResult*', 'OgaBoxTakeItem(OgaBox* box, OgaItem** out)') +
        _function('size_t', 'OgaItemGetSize(OgaItem* item)'));

    expect(generated.skipped, hasLength(2));
    expect(generated.files.values.join(), isNot(contains('Item ')));
  });

  test('a subtype is released as its base', () {
    final generated = _generate(box +
        _function('OgaResult*', 'OgaCreateRedBox(OgaRedBox** out)') +
        _function('OgaBox*', 'OgaRedBoxAsBox(OgaRedBox* box)'));

    expect(generated.skipped, isEmpty);
    expect(generated.files['red_box.g.dart'], contains('extends Box'));
  });

  test('named integers become constants', () {
    final generated = _generate('''
typedef uint32_t OgaFlags;
#define OgaFlag_Red ((OgaFlags)(1u << 1))
#define OgaFlag_Blue ((OgaFlags)4)
$box${_function('OgaResult*', 'OgaBoxGetFlags(const OgaBox* box, OgaFlags* out)')}''');

    expect(generated.files['box.g.dart'], contains('int getFlags()'));
    expect(
      generated.files['constants.g.dart'],
      allOf(contains('int red = 1 << 1;'), contains('int blue = 4;')),
    );
  });

  test('every function of the pinned header is wrapped', () {
    final left = File('lib/src/api/unmapped.txt')
        .readAsLinesSync()
        .where((line) => line.startsWith('Oga'))
        .map((line) => line.split(':').first);
    expect(left, ['OgaResultGetError', 'OgaDestroyResult']);
  });
}
