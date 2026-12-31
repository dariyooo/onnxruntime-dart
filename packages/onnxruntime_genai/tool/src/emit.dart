/// Turns the parsed C API into Dart wrappers.
///
/// One file per handle type, because that is how the C API is organised once
/// you group by the type each function takes. What cannot be mapped is not
/// emitted and not guessed at: it is returned for the caller to write down.
library;

import 'c_api.dart';
import 'types.dart';

/// One call, in the three forms the seam needs it in.
///
/// The shape the base package hand-writes: an interface in Dart types and
/// handles, a backend that marshals and forwards, and a class above the
/// boundary that touches neither. Generated here rather than written, because
/// GenAI's surface is a hundred and thirty mechanical calls where the base
/// package's portable set is a curated one.
final class Wrapped {
  const Wrapped({
    required this.declaration,
    required this.implementation,
    required this.unsupported,
    required this.method,
  });

  /// The signature on the interface. No `dart:ffi`, which is what lets the
  /// package compile into a web application at all.
  final String declaration;

  /// What the FFI backend does to satisfy it.
  final String implementation;

  /// What a platform with no GenAI build does instead, which is refuse.
  final String unsupported;

  /// What the public class offers, forwarding to whichever backend was picked.
  final String method;
}

/// What a run produced.
final class Emitted {
  Emitted({required this.files, required this.skipped, required this.wrappers});

  final Map<String, String> files;
  final List<String> skipped;
  final int wrappers;
}

/// How the C API hands out each handle type.
///
/// Read from the functions. [owned] has a destructor. A [subtypes] entry is
/// destroyed as its base, which one function converts it to. Everything in
/// [views] is only ever returned const, so it belongs to what returned it.
final class _Handles {
  _Handles(List<CFunction> functions) {
    for (final function in functions) {
      if (function.isDestructor && function.owner != null) {
        owned.add(function.owner!);
      }
    }
    for (final function in functions) {
      final base = function.returns.replaceAll('*', '');
      final from = function.owner;
      if (from != null &&
          !owned.contains(from) &&
          owned.contains(base) &&
          function.name == '${from}As${dartNameOf(base)}') {
        subtypes[from] = (base: base, convert: function);
      }
    }
    for (final function in functions) {
      final out = function.parameters.lastOrNull;
      for (final type in [function.returns, if (out != null) out.type]) {
        final name = _constHandle(type);
        if (name == null || !_known(name)) continue;
        if (type == out?.type && !out!.isHandleOut) continue;
        views.add(name);
      }
    }
  }

  final owned = <String>{};
  final subtypes = <String, ({String base, CFunction convert})>{};
  final views = <String>{};

  bool _known(String name) =>
      !owned.contains(name) && !subtypes.containsKey(name);

  /// Whether a class is generated that owns a handle of this type.
  bool isOwned(String name) =>
      owned.contains(name) || subtypes.containsKey(name);
}

/// The handle type behind a const pointer, or null if [type] is not one.
String? _constHandle(String type) {
  if (!type.startsWith('const ') || !type.endsWith('*')) return null;
  final name = type.substring(6).replaceAll('*', '').trim();
  return name.startsWith('Oga') && !isNotAHandle(name) ? name : null;
}

/// Filled at the start of every run, like [_declared].
var _handles = _Handles(const []);

/// The key functions that belong to no handle are filed under.
const _globals = '(globals)';

/// Every function name the header declares, for finding a call's counterpart.
var _declared = <String>{};

/// The call that says how long the buffer [function] returns is.
///
/// Upstream hands back borrowed arrays as a pointer from one call and a length
/// from another, named alike: OgaGenerator_GetSequenceData beside
/// OgaGenerator_GetSequenceCount, taking the same arguments. Neither is usable
/// alone, so they are wrapped as the one thing they describe.
String? _counterpartCount(CFunction function) {
  if (!function.name.endsWith('Data')) return null;
  final count = '${function.name.substring(0, function.name.length - 4)}Count';
  return _declared.contains(count) ? count : null;
}

