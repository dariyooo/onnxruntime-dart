# Changelog

## 0.1.2

- A provider package no longer fails the build on a platform its provider does
  not exist for, such as WebGPU on 32-bit Android. It installs nothing there, and
  registering the provider returns false.

## 0.1.1

- A repackaged version downloads its own binaries. It used to reuse the ones an
  earlier version had already downloaded.

## 0.1.0+1

- Repackaged. The Dart API package was renamed from
  `onnxruntime_dart` to `onnxruntime_core`, so the description and
  readme here point at a package that exists.

## 0.1.0

- Unreleased. Split out of `onnxruntime_core` so that the packages installing
  binaries do not depend on the package that binds them. The build hook runner
  sees that as a cycle.
