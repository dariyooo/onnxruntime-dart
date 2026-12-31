# Changelog

## 0.2.0+genai-0.20.0

- ONNX Runtime GenAI 0.20.0. Needs `onnxruntime_genai_binaries` 0.16.0 or newer.
  Stay on 0.1.0 for GenAI 0.15.2.
- **Breaking:** GenAI 0.16 replaced its engine API, so `Engine.step`,
  `Engine.addRequest`, `Engine.removeRequest`, the `Request` constructor and the
  token and opaque data functions of `Request` are gone. Use
  `Engine.createRequest`, `Request.beginTurn` and `Engine.run`.
- New: turns with their own options, engine events, speculative decoding,
  sessions that do not generate, and speech recognition with timestamps.
- A function the installed GenAI does not have throws
  `GenAiFunctionUnavailable`, which says what to update.

## 0.1.0+genai-0.15.2

- Unreleased. Bindings for the ONNX Runtime GenAI C API, generated from the
  pinned 0.15.2 submodule.
