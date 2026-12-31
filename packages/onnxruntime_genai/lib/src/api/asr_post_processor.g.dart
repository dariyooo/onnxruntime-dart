// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaASRPostProcessor` handle.
///
/// A [PostProcessor], so it is released like one.
final class ASRPostProcessor extends PostProcessor {
  ASRPostProcessor._(this._own)
      : super._(_calls.aSRPostProcessorAsPostProcessor(_own));

  final GenAiPtr _own;

  /// This handle under its own type, which [handle] is not.
  GenAiPtr get _self {
    handle; // Refuses a released one.
    return _own;
  }

  /// Wraps `OgaASRPostProcessorGetResultCount`.
  int getResultCount() => _calls.aSRPostProcessorGetResultCount(_self);

  /// Wraps `OgaASRPostProcessorGetResult`.
  ASRPostProcessorResult? getResult(int index) {
    final view = _calls.aSRPostProcessorGetResult(_self, index);
    return view.isNull ? null : ASRPostProcessorResult._(view, this);
  }
}