/// Whether [parameter] is where a result is written rather than an input.
///
/// Two signals, and the structural one is the reliable half. Most out
/// parameters are named `out`, but not all of them: OgaLoadAudios calls its
/// `audios`. A pointer to a pointer is always somewhere to put a handle, and
/// that holds whatever it is called.
bool _isOut(CParameter parameter) =>
    parameter.type.endsWith('**') ||
    parameter.name == 'out' ||
    parameter.name.startsWith('out_');

/// The parameter [function] writes its result into, if it has one.
///
/// The last parameter, when it is somewhere to write: a pointer to a pointer,
/// a name that says so, or a non-const pointer to a scalar. Const marks an
/// input, so its absence on a pointer is the signal, and it holds where the
/// name does not: OgaTokenizerGetBosTokenId calls its out parameter `token_id`.
CParameter? _outOf(CFunction function) {
  if (!function.canFail || function.parameters.isEmpty) return null;
  final last = function.parameters.last;
  if (_isOut(last)) return last;
  final type = last.type;
  if (type.startsWith('const ') || !type.endsWith('*')) return null;
  return nativeSlot(type.substring(0, type.length - 1)) == null ? null : last;
}

/// A list parameter and how to get it into the arena.
final class _ListParameter {
  const _ListParameter({
    required this.dart,
    required this.element,
    this.cast = false,
  });

  final String dart;
  final String element;

  /// Whether the callee wants an untyped pointer. A buffer is allocated as
  /// bytes and handed over as `void*`, which is a cast rather than a different
  /// allocation.
  final bool cast;

  String setUp(String name) {
    final value =
        dart == 'List<String>' ? 'cString(arena, $name[i])' : '$name[i]';
    return 'final ${name}Native = arena<$element>($name.length);\n'
        '        for (var i = 0; i < $name.length; i++) {\n'
        '          ${name}Native[i] = $value;\n'
        '        }';
  }
}

/// The list [parameters] starting at [index] describe, if they describe one.
/// Whether [parameters] from [index] are two string arrays and a count: one
/// map written as three arguments.
bool _isStringMap(List<CParameter> parameters, int index) {
  if (index + 2 >= parameters.length) return false;
  String bare(int i) =>
      parameters[i].type.replaceAll('const', '').replaceAll(' ', '');
  return bare(index) == 'char**' &&
      bare(index + 1) == 'char**' &&
      bare(index + 2) == 'size_t';
}

/// Whether [parameters] from [index] are a pointer array, a size array and a
/// count: one list of buffers written as three arguments.
bool _isBufferList(List<CParameter> parameters, int index) {
  if (index + 2 >= parameters.length) return false;
  String bare(int i) =>
      parameters[i].type.replaceAll('const', '').replaceAll(' ', '');
  return bare(index) == 'void**' &&
      bare(index + 1) == 'size_t*' &&
      bare(index + 2) == 'size_t';
}

_ListParameter? _asList(List<CParameter> parameters, int index) {
  if (index + 1 >= parameters.length) return null;
  final pointer =
      parameters[index].type.replaceAll('const', '').replaceAll(' ', '');
  final count =
      parameters[index + 1].type.replaceAll('const', '').replaceAll(' ', '');
  if (count != 'size_t' && count != 'uint64_t') return null;
  return switch (pointer) {
    'int32_t*' => const _ListParameter(dart: 'List<int>', element: 'Int32'),
    'int64_t*' => const _ListParameter(dart: 'List<int>', element: 'Int64'),
    'float*' => const _ListParameter(dart: 'List<double>', element: 'Float'),
    // A raw buffer, which is how a model is handed over without a file. That
    // matters beyond tidiness: it is the only way to load one where there is
    // no filesystem to put it on.
    'void*' =>
      const _ListParameter(dart: 'Uint8List', element: 'Uint8', cast: true),
    // An array of C strings. Each one is copied into the arena and freed with
    // it, so the callee sees them for exactly the length of the call.
    'char*const*' ||
    'char**' =>
      const _ListParameter(dart: 'List<String>', element: 'Pointer<Char>'),
    _ => null,
  };
}

