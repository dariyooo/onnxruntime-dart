// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaPostProcessor` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class PostProcessor extends GenAiHandle {
  PostProcessor._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyPostProcessor(handle);

  /// Wraps `OgaPostProcessorProcessNext`.
  void processNext() => _calls.postProcessorProcessNext(handle);

  /// Wraps `OgaPostProcessorFinalize`.
  void finalize() => _calls.postProcessorFinalize(handle);

  /// Wraps `OgaPostProcessorReset`.
  void reset() => _calls.postProcessorReset(handle);
}
