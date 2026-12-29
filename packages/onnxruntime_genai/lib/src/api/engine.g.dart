// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaEngine` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class Engine extends GenAiHandle {
  Engine._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyEngine(handle);

  /// Wraps `OgaEngineGetCapabilities`.
  EngineCapabilities getCapabilities() =>
      EngineCapabilities._(_calls.engineGetCapabilities(handle));

  /// Wraps `OgaCreateEngineEventBuffer`.
  EngineEventBuffer createEngineEventBuffer(int capacity) =>
      EngineEventBuffer._(_calls.createEngineEventBuffer(handle, capacity));

  /// Wraps `OgaEngineRun`.
  void run(GenAiPtr buffer) => _calls.engineRun(handle, buffer);

  /// Wraps `OgaEngineHasPendingRequests`.
  bool hasPendingRequests() => _calls.engineHasPendingRequests(handle);

  /// Wraps `OgaEngineCreateRequest`.
  Request createRequest(GenAiPtr options) =>
      Request._(_calls.engineCreateRequest(handle, options));

  /// Wraps `OgaEngineMaxDraftTokensPerProposal`.
  int maxDraftTokensPerProposal() =>
      _calls.engineMaxDraftTokensPerProposal(handle);

  /// Wraps `OgaEngineGetSpeculativeStats`.
  SpeculativeStats getSpeculativeStats() =>
      SpeculativeStats._(_calls.engineGetSpeculativeStats(handle));
}