String _dartParameterName(String name) => _lowerFirst(name
    .split('_')
    .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
    .join());

String _lowerFirst(String value) =>
    value.isEmpty ? value : value[0].toLowerCase() + value.substring(1);

/// The Dart method name for [function] on [owner].
String _methodName(CFunction function, String owner) {
  var name = function.name.substring(3); // Oga
  final type = owner.substring(3); // Model, Generator, ...
  if (name.startsWith(type)) name = name.substring(type.length);
  if (name.startsWith('_')) name = name.substring(1);
  return _lowerFirst(name.isEmpty ? type : name);
}

bool _isUpper(String ch) => ch.toUpperCase() == ch && ch.toLowerCase() != ch;

String _fileNameFor(String owner) {
  final buffer = StringBuffer();
  final name = dartNameOf(owner);
  for (var i = 0; i < name.length; i++) {
    final ch = name[i];
    // An acronym is one word: ASRPostProcessor is asr_post_processor.
    final starts = i > 0 && _isUpper(ch);
    if (starts &&
        (!_isUpper(name[i - 1]) ||
            i + 1 < name.length && !_isUpper(name[i + 1]))) {
      buffer.write('_');
    }
    buffer.write(ch.toLowerCase());
  }
  return '${buffer.toString()}.g.dart';
}

/// Wrappers for every handle type the header describes.

/// The name this call takes on the seam, which spans every handle and so has
/// to stay unique across them.
String _callName(CFunction function) {
  // Upstream writes both OgaModelGetType and OgaGenerator_IsDone. The
  // underscore is theirs, not Dart's, so it is folded into the camel case
  // rather than carried into a name the analyser complains about.
  final parts = function.name.substring(3).split('_');
  final joined = parts.first +
      parts
          .skip(1)
          .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
          .join();
  return _lowerFirst(joined);
}

/// Whether the call keeps the buffer it is handed rather than copying it.
///
/// Read out of the header's own prose, because the signature cannot say it.
/// Passing a pointer that dies before the handle does is the highest-risk
/// mistake available here, so the wrapper repeats the warning rather than
/// leaving the caller to find the C header.
bool keepsItsBuffer(CFunction function) {
  final documentation = function.documentation.toLowerCase();
  return documentation.contains('must remain valid') ||
      documentation.contains('must be valid for the lifetime');
}

/// The doc comment for a wrapper, with any warning the header carries.
String _docFor(CFunction function, String indent) {
  final buffer = StringBuffer('$indent/// Wraps `${function.name}`.\n');
  final out = function.parameters.lastOrNull;
  if (out != null &&
      out.isHandleOut &&
      _handles.isOwned(_constHandle(out.type) ?? '')) {
    buffer
      ..writeln('$indent///')
      ..writeln(
          '$indent/// The address only, to compare with the `handle` of the')
      ..writeln(
          '$indent/// ${dartNameOf(out.pointee)} it is. That one still owns it.');
  }
  if (keepsItsBuffer(function)) {
    buffer
      ..writeln('$indent///')
      ..writeln(
          '$indent/// Keeps the buffer it is given rather than copying it, so that')
      ..writeln(
          '$indent/// memory must outlive the handle. It is the caller\'s to allocate')
      ..writeln(
          '$indent/// and to free, and freeing it first leaves the handle pointing')
      ..writeln('$indent/// at nothing.');
  }
  return buffer.toString();
}

/// Why a function was left out, for unmapped.txt.
String _why(CFunction function) {
  if (function.takesCallback) return 'takes a callback, which needs a wrapper';

  // A buffer the callee keeps is the one shape that must not be generated. The
  // arena frees on return, so the generated wrapper would compile and hand back
  // something pointing at freed memory. The header says when this applies, and
  // saying so here is the difference between a missing rule and a decision
  // somebody has to make.
  if (keepsItsBuffer(function)) {
    return 'keeps the buffer it is given, so an arena cannot own it. Needs a '
        'wrapper that keeps it alive as long as the handle';
  }
  if (function.parameters.isEmpty) return 'takes nothing this can act on';
  for (final parameter in function.parameters) {
    if (map(parameter.type) == null && !parameter.isHandleOut) {
      return 'parameter ${parameter.name} is ${parameter.type}';
    }
  }
  return 'returns ${function.returns}';
}

