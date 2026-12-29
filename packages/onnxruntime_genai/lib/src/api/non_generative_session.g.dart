// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaNonGenerativeSession` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class NonGenerativeSession extends GenAiHandle {
  NonGenerativeSession._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyNonGenerativeSession(handle);

  /// Wraps `OgaNonGenerativeSessionRunJson`.
  String runJson(String request, int requestLength) =>
      _calls.nonGenerativeSessionRunJson(handle, request, requestLength);
}
