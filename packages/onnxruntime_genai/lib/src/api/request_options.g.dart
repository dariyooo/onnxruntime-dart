// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaRequestOptions` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class RequestOptions extends GenAiHandle {
  RequestOptions._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyRequestOptions(handle);

  /// Wraps `OgaCreateRequestOptions`.
  factory RequestOptions() => RequestOptions._(_calls.createRequestOptions());

  /// Wraps `OgaRequestOptionsSetMaxSessionTokens`.
  void setMaxSessionTokens(int maxSessionTokens) =>
      _calls.requestOptionsSetMaxSessionTokens(handle, maxSessionTokens);
}