/// The seam, the backend and the classes above it.
Emitted emit(List<CFunction> functions, List<CConstant> constants) {
  _declared = {for (final function in functions) function.name};
  _handles = _Handles(functions);
  final skipped = <String>[];
  final byOwner = <String, List<CFunction>>{};
  for (final function in functions) {
    byOwner.putIfAbsent(function.owner ?? _globals, () => []).add(function);
  }

  final declarations = StringBuffer();
  final implementations = StringBuffer();
  final refusals = StringBuffer();
  final files = <String, String>{};
  var wrappers = 0;

  // Globals first, so the interface reads in the order the header does.
  final globalMethods = StringBuffer();
  for (final function in byOwner.remove(_globals) ?? <CFunction>[]) {
    final wrapped = _wrap(function, null, null);
    if (wrapped == null) {
      skipped.add('${function.name}: ${_why(function)}');
      continue;
    }
    declarations.writeln(wrapped.declaration);
    implementations.writeln(wrapped.implementation);
    refusals.writeln(wrapped.unsupported);
    globalMethods.writeln(wrapped.method);
    wrappers++;
  }

  for (final entry in byOwner.entries) {
    final owner = entry.key;
    final dartName = dartNameOf(owner);
    final body = StringBuffer();

    final destructor = entry.value.where((f) => f.isDestructor).firstOrNull;
    final subtype = _handles.subtypes[owner];
    if (destructor == null &&
        subtype == null &&
        !_handles.views.contains(owner)) {
      for (final f in entry.value) {
        skipped.add('${f.name}: nothing says who owns $owner');
      }
      continue;
    }

    // Every handle frees itself the same way, so that one is written here
    // rather than mapped like the rest. A view and a subtype have none.
    if (destructor != null) {
      final destroy = _callName(destructor);
      declarations.writeln('  /// Wraps `${destructor.name}`.\n'
          '  void $destroy(GenAiPtr handle);\n');
      implementations.writeln('  @override\n'
          '  void $destroy(GenAiPtr handle) =>\n'
          '      ${destructor.name}(pointer<$owner>(handle));\n');
      refusals.writeln('  @override\n'
          '  void $destroy(GenAiPtr handle) =>\n'
          "      throw const GenAiUnsupported('$destroy');\n");
      body.writeln('  @override\n'
          '  void destroy(GenAiPtr handle) => _calls.$destroy(handle);\n');
      wrappers++;
    }

    for (final function in entry.value) {
      if (function.isDestructor) continue;
      final wrapped = _wrap(function, owner, dartName);
      if (wrapped == null) {
        skipped.add('${function.name}: ${_why(function)}');
        continue;
      }
      declarations.writeln(wrapped.declaration);
      implementations.writeln(wrapped.implementation);
      refusals.writeln(wrapped.unsupported);
      // Called by the subtype's constructor instead.
      if (function != subtype?.convert) body.writeln(wrapped.method);
      wrappers++;
    }

    files[_fileNameFor(owner)] =
        _classFile(owner: owner, dartName: dartName, body: body.toString());
  }

  if (globalMethods.isNotEmpty) {
    files['genai.g.dart'] = _globalsFile(globalMethods.toString());
  }
  if (constants.isNotEmpty) {
    files['constants.g.dart'] = _constantsFile(constants);
  }

  final parts = files.keys.toList()..sort();
  files['api.dart'] = _libraryFile(parts);
  files['../backend/interface.dart'] = _interfaceFile(declarations.toString());
  files['../backend/ffi_generated.g.dart'] =
      _ffiFile(implementations.toString());
  files['../backend/unsupported_generated.g.dart'] =
      _unsupportedFile(refusals.toString());
  return Emitted(files: files, skipped: skipped, wrappers: wrappers);
}

