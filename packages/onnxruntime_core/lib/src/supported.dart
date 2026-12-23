/// Which ONNX Runtime versions this package runs on.
library;

/// The minor version of the oldest ONNX Runtime this package runs on.
///
/// ONNX Runtime only adds functions to the end of its tables, so bindings
/// generated from a newer version work on an older runtime as long as nothing
/// calls what it does not have. The generated wrappers check that for every
/// function added after this version.
const minimumApiVersion = 29;
