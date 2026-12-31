// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaMtpGenerator` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class MtpGenerator extends GenAiHandle {
  MtpGenerator._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyMtpGenerator(handle);

  /// Wraps `OgaMtpGenerator_AppendTokens`.
  void appendTokens(List<int> inputIds) =>
      _calls.mtpGeneratorAppendTokens(handle, inputIds);

  /// Wraps `OgaMtpGenerator_GenerateNextToken`.
  void generateNextToken() => _calls.mtpGeneratorGenerateNextToken(handle);

  /// Wraps `OgaMtpGenerator_Reset`.
  void reset() => _calls.mtpGeneratorReset(handle);

  /// Wraps `OgaMtpGenerator_IsDone`.
  bool isDone() => _calls.mtpGeneratorIsDone(handle);

  /// Wraps `OgaMtpGenerator_GetSequenceCount`.
  int getSequenceCount() => _calls.mtpGeneratorGetSequenceCount(handle);

  /// Wraps `OgaMtpGenerator_GetSequenceData`.
  List<int> getSequenceData() => _calls.mtpGeneratorGetSequenceData(handle);

  /// Wraps `OgaMtpGenerator_GetForwardCount`.
  int getForwardCount() => _calls.mtpGeneratorGetForwardCount(handle);

  /// Wraps `OgaMtpGenerator_GetAcceptCount`.
  int getAcceptCount() => _calls.mtpGeneratorGetAcceptCount(handle);

  /// Wraps `OgaMtpGenerator_GetTrialCount`.
  int getTrialCount() => _calls.mtpGeneratorGetTrialCount(handle);

  /// Wraps `OgaMtpGenerator_GetSpeculativeStats`.
  SpeculativeStats getSpeculativeStats() =>
      SpeculativeStats._(_calls.mtpGeneratorGetSpeculativeStats(handle));
}
