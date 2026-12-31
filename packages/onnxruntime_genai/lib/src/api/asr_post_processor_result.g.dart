// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// A view of an `OgaASRPostProcessorResult`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class ASRPostProcessorResult extends GenAiView {
  ASRPostProcessorResult._(super.handle, super.source);

  /// Wraps `OgaASRPostProcessorResultGetText`.
  String? getText() => _calls.aSRPostProcessorResultGetText(handle);

  /// Wraps `OgaASRPostProcessorResultGetTimestampResult`.
  ASRPostProcessorTimestampResult? getTimestampResult() {
    final view = _calls.aSRPostProcessorResultGetTimestampResult(handle);
    return view.isNull ? null : ASRPostProcessorTimestampResult._(view, this);
  }
}