/// One call in its three forms, or null when something about it is not
/// understood.
///
/// [owner] is null for a function that belongs to no handle, which becomes a
/// top level function rather than a method.
Wrapped? _wrap(CFunction function, String? owner, String? dartName) {
  if (function.takesCallback) return null;
  final parameters = function.parameters;
  final out = _outOf(function);

  // A call that writes a borrowed array as two out parameters at once, the
  // pointer and its length. Detected before the loop below, which would
  // otherwise reject the pointer half as a type it does not know.
  CParameter? arrayOut;
  if (out != null &&
      out.type.replaceAll(' ', '') == 'size_t*' &&
      parameters.length >= 2) {
    final before = parameters[parameters.length - 2];
    if (before.isHandleOut && nativeSlot(before.pointee) != null) {
      arrayOut = before;
    }
  }

  final selfIndex = owner == null
      ? -1
      : parameters.indexWhere((p) => p.pointee == owner && !p.isHandleOut);
  final isFactory =
      owner != null && out != null && out.pointee == owner && selfIndex < 0;
  if (owner != null && !isFactory && selfIndex < 0) return null;

  // The three parameter lists: what the interface declares, what the backend
  // passes on, and what the class above takes.
  final declared = <String>[];
  final forwarded = <String>[];
  final passed = <String>[];
  final prologue = <String>[];

  // The Dart signature leads with the handle, which is the convention on this
  // side. The forwarded call follows the C order instead, because the receiver
  // is not always first there: OgaAppendTokenSequence takes it last.
  if (owner != null && !isFactory) {
    declared.add('GenAiPtr handle');
    passed.add(_handles.subtypes.containsKey(owner) ? '_self' : 'handle');
  }

  for (var i = 0; i < parameters.length; i++) {
    final parameter = parameters[i];
    if (parameter == out || parameter == arrayOut) continue;
    if (owner != null && !isFactory && i == selfIndex) {
      forwarded.add('pointer<$owner>(handle)');
      continue;
    }

    if (_isStringMap(parameters, i)) {
      // Keys and values travel as separate arrays of the same length, which is
      // one map. Iterated once so the two stay in step.
      final keys = _dartParameterName(parameter.name);
      final values = _dartParameterName(parameters[i + 1].name);
      const name = 'options';
      declared.add('Map<String, String> $name');
      passed.add(name);
      prologue.add(
        'final $keys = arena<Pointer<Char>>($name.length);\n'
        '      final $values = arena<Pointer<Char>>($name.length);\n'
        '      var n = 0;\n'
        '      for (final entry in $name.entries) {\n'
        '        $keys[n] = cString(arena, entry.key);\n'
        '        $values[n] = cString(arena, entry.value);\n'
        '        n++;\n'
        '      }',
      );
      forwarded.add(keys);
      forwarded.add(values);
      forwarded.add('$name.length');
      i += 2;
      continue;
    }

    if (_isBufferList(parameters, i)) {
      final name = _dartParameterName(parameter.name);
      declared.add('List<Uint8List> $name');
      passed.add(name);
      prologue.add(
        'final ${name}Data = arena<Pointer<Void>>($name.length);\n'
        '      final ${name}Sizes = arena<Size>($name.length);\n'
        '      for (var i = 0; i < $name.length; i++) {\n'
        '        final bytes = arena<Uint8>($name[i].length);\n'
        '        for (var b = 0; b < $name[i].length; b++) {\n'
        '          bytes[b] = $name[i][b];\n'
        '        }\n'
        '        ${name}Data[i] = bytes.cast();\n'
        '        ${name}Sizes[i] = $name[i].length;\n'
        '      }',
      );
      forwarded.add('${name}Data');
      forwarded.add('${name}Sizes');
      forwarded.add('$name.length');
      i += 2;
      continue;
    }

    final list = _asList(parameters, i);
    if (list != null) {
      final name = _dartParameterName(parameter.name);
      declared.add('${list.dart} $name');
      passed.add(name);
      prologue.add(list.setUp(name));
      forwarded.add(list.cast ? '${name}Native.cast()' : '${name}Native');
      forwarded.add('$name.length');
      i++;
      continue;
    }

    final mapped = map(parameter.type);
    if (mapped == null) return null;
    var name = _dartParameterName(parameter.name);
    // The receiver is always called `handle`, so a parameter of that name has
    // to give way: `OgaRuntimeSettingsSetHandle` takes one.
    if (name == 'handle' && owner != null) name = 'value';
    if (mapped.isString) {
      declared.add('String $name');
      forwarded.add('cString(arena, $name)');
    } else if (mapped.isHandle) {
      declared.add('GenAiPtr $name');
      forwarded.add('pointer<${parameter.pointee}>($name)');
    } else if (isEnumType(parameter.type)) {
      // The seam carries the integer, which is what the C API takes and what
      // the web side could pass. ffigen's wrapper declares the Dart enum, so
      // it is rebuilt here rather than being widened there.
      declared.add('int $name');
      forwarded.add('${parameter.type.trim()}.fromValue($name)');
    } else if (mapped.isRawPointer) {
      // Raw memory and callbacks cross as an address, like handles, so that
      // the interface stays spellable on a platform without dart:ffi.
      declared.add('GenAiPtr $name');
      forwarded.add('pointer<${mapped.nativePointee}>($name)');
    } else {
      declared.add('${mapped.dart} $name');
      forwarded.add(name);
    }
    passed.add(name);
  }

  final name = _callName(function);
  final setUp =
      prologue.isEmpty ? '' : '${prologue.map((l) => '      $l').join('\n')}\n';
  final signature = declared.join(', ');
  final arguments = passed.join(', ');

  String? returns;
  String body;

  final producesHandle =
      out != null && out.isHandleOut && out.pointee.startsWith('Oga');

  // A const handle belongs to whoever returned it. One whose type can be owned
  // is passed on as an address, because a class for it would offer a release.
  final borrowed = _constHandle(producesHandle ? out.type : function.returns);
  final view = _handles.views.contains(borrowed) ? borrowed : null;
  if (producesHandle && borrowed == null && !_handles.isOwned(out.pointee)) {
    return null;
  }
  if (arrayOut != null) {
    final slot = nativeSlot(arrayOut.pointee)!;
    final dart = map(arrayOut.pointee)!.dart;
    returns = 'List<$dart>';
    // Copied out, not viewed: the array belongs to the handle and is only good
    // until it next moves on.
    body = '''
$setUp      final out = arena<Pointer<$slot>>();
      final count = arena<Size>();
      check(${function.name}(${[...forwarded, 'out', 'count'].join(', ')}));
      final data = out.value;
      return List<$dart>.generate(count.value, (i) => data[i]);''';
  } else if (out != null && out.type.replaceAll(' ', '') == 'void**') {
    // Raw memory the call points at: the tensor's own buffer, or whatever the
    // caller parked on the request. Handed back as an address for the same
    // reason it goes in as one, and it stays the caller's to reason about.
    returns = 'GenAiPtr';
    body = '''
$setUp      final out = arena<Pointer<Void>>();
      check(${function.name}(${[...forwarded, 'out'].join(', ')}));
      return handleOf(out.value);''';
  } else if (isFactory || producesHandle) {
    final produced = isFactory ? owner : out.pointee;
    returns = 'GenAiPtr';
    body = '''
$setUp      final out = arena<Pointer<$produced>>();
      check(${function.name}(${[...forwarded, 'out'].join(', ')}));
      return handleOf(out.value);''';
  } else if (_counterpartCount(function) != null &&
      function.returns.contains('int32_t*')) {
    final count = _counterpartCount(function)!;
    returns = 'List<int>';
    // Copied out rather than viewed. The array belongs to the handle and stays
    // valid only until it next generates, so a view would go stale silently.
    body = '''
      final length = $count(${forwarded.join(', ')});
      final data = ${function.name}(${forwarded.join(', ')});
      return List<int>.generate(length, (i) => data[i]);''';
  } else if (!function.canFail) {
    final mapped = map(function.returns);
    if (mapped == null || prologue.isNotEmpty) return null;
    final call = '${function.name}(${forwarded.join(', ')})';
    if (mapped.isHandle) {
      final converts = function == _handles.subtypes[owner]?.convert;
      if (borrowed == null && !converts) return null;
      returns = 'GenAiPtr';
      body = '      return handleOf($call);';
    } else if (mapped.isString) {
      // Returned directly, so it belongs to the handle, and null means none.
      returns = 'String?';
      body = '      return readCString($call);';
    } else {
      returns = mapped.dart;
      body = mapped.dart == 'void' ? '      $call;' : '      return $call;';
    }
  } else if (out == null) {
    returns = 'void';
    body = '$setUp      check(${function.name}(${forwarded.join(', ')}));';
  } else {
    final scalar = map(out.type.replaceFirst('*', ''));
    if (scalar == null) return null;
    if (scalar.isString) {
      returns = 'String';
      final take = function.transfersString ? 'takeCString' : 'borrowedCString';
      body = '''
$setUp      final out = arena<Pointer<Char>>();
      check(${function.name}(${[...forwarded, 'out'].join(', ')}));
      return $take(out.value);''';
    } else {
      final slot = nativeSlot(out.type.replaceFirst('*', ''));
      if (slot == null) return null;
      returns = scalar.dart;
      body = '''
$setUp      final out = arena<$slot>();
      check(${function.name}(${[...forwarded, 'out'].join(', ')}));
      return out.value;''';
    }
  }

  final declaration = '${_docFor(function, '  ')}'
      '  $returns $name($signature);\n';
  final implementation = '  @override\n'
      '  $returns $name($signature) => withArena((arena) {\n'
      '$body\n'
      '      });\n';

  // What the class above offers. It names no pointer type and does no
  // marshalling: that is the backend's job, on the other side of the seam.
  final String method;
  if (owner == null) {
    method = '${_docFor(function, '')}'
        '$returns ${_lowerFirst(name)}($signature) =>\n'
        '    _calls.$name($arguments);\n';
  } else if (isFactory) {
    final type = dartName!;
    var named = function.name.substring(3);
    if (named.startsWith('Create')) named = named.substring('Create'.length);
    final constructor = named == type
        ? 'factory $type'
        : named.startsWith(type)
            ? 'factory $type.${_lowerFirst(named.substring(type.length))}'
            : 'factory $type.${_lowerFirst(named)}';
    method = '${_docFor(function, '  ')}'
        '  $constructor($signature) =>\n'
        '      $type._(_calls.$name($arguments));\n';
  } else {
    final produced = producesHandle && borrowed == null ? out.pointee : null;
    final call = '_calls.$name($arguments)';
    final methodName = _methodName(function, owner);
    method = view != null
        ? '${_docFor(function, '  ')}'
            '  ${dartNameOf(view)}? $methodName(${_above(declared)}) {\n'
            '    final view = $call;\n'
            '    return view.isNull ? null : ${dartNameOf(view)}._(view, this);\n'
            '  }\n'
        : produced != null
            ? '${_docFor(function, '  ')}'
                '  ${dartNameOf(produced)} $methodName(${_above(declared)}) =>\n'
                '      ${dartNameOf(produced)}._($call);\n'
            : '${_docFor(function, '  ')}'
                '  $returns $methodName(${_above(declared)}) => $call;\n';
  }

  return Wrapped(
    declaration: declaration,
    implementation: implementation,
    unsupported: '  @override\n'
        '  $returns $name($signature) =>\n'
        "      throw const GenAiUnsupported('$name');\n",
    method: method,
  );
}

