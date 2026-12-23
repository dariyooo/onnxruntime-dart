/// Reads the `OrtApi` function-pointer signatures out of the ffigen bindings.
///
/// The header says what a parameter means; ffigen says how wide it is. Two C
/// enums with the same shape can land on `Int` and `UnsignedInt` depending on
/// their values, so re-deriving widths from the header only produces a second
/// opinion that can disagree with the struct the calls actually go through.
library;

import 'dart:io';

/// The FFI parameter types of one `OrtApi` member, in order.
typedef Signature = List<String>;

/// The ONNX Runtime minor version that added each API struct member, where its
/// documentation says.
Map<String, Map<String, int>> readApiSince(File file) => {
      for (final struct in _structs(file.readAsStringSync()))
        struct.name: _since(struct.body),
    };

Map<String, int> _since(String body) {
  final result = <String, int>{};
  var documentation = StringBuffer();
  var declaration = StringBuffer();
  for (final line in body.split('\n')) {
    if (line.trimLeft().startsWith('///')) {
      documentation.writeln(line);
      continue;
    }
    declaration.write('$line ');
    if (!line.trimRight().endsWith(';')) continue;

    final name = RegExp(r'(\w+);\s*$').firstMatch('$declaration')?.group(1);
    final since = RegExp(r'\\since\s+(?:Version\s+)?1\.(\d+)')
        .allMatches('$documentation')
        .lastOrNull;
    if (name != null && since != null) {
      result[name] = int.parse(since.group(1)!);
    }
    documentation = StringBuffer();
    declaration = StringBuffer();
  }
  return result;
}

/// The FFI return type of every API struct member, laid out like
/// [readApiSignatures].
Map<String, Map<String, String>> readApiReturns(File file) => {
      for (final struct in _structs(file.readAsStringSync()))
        struct.name: {
          for (final field in _fields(struct.body))
            if (field.type.indexOf('Function(') case final open when open > 0)
              field.name: _normalise(field.type.substring(0, open))
                  .replaceFirst('Pointer<NativeFunction<', ''),
        },
    };

Iterable<({String name, String body})> _structs(String source) sync* {
  for (final struct in RegExp(r'final class (Ort\w+) extends ffi\.Struct \{')
      .allMatches(source)) {
    final end = source.indexOf('\n}', struct.end);
    yield (
      name: struct.group(1)!,
      body: source.substring(struct.end, end < 0 ? source.length : end),
    );
  }
}

Iterable<({String name, String type})> _fields(String body) =>
    RegExp(r'external\s+(.*?)\s+(\w+);', dotAll: true)
        .allMatches(body)
        .map((field) => (name: field.group(2)!, type: field.group(1)!));

/// Parses every API struct in [file]: struct name to member name to signature.
Map<String, Map<String, Signature>> readApiSignatures(File file) {
  final source = file.readAsStringSync();
  final apis = <String, Map<String, Signature>>{};

  for (final struct in _structs(source)) {
    final signatures = <String, Signature>{};
    for (final field in _fields(struct.body)) {
      final parameters = _parameters(field.type);
      if (parameters != null) signatures[field.name] = parameters;
    }
    if (signatures.isNotEmpty) apis[struct.name] = signatures;
  }

  if (!apis.containsKey('OrtApi')) {
    throw StateError('no OrtApi in ${file.path}');
  }
  return apis;
}

/// The parameter types of `Pointer<NativeFunction<R Function(...)>>`, or null
/// when [type] is not a function pointer.
Signature? _parameters(String type) {
  final open = type.indexOf('Function(');
  if (open < 0) return null;
  final arguments = _balanced(type, open + 'Function('.length - 1);
  if (arguments == null) return null;

  return [
    for (final parameter in _split(arguments))
      _normalise(parameter.replaceFirst(RegExp(r'\s+\w+$'), '')),
  ];
}

/// The text inside the parentheses starting at [open].
String? _balanced(String text, int open) {
  var depth = 0;
  for (var i = open; i < text.length; i++) {
    switch (text[i]) {
      case '(':
        depth++;
      case ')':
        if (--depth == 0) return text.substring(open + 1, i);
    }
  }
  return null;
}

/// Splits on commas that are not inside generics.
List<String> _split(String arguments) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < arguments.length; i++) {
    switch (arguments[i]) {
      case '<' || '(':
        depth++;
      case '>' || ')':
        depth--;
      case ',' when depth == 0:
        parts.add(arguments.substring(start, i));
        start = i + 1;
    }
  }
  parts.add(arguments.substring(start));
  return [
    for (final part in parts)
      if (part.trim().isNotEmpty) part,
  ];
}

/// Drops the `ffi.` prefix and spells `OrtStatusPtr` as what it is.
String _normalise(String type) => type
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAllMapped(RegExp(r'([\w>])Function\('), (m) => '${m[1]} Function(')
    .replaceAll('ffi.', '')
    .replaceAll('OrtStatusPtr', 'Pointer<OrtStatus>');
