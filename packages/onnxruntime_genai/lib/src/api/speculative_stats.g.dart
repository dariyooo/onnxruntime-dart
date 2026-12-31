// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaSpeculativeStats` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class SpeculativeStats extends GenAiHandle {
  SpeculativeStats._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroySpeculativeStats(handle);

  /// Wraps `OgaSpeculativeStatsGetCount`.
  int getCount(String name) => _calls.speculativeStatsGetCount(handle, name);

  /// Wraps `OgaSpeculativeStatsGetAcceptanceLengthCount`.
  int getAcceptanceLengthCount(int acceptedLength) =>
      _calls.speculativeStatsGetAcceptanceLengthCount(handle, acceptedLength);

  /// Wraps `OgaSpeculativeStatsGetAcceptanceLengthHistogramSize`.
  int getAcceptanceLengthHistogramSize() =>
      _calls.speculativeStatsGetAcceptanceLengthHistogramSize(handle);

  /// Wraps `OgaSpeculativeStatsGetNumber`.
  double getNumber(String name) =>
      _calls.speculativeStatsGetNumber(handle, name);

  /// Wraps `OgaSpeculativeStatsGetBool`.
  bool getBool(String name) => _calls.speculativeStatsGetBool(handle, name);
}
