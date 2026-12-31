// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// A view of an `OgaASRPostProcessorTimestampRecord`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class ASRPostProcessorTimestampRecord extends GenAiView {
  ASRPostProcessorTimestampRecord._(super.handle, super.source);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetText`.
  String? getText() => _calls.aSRPostProcessorTimestampRecordGetText(handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStartFrame`.
  int getStartFrame() =>
      _calls.aSRPostProcessorTimestampRecordGetStartFrame(handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStopFrame`.
  int getStopFrame() =>
      _calls.aSRPostProcessorTimestampRecordGetStopFrame(handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStartTime`.
  int getStartTime() =>
      _calls.aSRPostProcessorTimestampRecordGetStartTime(handle);

  /// Wraps `OgaASRPostProcessorTimestampRecordGetStopTime`.
  int getStopTime() =>
      _calls.aSRPostProcessorTimestampRecordGetStopTime(handle);
}
