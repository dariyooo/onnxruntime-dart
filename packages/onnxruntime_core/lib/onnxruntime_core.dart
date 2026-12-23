/// Pure-Dart bindings to ONNX Runtime.
///
/// This library holds the ergonomic API. It is deliberately smaller than the
/// runtime's full surface, and it grows to cover what callers actually reach
/// for.
///
/// It is not the limit of what the package can do. `native.dart` exposes the
/// complete C API, generated from the pinned headers, and this library is built
/// on it. Anything missing here is reachable there.
library;

export 'src/annotations.dart' show NativeOnly, unsupportedOnWeb;
export 'src/api/bootstrap.dart'
    show
        NativeRuntimeOptions,
        WebRuntimeOptions,
        openOnnxRuntime,
        supportsSynchronousCalls;
export 'src/backend/types.dart'
    show
        OrtElementType,
        OrtExecutionMode,
        OrtLogLevel,
        OrtOptimizationLevel,
        OrtTensorMeta,
        OrtTensorView;
export 'src/bindings/config_keys.g.dart';
export 'src/exceptions.dart'
    show OrtAbiMismatch, OrtException, OrtFunctionUnavailable;
export 'src/session.dart'
    show
        OrtTensor,
        Session,
        SessionOptions,
        availableProviders,
        registerProviderLibrary,
        runtimeVersion,
        unregisterProviderLibrary;
