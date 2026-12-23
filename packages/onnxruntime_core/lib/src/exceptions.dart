/// Errors the package raises.
///
/// Shared code, deliberately: an exception type that only exists on one
/// platform cannot be caught in code meant to run on both.
library;

/// An error reported by ONNX Runtime.
final class OrtException implements Exception {
  OrtException(this.code, this.message);

  /// One of the `OrtErrorCode` values.
  final int code;

  final String message;

  @override
  String toString() => 'OrtException($code): $message';
}

/// Thrown when the loaded runtime does not support the bound API version.
final class OrtAbiMismatch implements Exception {
  OrtAbiMismatch(this.requiredApiVersion, this.runtimeVersion);

  final int requiredApiVersion;
  final String runtimeVersion;

  @override
  String toString() =>
      'ONNX Runtime $runtimeVersion is too old for this onnxruntime_core, '
      'which needs 1.$requiredApiVersion or newer. Update the runtime:\n'
      '\n'
      '  dart pub add onnxruntime_binaries:^1.$requiredApiVersion.0\n';
}
