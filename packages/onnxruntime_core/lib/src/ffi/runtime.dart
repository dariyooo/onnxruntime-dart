/// Entry point into the ONNX Runtime C API.
///
/// `OrtGetApiBase` is the only symbol the library exports as a free function.
/// Every other call is a field on the `OrtApi` struct it hands back, so binding
/// this one function is enough to reach the entire API. That is also why
/// choosing a runtime costs so little: it is one binding, resolved once.
///
/// This package ships no binaries. The library comes from
/// `onnxruntime_binaries`, whose version is the ONNX Runtime version:
///
/// ```yaml
/// dependencies:
///   onnxruntime_core: ^0.1.0
///   onnxruntime_binaries: ^1.29.0
/// ```
///
/// One package rather than one per variant, so exactly one library can ever be
/// installed. Two packages could both be depended on, and pub has no way to
/// say that two packages are mutually exclusive.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../bindings/ort_bindings.g.dart';
import '../exceptions.dart';
import '../supported.dart';
import '../version.g.dart';
import 'environment.dart';

export '../exceptions.dart' show OrtAbiMismatch, OrtFunctionUnavailable;

@Native<Pointer<OrtApiBase> Function()>(
  symbol: 'OrtGetApiBase',
  assetId: 'package:onnxruntime_binaries/onnxruntime',
)
external Pointer<OrtApiBase> _apiBase();

/// Thrown when no runtime is installed.
final class OrtRuntimeMissing implements Exception {
  const OrtRuntimeMissing();

  @override
  String toString() =>
      'No ONNX Runtime is installed. onnxruntime_core ships the bindings but '
      'no binaries, so add the runtime to pubspec.yaml:\n'
      '\n'
      '  dependencies:\n'
      '    onnxruntime_binaries: ^$ortVersion\n';
}

/// Whether the installed runtime was built with the on-device training APIs.
///
/// True when `onnxruntime_binaries` was asked for the `full` variant. Read from
/// the library rather than from configuration, because the library is what has
/// to support the call: ONNX Runtime returns null here on a build without it.
bool trainingIsAvailable() => _trainingApi() != nullptr;

Pointer<OrtTrainingApi> _trainingApi() => ortApi()
    .ref
    .GetTrainingApi
    .asFunction<Pointer<OrtTrainingApi> Function(int)>()(_boundApiVersion);

/// The on-device training API: checkpoints, train and optimizer steps, and
/// exporting an inference model when you are done.
///
/// A separate struct of function pointers, reached the same way as [ortApi].
/// Only the `full` variant of `onnxruntime_binaries` has it, because it has to
/// be compiled in. Throws [OrtTrainingUnavailable] otherwise rather than
/// handing back a null nobody would check.
Pointer<OrtTrainingApi> trainingApi() {
  final api = _trainingApi();
  if (api == nullptr) throw const OrtTrainingUnavailable();

  // Every training call logs, and ONNX Runtime registers its default logger
  // when an environment is first created. A training program starts at a
  // checkpoint rather than at a session, so without this the first call fails
  // with "Attempt to use DefaultLogger but none has been registered", which
  // says nothing about what to do. The environment is a process-wide lookup
  // after the first call, so asking for it here costs nothing.
  OrtEnvironment.instance();
  return api;
}

/// Thrown when the installed runtime was built without training.
final class OrtTrainingUnavailable implements Exception {
  const OrtTrainingUnavailable();

  @override
  String toString() =>
      'This ONNX Runtime was built without the training APIs. They cannot be '
      'loaded at run time, so ask for the build that has them:\n'
      '\n'
      '  hooks:\n'
      '    user_defines:\n'
      '      onnxruntime_binaries:\n'
      '        variant: full\n';
}

/// The version of ONNX Runtime that is loaded, such as `1.29.0`.
String runtimeVersion() => _apiBase()
    .ref
    .GetVersionString
    .asFunction<Pointer<Char> Function()>()()
    .cast<Utf8>()
    .toDartString();

/// The C API version of the loaded runtime, which is its minor version.
final int loadedApiVersion = int.parse(runtimeVersion().split('.')[1]);

/// The API version to ask the runtime for.
///
/// Not simply `ORT_API_VERSION`: a runtime refuses a version newer than itself,
/// and logs an error as it does.
int get _boundApiVersion =>
    loadedApiVersion < ORT_API_VERSION ? loadedApiVersion : ORT_API_VERSION;

/// Throws [OrtFunctionUnavailable] if the loaded runtime predates [version].
///
/// Called before touching a function added after [minimumApiVersion]. An older
/// runtime's table ends before it, so reading the pointer would read whatever
/// lies behind the table.
void requireApi(int version, String function) {
  if (loadedApiVersion < version) {
    throw OrtFunctionUnavailable(function, version, runtimeVersion());
  }
}

/// The `OrtApi` of the loaded runtime.
///
/// Throws [OrtAbiMismatch] when the runtime is older than
/// [minimumApiVersion]. On one that is older than these bindings, functions
/// added since are out of bounds. The generated wrappers check for that, and
/// code calling through the struct directly has to call [requireApi] itself.
Pointer<OrtApi> ortApi() {
  final base = _apiBase();
  final api = loadedApiVersion < minimumApiVersion
      ? nullptr
      : base.ref.GetApi
          .asFunction<Pointer<OrtApi> Function(int)>()(_boundApiVersion);
  if (api == nullptr) {
    throw OrtAbiMismatch(minimumApiVersion, runtimeVersion());
  }
  return api;
}
