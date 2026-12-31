// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// A view of an `OgaASRPostProcessorTimestampResult`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class ASRPostProcessorTimestampResult extends GenAiView {
  ASRPostProcessorTimestampResult._(super.handle, super.source);

  /// Wraps `OgaASRPostProcessorTimestampResultGetWordCount`.
  int getWordCount() =>
      _calls.aSRPostProcessorTimestampResultGetWordCount(handle);

  /// Wraps `OgaASRPostProcessorTimestampResultGetSegmentCount`.
  int getSegmentCount() =>
      _calls.aSRPostProcessorTimestampResultGetSegmentCount(handle);

  /// Wraps `OgaASRPostProcessorTimestampResultGetTimestampRecord`.
  ASRPostProcessorTimestampRecord? getTimestampRecord(int kind, int index) {
    final view = _calls.aSRPostProcessorTimestampResultGetTimestampRecord(
        handle, kind, index);
    return view.isNull ? null : ASRPostProcessorTimestampRecord._(view, this);
  }
}
