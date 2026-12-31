// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// A view of an `OgaEngineEvent`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class EngineEvent extends GenAiView {
  EngineEvent._(super.handle, super.source);

  /// Wraps `OgaEngineEventGetFlags`.
  int getFlags() => _calls.engineEventGetFlags(handle);

  /// Wraps `OgaEngineEventGetRequest`.
  ///
  /// The address only, to compare with the `handle` of the
  /// Request it is. That one still owns it.
  GenAiPtr getRequest() => _calls.engineEventGetRequest(handle);

  /// Wraps `OgaEngineEventGetTurnId`.
  int getTurnId() => _calls.engineEventGetTurnId(handle);

  /// Wraps `OgaEngineEventGetToken`.
  int getToken() => _calls.engineEventGetToken(handle);

  /// Wraps `OgaEngineEventGetTerminalTokenId`.
  int getTerminalTokenId() => _calls.engineEventGetTerminalTokenId(handle);

  /// Wraps `OgaEngineEventGetFinishReason`.
  int getFinishReason() => _calls.engineEventGetFinishReason(handle);

  /// Wraps `OgaEngineEventGetMatchedStopStringIndex`.
  int getMatchedStopStringIndex() =>
      _calls.engineEventGetMatchedStopStringIndex(handle);

  /// Wraps `OgaEngineEventGetErrorCode`.
  int getErrorCode() => _calls.engineEventGetErrorCode(handle);

  /// Wraps `OgaEngineEventGetUsage`.
  TurnUsage? getUsage() {
    final view = _calls.engineEventGetUsage(handle);
    return view.isNull ? null : TurnUsage._(view, this);
  }
}
