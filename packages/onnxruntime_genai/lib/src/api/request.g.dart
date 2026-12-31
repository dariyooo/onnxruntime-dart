// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// Wraps the `OgaRequest` handle.
///
/// Above the backend boundary, so it names no pointer type and forwards
/// everything to whichever backend was selected for this platform.
final class Request extends GenAiHandle {
  Request._(super.handle);

  @override
  void destroy(GenAiPtr handle) => _calls.destroyRequest(handle);

  /// Wraps `OgaRequestCreateTurnOptions`.
  TurnOptions createTurnOptions() =>
      TurnOptions._(_calls.requestCreateTurnOptions(handle));

  /// Wraps `OgaRequestBeginTurn`.
  int beginTurn(GenAiPtr turnOptions, List<int> inputIds) =>
      _calls.requestBeginTurn(handle, turnOptions, inputIds);

  /// Wraps `OgaRequestBeginTurnWithImages`.
  int beginTurnWithImages(
          GenAiPtr turnOptions, String formattedPrompt, GenAiPtr images) =>
      _calls.requestBeginTurnWithImages(
          handle, turnOptions, formattedPrompt, images);

  /// Wraps `OgaRequestCancelTurn`.
  bool cancelTurn(int turnId) => _calls.requestCancelTurn(handle, turnId);

  /// Wraps `OgaRequestRewindToStartOfTurn`.
  void rewindToStartOfTurn(int turnId) =>
      _calls.requestRewindToStartOfTurn(handle, turnId);

  /// Wraps `OgaRequestClose`.
  void close() => _calls.requestClose(handle);

  /// Wraps `OgaRequestSetDraftTokens`.
  void setDraftTokens(GenAiPtr tokens) =>
      _calls.requestSetDraftTokens(handle, tokens);
}