/// The signature a class method takes, which is the declared one without the
/// receiver: the class already knows its own handle.
String _above(List<String> declared) =>
    declared.where((d) => d != 'GenAiPtr handle').join(', ');

String _globalsFile(String body) => '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.
//
// The functions that belong to no handle: logging, telemetry, the process wide
// device selection, and provider registration.

part of 'api.dart';

$body''';

String _constantsFile(List<CConstant> constants) {
  final buffer = StringBuffer('''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';
''');
  for (final type in {for (final constant in constants) constant.type}) {
    buffer.writeln('\n/// The values of `$type`.\n'
        'abstract final class ${dartNameOf(type)} {');
    for (final constant in constants.where((c) => c.type == type)) {
      buffer.writeln('  static const int ${_lowerFirst(constant.name)} = '
          '${constant.value};');
    }
    buffer.writeln('}');
  }
  return buffer.toString();
}

String _typedData(String body) =>
    body.contains('Uint8List') ? "import 'dart:typed_data';\n\n" : '';

String _interfaceFile(String body) => '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The boundary between the shared code and a backend.
///
/// One interface, taking Dart types and [GenAiPtr]. Nothing here mentions
/// `dart:ffi`, so everything above this line compiles for the web as well as
/// for native. Only handles cross as [GenAiPtr]; everything else crosses as a
/// Dart value.
library;

${_typedData(body)}import 'types.dart';

/// The calls a backend has to be able to make.
///
/// Failures throw [GenAiException]. The C API reports them by returning a
/// result object that has to be read and released, and the backend does that;
/// nothing above this line sees one.
abstract interface class GenAiCalls {
$body}
''';

