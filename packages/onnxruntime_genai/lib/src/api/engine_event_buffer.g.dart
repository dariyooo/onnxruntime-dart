// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaEngineEventBuffer` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class EngineEventBuffer extends GenAiHandle {
  EngineEventBuffer._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyEngineEventBuffer(handle);

  /// Wraps `OgaEngineEventBufferGetCount`.
  int getCount() => _calls.engineEventBufferGetCount(handle);

  /// Wraps `OgaEngineEventBufferGet`.
  EngineEvent? get(int index) {
    final view = _calls.engineEventBufferGet(handle, index);
    return view.isNull ? null : EngineEvent._(view, this);
  }
}
