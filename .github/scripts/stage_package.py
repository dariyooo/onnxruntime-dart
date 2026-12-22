#!/usr/bin/env python3
"""Copies a binary package out of the repository at another upstream version.

The checkout holds one version of each package, and publishing another should
not mean editing it. The copy is what `dart pub publish` runs in:

    stage_package.py onnxruntime_binaries 1.30.1 /tmp/out
    stage_package.py onnxruntime_genai_binaries 0.17.1 /tmp/out --runtime 1.30.0
    stage_package.py onnxruntime_web 1.30.1 /tmp/out --archive base-web-wasm.tar.gz

Publishes nothing.
"""

from __future__ import annotations

import argparse
import pathlib
import re
import shutil
import tarfile

REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]

NAMES = {
    "onnxruntime_binaries": "ONNX Runtime",
    "onnxruntime_web": "ONNX Runtime",
    "onnxruntime_web_webgpu": "ONNX Runtime",
    "onnxruntime_web_webgpu_webnn": "ONNX Runtime",
    "onnxruntime_ep_webgpu_binaries": "The WebGPU execution provider",
    "onnxruntime_ep_cuda_binaries": "The CUDA execution provider",
    "onnxruntime_ep_qnn_binaries": "The QNN execution provider",
    "onnxruntime_genai_binaries": "ONNX Runtime GenAI",
}


def edit(text: str, pattern: str, new: str) -> str:
    text, count = re.subn(pattern, lambda _: new, text, flags=re.M)
    if count != 1:
        raise SystemExit(f"{pattern!r} matched {count} times, not once")
    return text


def stage(
    package: str,
    version: str,
    into: pathlib.Path,
    runtime: str | None = None,
    archive: pathlib.Path | None = None,
) -> pathlib.Path:
    source = REPO_ROOT / "packages" / package
    target = into / f"{package}-{version}"
    if target.exists():
        raise SystemExit(f"{target} is already there")
    shutil.copytree(
        source, target,
        ignore=shutil.ignore_patterns(
            ".dart_tool", "pubspec.lock", "build", "assets"
        ),
    )

    pubspec = target / "pubspec.yaml"
    text = edit(pubspec.read_text(encoding="utf-8"), r"^version: .*$",
                f"version: {version}")
    # The copy is not in the workspace any more.
    text = re.sub(r"^resolution: workspace\n", "", text, flags=re.M)
    # A version nobody has downloaded cannot be shadowed by an older download,
    # which is all 0.1.1 fixes, so these work with any published hook.
    text = re.sub(r"^  onnxruntime_hook: .*$", "  onnxruntime_hook: ^0.1.0",
                  text, flags=re.M)
    if runtime:
        text = edit(text, r"^  onnxruntime_binaries: '>=.* <2\.0\.0'$",
                    f"  onnxruntime_binaries: '>={runtime} <2.0.0'")
    pubspec.write_text(text, encoding="utf-8")

    # Only this version's entry. The checkout's are about other versions.
    (target / "CHANGELOG.md").write_text(
        f"# Changelog\n\n## {version}\n\n- {NAMES[package]} {version}.\n",
        encoding="utf-8",
    )

    if (source / "assets").is_dir():
        if archive is None:
            raise SystemExit(f"{package} ships files, so it needs --archive")
        assets = target / "assets"
        assets.mkdir()
        with tarfile.open(archive) as tar:
            for member in tar.getmembers():
                name = pathlib.PurePath(member.name).name
                if name.endswith((".wasm", ".mjs")):
                    (assets / name).write_bytes(tar.extractfile(member).read())
        dart = "".join(
            p.read_text(encoding="utf-8") for p in (target / "lib").rglob("*.dart")
        )
        # The package names both files in constants an application compiles in.
        for suffix in ("mjs", "wasm"):
            for name in set(re.findall(rf"[\w.-]+\.{suffix}\b", dart)):
                if name.startswith("ort-") and not (assets / name).is_file():
                    raise SystemExit(f"{package} serves {name}, not in {archive}")
    return target


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", choices=sorted(NAMES))
    parser.add_argument("version")
    parser.add_argument("into", type=pathlib.Path)
    parser.add_argument("--runtime", help="oldest ONNX Runtime it works with")
    parser.add_argument("--archive", type=pathlib.Path)
    args = parser.parse_args()
    print(stage(args.package, args.version, args.into, args.runtime, args.archive))


if __name__ == "__main__":
    main()
