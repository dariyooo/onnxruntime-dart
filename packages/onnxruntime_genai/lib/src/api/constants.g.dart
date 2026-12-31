// AUTO GENERATED FILE, DO NOT EDIT.
//
// Generated from third_party/onnxruntime-genai/src/ort_genai_c.h.
// Regenerate with `dart run tool/generate_bindings.dart` from this package.

part of 'api.dart';

/// The values of `OgaFinishReason`.
abstract final class FinishReason {
  static const int none = 0;
  static const int eos = 1;
  static const int stopString = 2;
  static const int maxGeneratedTokens = 3;
  static const int maxSessionTokens = 4;
  static const int cancelled = 5;
  static const int failed = 6;
}

/// The values of `OgaEngineEventFlags`.
abstract final class EngineEventFlags {
  static const int none = 0;
  static const int token = 1 << 0;
  static const int turnFinished = 1 << 1;
  static const int capacityBlocked = 1 << 2;
  static const int failed = 1 << 3;
  static const int retryable = 1 << 4;
}

/// The values of `OgaErrorCode`.
abstract final class ErrorCode {
  static const int none = 0;
  static const int capacityDeferred = 1;
  static const int executionCapacityExceeded = 2;
  static const int retryableExecution = 3;
  static const int requestUnserviceable = 4;
  static const int engineContractFailure = 5;
  static const int engineExecutionFailure = 6;
}