String _ffiFile(String body) => '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The generated half of the native backend.
///
/// Marshals Dart values into the arena, forwards to the generated bindings, and
/// turns a failed `OgaResult` into a [GenAiException]. Every call in the header
/// is here, which is why nothing in it needed a decision.
///
/// A mixin rather than the backend itself, so that ffi_calls.dart can override
/// any of it. A call that needs validation, or a lifetime the signature cannot
/// state, is written there and replaces the version below. The compiler checks
/// the two agree, so an override cannot drift from the interface.
library;

import 'dart:ffi';
${_typedData(body)}
import '../bindings/genai_bindings.g.dart';
import 'ffi_support.dart';
import 'interface.dart';
import 'types.dart';

/// Every GenAI call, forwarded to the native library.
base mixin GeneratedFfiCalls implements GenAiCalls {
$body}
''';

String _unsupportedFile(String body) => '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The backend for a platform GenAI has no build for.
///
/// Upstream publishes no WebAssembly library, so every call refuses rather
/// than pretending. The point is that the package still compiles into a web
/// application: an application that uses GenAI on native and something else on
/// the web should not fail to build because of an import.
///
/// It names nothing native, which is what lets it be the web half of the
/// conditional export in calls.dart.
library;

${_typedData(body)}import 'interface.dart';
import 'types.dart';

/// Every GenAI call, refusing.
base mixin GeneratedUnsupportedCalls implements GenAiCalls {
$body}
''';

