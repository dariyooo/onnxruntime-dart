# Changelog

## 0.1.1+onnxruntime-1.29.0

- Works with ONNX Runtime 1.29 to 1.32. The readme says which versions go
  together.
- Thirty more functions of the C API have a wrapper, among them the names of
  devices and execution providers, symbolic dimensions and releasing unused
  memory. A test now fails if a function has neither a wrapper nor a reason.
- Calls wrapped by hand can be used from code that also builds for the web.
- `runtimeVersion` reports the version that was loaded on the web. It used to
  report the one this package was generated from.
- A runtime that is too old says which version to install.

## 0.1.0+onnxruntime-1.29.0

- Unreleased. The first version.
- Generated bindings for the whole ONNX Runtime C API.
- The runtime arrives as a code asset from `hook/build.dart`, so you do not
  have to place any file by hand.
- Execution provider plugins load through `RegisterExecutionProviderLibrary`.
