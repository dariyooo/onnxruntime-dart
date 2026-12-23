/// Minimal session creation over the raw bindings.
///
/// Enough to answer one question: does this binary contain the kernels a model
/// needs? ONNX Runtime resolves every operator at session initialisation, so a
/// model that loads is proof its operators are registered, and a missing one
/// fails with a message naming the domain and op.
///
/// Deliberately not the eventual `Session` type. This exists to test the
/// artifact, not to be an API.
library;

import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:onnxruntime_core/src/bindings/ort_bindings.g.dart';

import 'ort_library.dart';

/// The result of trying to load a model.
typedef LoadResult = ({bool ok, String? error});

/// Creates and immediately destroys a session for [model].
///
/// Returns `ok: true` when every operator resolved, otherwise the runtime's
/// error message.
LoadResult tryLoadModel(Uint8List model) {
  final api = _api;
  final env = _env;
  final arena = Arena();
  try {
    final optionsOut = arena<Pointer<OrtSessionOptions>>();
    _check(
      api,
      api.CreateSessionOptions.asFunction<
          Pointer<OrtStatus> Function(Pointer<Pointer<OrtSessionOptions>>)>()(
        optionsOut,
      ),
    );
    final options = optionsOut.value;

    final buffer = arena<Uint8>(model.length);
    buffer.asTypedList(model.length).setAll(0, model);

    final sessionOut = arena<Pointer<OrtSession>>();
    final status = api.CreateSessionFromArray.asFunction<
        Pointer<OrtStatus> Function(Pointer<OrtEnv>, Pointer<Void>, int,
            Pointer<OrtSessionOptions>, Pointer<Pointer<OrtSession>>)>()(
      env,
      buffer.cast(),
      model.length,
      options,
      sessionOut,
    );

    final LoadResult result;
    if (status == nullptr) {
      api.ReleaseSession.asFunction<void Function(Pointer<OrtSession>)>()(
          sessionOut.value);
      result = (ok: true, error: null);
    } else {
      result = (ok: false, error: _takeMessage(api, status));
    }

    api.ReleaseSessionOptions.asFunction<
        void Function(Pointer<OrtSessionOptions>)>()(options);
    return result;
  } finally {
    arena.releaseAll();
  }
}

/// Resolved once. Reopening the library and recreating the environment per call
/// is slow, and releasing the environment is wrong: `CreateEnv` hands back a
/// process-wide singleton, so releasing it from here tears down an environment
/// other isolates are still using.
final OrtApi _api = () {
  final base = OrtBindings(openOrtLibrary()).OrtGetApiBase();
  final api = base.ref.GetApi
      .asFunction<Pointer<OrtApi> Function(int)>()(negotiatedApiVersion);
  if (api == nullptr) {
    throw StateError('runtime rejected API version $negotiatedApiVersion');
  }
  return api.ref;
}();

/// The process-wide environment. Never released, for the reason above.
final Pointer<OrtEnv> _env = () {
  final arena = Arena();
  try {
    final out = arena<Pointer<OrtEnv>>();
    _check(
      _api,
      _api.CreateEnv.asFunction<
          Pointer<OrtStatus> Function(
            int,
            Pointer<Char>,
            Pointer<Pointer<OrtEnv>>,
          )>()(
        OrtLoggingLevel.ORT_LOGGING_LEVEL_ERROR.value,
        'onnxruntime_core_test'.toNativeUtf8(allocator: arena).cast(),
        out,
      ),
    );
    return out.value;
  } finally {
    arena.releaseAll();
  }
}();

/// Reads and releases [status].
String _takeMessage(OrtApi api, Pointer<OrtStatus> status) {
  final message = api.GetErrorMessage.asFunction<
          Pointer<Char> Function(Pointer<OrtStatus>)>()(status)
      .cast<Utf8>()
      .toDartString();
  api.ReleaseStatus.asFunction<void Function(Pointer<OrtStatus>)>()(status);
  return message;
}

void _check(OrtApi api, Pointer<OrtStatus> status) {
  if (status != nullptr) throw StateError(_takeMessage(api, status));
}
