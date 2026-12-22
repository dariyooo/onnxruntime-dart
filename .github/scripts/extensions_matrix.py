#!/usr/bin/env python3
"""The onnxruntime-extensions builds, and how each is configured.

Extensions is its own CMake project, not a flag on an ONNX Runtime build, so it
does not go through ort_matrix. What it shares is the target names: an operator
library is only useful beside a runtime for the same target, so the two lists
are checked against each other by test_matrix.py.

Not the web. Under Emscripten the upstream CMake refuses a shared library
(`_ORTX_SHARED_BUILD_SUPPORTED`), because there the operators have to be
compiled into the runtime rather than loaded beside it.
"""

from __future__ import annotations

import dataclasses
import os
import pathlib
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import ort_matrix  # noqa: E402

REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
SUBMODULE = REPO_ROOT / "third_party" / "onnxruntime-extensions"

COMPONENT = "extensions"

# Every operator set the upstream defaults enable, which is what makes the
# library worth shipping: tokenizers, text, math, vision and audio. The only
# thing turned off is the test suite.
COMMON = (
    "-DCMAKE_BUILD_TYPE=Release",
    "-DOCOS_BUILD_SHARED_LIB=ON",
    "-DOCOS_ENABLE_CTEST=OFF",
    # Upstream and its dependencies declare cmake_minimum_required values that
    # CMake 4 rejects outright. Same flag the runtime build passes.
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
)


# Visual Studio 2026's STL turns using <experimental/coroutine> into a hard
# error, STL1011, rather than the deprecation warning 2022 emitted. The pinned
# extensions tree still includes it in ocos_operators, so every arm64 build
# stopped there when GitHub moved windows-11-arm to VS 2026.
#
# This is the escape hatch the error message itself names. Passed on both
# Windows targets, not just arm64: it is a no-op under 2022, and x64 only
# escapes today because it is pinned to a windows-2022 runner that will not
# exist forever.
#
# Remove when the submodule moves to <coroutine>.
_MSVC = (
    "-DCMAKE_CXX_FLAGS=/D_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS",
)


@dataclasses.dataclass(frozen=True)
class Build:
    """One extensions library."""

    id: str
    platform: str
    arch: str
    runner: str
    args: tuple[str, ...] = ()

    def cmake_args(self) -> tuple[str, ...]:
        """Configuration for this target, with environment references resolved.

        These reach CMake through subprocess rather than a shell, so anything
        of the form $NAME has to be expanded here or it arrives verbatim.
        """
        return COMMON + tuple(os.path.expandvars(a) for a in self.args)


# The upstream release the submodule is pinned to, written down rather than
# read from the tree. The commit upstream tagged v0.14.0 carries a version.txt
# that already reads 0.15.0, the next development version, so the file names a
# release that does not exist and would send anyone looking for the source to a
# tag they cannot find. Reading the tag instead is not an option either: the
# submodule is cloned shallow (`shallow = true` in .gitmodules), so CI has no
# tags to describe against. Same pattern as `pinned_version` in ep_matrix.py.
#
# Bump this together with the submodule pointer.
PINNED_VERSION = "0.14.0"


def version() -> str:
    """The upstream release this is built from.

    Not version.txt, which names the next development version rather than this
    release. The built library still reports that in its soname, which is
    upstream's business: this version says which release the binaries came from.
    """
    return PINNED_VERSION


def release_tag() -> str:
    return f"{COMPONENT}-v{version()}"


def _android(abi: str) -> Build:
    return Build(
        id=f"android-{abi}",
        platform="android",
        arch=abi,
        runner="ubuntu-24.04",
        args=(
            "-DCMAKE_TOOLCHAIN_FILE="
            "$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake",
            f"-DANDROID_ABI={abi}",
            "-DANDROID_PLATFORM=android-24",
            # The same file upstream takes from repo1.maven.org, which answers
            # hosted runners with 429 for minutes at a time.
            "-DOCOS_ONNXRUNTIME_VERSION=1.19.2",
            "-DOCOS_ONNXRUNTIME_PKG_URI=https://"
            "maven-central.storage-download.googleapis.com/maven2/com/"
            "microsoft/onnxruntime/onnxruntime-android/1.19.2/"
            "onnxruntime-android-1.19.2.aar",
        ),
    )


def _ios(name: str, sysroot: str, arch: str) -> Build:
    return Build(
        id=f"ios-{name}",
        platform="ios",
        arch=arch,
        runner="macos-15",
        args=(
            "-DCMAKE_TOOLCHAIN_FILE=cmake/ortext_ios.toolchain.cmake",
            f"-DCMAKE_OSX_SYSROOT={sysroot}",
            f"-DCMAKE_OSX_ARCHITECTURES={arch}",
            "-DCMAKE_OSX_DEPLOYMENT_TARGET=15.1",
            "-GXcode",
            # Only the headers are used. Upstream takes them from an iOS pod
            # archive that Microsoft no longer hosts, so take the same version
            # from its macOS release.
            "-DOCOS_ONNXRUNTIME_VERSION=1.19.2",
            "-DOCOS_ONNXRUNTIME_PKG_URI=https://github.com/microsoft/"
            "onnxruntime/releases/download/v1.19.2/"
            "onnxruntime-osx-universal2-1.19.2.tgz",
        ),
    )


BUILDS: tuple[Build, ...] = (
    _android("arm64-v8a"),
    _android("armeabi-v7a"),
    _android("x86_64"),
    _android("x86"),
    _ios("device-arm64", "iphoneos", "arm64"),
    _ios("sim-arm64", "iphonesimulator", "arm64"),
    _ios("sim-x86_64", "iphonesimulator", "x86_64"),
    Build(
        id="macos-arm64",
        platform="macos",
        arch="arm64",
        runner="macos-15",
        args=("-DCMAKE_OSX_ARCHITECTURES=arm64",),
    ),
    Build(
        id="macos-x86_64",
        platform="macos",
        arch="x86_64",
        runner="macos-15-intel",
        args=("-DCMAKE_OSX_ARCHITECTURES=x86_64",),
    ),
    # 22.04 for its glibc, the same as the runtime in ort_matrix.py.
    Build(id="linux-x64", platform="linux", arch="x86_64", runner="ubuntu-22.04"),
    Build(
        id="linux-arm64", platform="linux", arch="arm64", runner="ubuntu-22.04-arm"
    ),
    Build(
        id="windows-x64",
        platform="windows",
        arch="x86_64",
        runner="windows-2022",
        args=_MSVC,
    ),
    Build(
        id="windows-arm64",
        platform="windows",
        arch="arm64",
        # The only arm64 Windows label GitHub offers. It carried Visual Studio
        # 2022 until October 2026 and carries 2026 now, which is what _MSVC is
        # for.
        runner="windows-11-arm",
        args=_MSVC,
    ),
)


def by_id(build_id: str) -> Build:
    for build in BUILDS:
        if build.id == build_id:
            return build
    raise SystemExit(f"unknown extensions build {build_id!r}")


def targets() -> list[str]:
    return [b.id for b in BUILDS]


def runtime_targets() -> list[str]:
    """The native targets the runtime is built for, which this must match."""
    return [
        c.id
        for c in ort_matrix.all_configurations()
        if c.component == ort_matrix.RUNTIME
        and c.variant == ort_matrix.BASE
        and c.platform != "web"
    ]
