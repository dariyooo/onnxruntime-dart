// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaEngineCapabilities` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class EngineCapabilities extends GenAiHandle {
  EngineCapabilities._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyEngineCapabilities(handle);

  /// Wraps `OgaEngineCapabilitiesGetConfiguredMaxBatchSize`.
  int getConfiguredMaxBatchSize() =>
      _calls.engineCapabilitiesGetConfiguredMaxBatchSize(handle);

  /// Wraps `OgaEngineCapabilitiesGetMaxScheduledTokens`.
  int getMaxScheduledTokens() =>
      _calls.engineCapabilitiesGetMaxScheduledTokens(handle);

  /// Wraps `OgaEngineCapabilitiesGetMaxRequestLength`.
  int getMaxRequestLength() =>
      _calls.engineCapabilitiesGetMaxRequestLength(handle);
}