String _classFile({
  required String owner,
  required String dartName,
  required String body,
}) {
  final subtype = _handles.subtypes[owner];
  final String declaration;
  if (subtype != null) {
    final base = dartNameOf(subtype.base);
    declaration = '''
/// Wraps the `$owner` handle.
///
/// A [$base], so it is released like one.
final class $dartName extends $base {
  $dartName._(this._own) : super._(_calls.${_callName(subtype.convert)}(_own));

  final GenAiPtr _own;

  /// This handle under its own type, which [handle] is not.
  GenAiPtr get _self {
    handle; // Refuses a released one.
    return _own;
  }
''';
  } else if (_handles.views.contains(owner)) {
    declaration = '''
/// A view of an `$owner`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class $dartName extends GenAiView {
  $dartName._(super.handle, super.source);
''';
  } else {
    declaration = '''
/// Wraps the `$owner` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class $dartName extends GenAiHandle {
  $dartName._(super.handle);
''';
  }
  return '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

$declaration
$body}
''';
}

String _libraryFile(Iterable<String> parts) => '''
// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

/// The generated classes over the GenAI API.
///
/// One library rather than one per type, because they construct each other and
/// a private constructor is private to its library.
library;

import 'dart:typed_data';

import '../backend/calls.dart';
import '../backend/interface.dart';
import '../backend/types.dart';

export '../backend/types.dart'
    show
        GenAiException,
        GenAiFunctionUnavailable,
        GenAiHandle,
        GenAiPtr,
        GenAiUnsupported,
        GenAiView;

${parts.map((p) => "part '$p';").join('\n')}

/// The backend for this platform, made once.
final GenAiCalls _calls = createCalls();
''';
