// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaTurnOptions` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class TurnOptions extends GenAiHandle {
  TurnOptions._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyTurnOptions(handle);

  /// Wraps `OgaTurnOptionsSetMaxGeneratedTokens`.
  void setMaxGeneratedTokens(int maxGeneratedTokens) =>
      _calls.turnOptionsSetMaxGeneratedTokens(handle, maxGeneratedTokens);

  /// Wraps `OgaTurnOptionsSetMinGeneratedTokens`.
  void setMinGeneratedTokens(int minGeneratedTokens) =>
      _calls.turnOptionsSetMinGeneratedTokens(handle, minGeneratedTokens);

  /// Wraps `OgaTurnOptionsSetDoSample`.
  void setDoSample(bool doSample) =>
      _calls.turnOptionsSetDoSample(handle, doSample);

  /// Wraps `OgaTurnOptionsSetTemperature`.
  void setTemperature(double temperature) =>
      _calls.turnOptionsSetTemperature(handle, temperature);

  /// Wraps `OgaTurnOptionsSetTopP`.
  void setTopP(double topP) => _calls.turnOptionsSetTopP(handle, topP);

  /// Wraps `OgaTurnOptionsSetTopK`.
  void setTopK(int topK) => _calls.turnOptionsSetTopK(handle, topK);

  /// Wraps `OgaTurnOptionsSetRepetitionPenalty`.
  void setRepetitionPenalty(double repetitionPenalty) =>
      _calls.turnOptionsSetRepetitionPenalty(handle, repetitionPenalty);

  /// Wraps `OgaTurnOptionsSetNoRepeatNgramSize`.
  void setNoRepeatNgramSize(int noRepeatNgramSize) =>
      _calls.turnOptionsSetNoRepeatNgramSize(handle, noRepeatNgramSize);

  /// Wraps `OgaTurnOptionsSetSeed`.
  void setSeed(int seed) => _calls.turnOptionsSetSeed(handle, seed);

  /// Wraps `OgaTurnOptionsClearSeed`.
  void clearSeed() => _calls.turnOptionsClearSeed(handle);

  /// Wraps `OgaTurnOptionsSetStopStrings`.
  void setStopStrings(GenAiPtr stopStrings) =>
      _calls.turnOptionsSetStopStrings(handle, stopStrings);

  /// Wraps `OgaTurnOptionsSetGuidance`.
  void setGuidance(String guidanceType, String guidanceData) =>
      _calls.turnOptionsSetGuidance(handle, guidanceType, guidanceData);

  /// Wraps `OgaTurnOptionsClearGuidance`.
  void clearGuidance() => _calls.turnOptionsClearGuidance(handle);

  /// Wraps `OgaTurnOptionsReset`.
  void reset() => _calls.turnOptionsReset(handle);

  /// Wraps `OgaTurnOptionsSetDelimitedGuidance`.
  void setDelimitedGuidance(
          int openingToken, int closingToken, String grammar) =>
      _calls.turnOptionsSetDelimitedGuidance(
          handle, openingToken, closingToken, grammar);
}
