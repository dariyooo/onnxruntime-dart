// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// A view of an `OgaTurnUsage`, which belongs to what returned it.
///
/// Read it before that runs again, changes or is released.
final class TurnUsage extends GenAiView {
  TurnUsage._(super.handle, super.source);

  /// Wraps `OgaTurnUsageGetPromptTokens`.
  int getPromptTokens() => _calls.turnUsageGetPromptTokens(handle);

  /// Wraps `OgaTurnUsageGetGeneratedTokens`.
  int getGeneratedTokens() => _calls.turnUsageGetGeneratedTokens(handle);

  /// Wraps `OgaTurnUsageGetCachedPromptTokens`.
  int getCachedPromptTokens() => _calls.turnUsageGetCachedPromptTokens(handle);
}
