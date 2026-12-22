#!/usr/bin/env python3
"""Moves one mirrored library to the newest upstream release.

Covers what versions apart from the runtime: GenAI, extensions, and the CUDA
and QNN providers. The runtime is only looked up, because a new one changes the
C API the core package wraps. WebGPU is built from the runtime's own source and
moves with it.

    update_upstream.py genai

Edits the checkout and prints `version=` for the workflow, or nothing when
there is no newer release this runtime can load. For `runtime` it prints the
version and edits nothing.
"""

from __future__ import annotations

import argparse
import json
import os
import pathlib
import re
import subprocess
import sys
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import ep_matrix  # noqa: E402
import extensions_matrix  # noqa: E402
import genai_matrix  # noqa: E402

REPO_ROOT = pathlib.Path(__file__).resolve().parents[2]
PACKAGES = REPO_ROOT / "packages"

COMPONENTS = {
    "genai": "ONNX Runtime GenAI",
    "extensions": "onnxruntime-extensions",
    "ep-cuda": "The CUDA execution provider",
    "ep-qnn": "The QNN execution provider",
}


def parse(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in version.split("."))


def newest(tags: list[str], prefix: str) -> str:
    """The highest plain X.Y.Z among [tags], ignoring anything else."""
    pattern = re.compile(re.escape(prefix) + r"(\d+\.\d+\.\d+)$")
    versions = [m.group(1) for tag in tags if (m := pattern.match(tag))]
    if not versions:
        raise SystemExit(f"no upstream release is named {prefix}X.Y.Z")
    return max(versions, key=parse)


def _releases(repository: str) -> list[str]:
    return subprocess.run(
        ("gh", "release", "list", "--repo", repository, "--limit", "100",
         "--exclude-pre-releases", "--exclude-drafts",
         "--json", "tagName", "--jq", ".[].tagName"),
        check=True, capture_output=True, text=True,
    ).stdout.split()


def _fetch(url: str) -> str:
    with urllib.request.urlopen(url, timeout=60) as response:
        return response.read().decode("utf-8")


def runtime_version() -> str:
    return (ep_matrix.SUBMODULE / "VERSION_NUMBER").read_text(
        encoding="utf-8"
    ).strip()


def current(component: str) -> str:
    if component == "runtime":
        return runtime_version()
    if component == "genai":
        return genai_matrix.version()
    if component == "extensions":
        return extensions_matrix.version()
    return ep_matrix.by_name(component.removeprefix("ep-")).version


def latest(component: str) -> str:
    if component == "runtime":
        return newest(_releases("microsoft/onnxruntime"), "v")
    if component == "genai":
        return newest(_releases(genai_matrix.UPSTREAM), "v")
    if component == "extensions":
        return newest(_releases("microsoft/onnxruntime-extensions"), "v")
    if component == "ep-cuda":
        return newest(_releases("microsoft/onnxruntime"), "plugin-ep-cuda/v")
    project = ep_matrix.by_name("qnn").pypi_project
    return json.loads(_fetch(f"https://pypi.org/pypi/{project}/json"))["info"][
        "version"
    ]


def minimum_runtime(component: str, version: str) -> str | None:
    """The oldest runtime [version] loads into, where upstream declares one."""
    if component == "ep-cuda":
        return _fetch(
            "https://raw.githubusercontent.com/microsoft/onnxruntime/"
            f"plugin-ep-cuda/v{version}/plugin-ep-cuda/MIN_ONNXRUNTIME_VERSION"
        ).strip()
    if component in ("ep-qnn", "genai"):
        project = (
            "onnxruntime-genai" if component == "genai"
            else ep_matrix.by_name("qnn").pypi_project
        )
        info = json.loads(_fetch(f"https://pypi.org/pypi/{project}/{version}/json"))
        for requirement in info["info"]["requires_dist"] or []:
            if m := re.match(r"onnxruntime\s*>=\s*([\d.]+)", requirement):
                return m.group(1)
        raise SystemExit(f"{project} {version} does not say which runtime it needs")
    return None


def replace(path: pathlib.Path, pattern: str, new: str) -> None:
    """Rewrites the one match of [pattern], and fails if there is not one."""
    text, count = re.subn(
        pattern, lambda _: new, path.read_text(encoding="utf-8"), flags=re.M
    )
    if count != 1:
        raise SystemExit(f"{path}: {pattern!r} matched {count} times, not once")
    path.write_text(text, encoding="utf-8")


def next_api_version(version: str, label: str, upstream: str) -> str:
    """The next patch of an API package, naming the binary it is for."""
    major, minor, patch = parse(version.split("+", 1)[0])
    return f"{major}.{minor}.{patch + 1}+{label}-{upstream}"


def _release(package: str, version: str, note: str) -> None:
    replace(PACKAGES / package / "pubspec.yaml", r"^version: .*$",
            f"version: {version}")
    replace(PACKAGES / package / "CHANGELOG.md", r"\A# Changelog\n",
            f"# Changelog\n\n## {version}\n\n- {note}\n")


def _minimum_runtime(package: str, minimum: str | None) -> None:
    replace(PACKAGES / f"{package}_binaries" / "pubspec.yaml",
            r"^  onnxruntime_binaries: '>=.* <2\.0\.0'$",
            f"  onnxruntime_binaries: '>={minimum} <2.0.0'")


def _checkout(submodule: str, version: str) -> None:
    path = str(REPO_ROOT / "third_party" / submodule)
    tag = f"refs/tags/v{version}"
    subprocess.run(
        ("git", "-C", path, "fetch", "--depth", "1", "origin", f"{tag}:{tag}"),
        check=True,
    )
    subprocess.run(("git", "-C", path, "checkout", "--quiet", tag), check=True)


def apply(component: str, version: str, minimum: str | None) -> None:
    label = component.removeprefix("ep-")
    package = f"onnxruntime_{component.replace('-', '_')}"
    scripts = REPO_ROOT / ".github" / "scripts"

    if component == "genai":
        _checkout("onnxruntime-genai", version)
        ffigen = PACKAGES / package / "ffigen.yaml"
        replace(ffigen, r"^# [\d.]+\)\. The submodule",
                f"# {version}). The submodule")
        replace(ffigen, r"C API bindings \([\d.]+\)", f"C API bindings ({version})")
        _minimum_runtime(package, minimum)
    elif component == "extensions":
        _checkout("onnxruntime-extensions", version)
        replace(scripts / "extensions_matrix.py", r'^PINNED_VERSION = ".*"$',
                f'PINNED_VERSION = "{version}"')
    else:
        constant = label.upper()
        matrix = scripts / "ep_matrix.py"
        replace(matrix, rf'^{constant}_VERSION = ".*"$',
                f'{constant}_VERSION = "{version}"')
        replace(matrix, rf'^{constant}_MINIMUM_RUNTIME = ".*"$',
                f'{constant}_MINIMUM_RUNTIME = "{minimum}"')
        for source in ("identity.dart", "register_ffi.dart"):
            replace(PACKAGES / package / "lib" / "src" / source,
                    r"^const minimumRuntime = '.*';$",
                    f"const minimumRuntime = '{minimum}';")
        _minimum_runtime(package, minimum)

    api = re.search(
        r"^version: (\S+)$",
        (PACKAGES / package / "pubspec.yaml").read_text(encoding="utf-8"), re.M,
    ).group(1)
    note = f"{COMPONENTS[component]} {version}."
    _release(package, next_api_version(api, label, version), note)
    _release(f"{package}_binaries", version, note)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("component", choices=[*COMPONENTS, "runtime"])
    component = parser.parse_args().component

    have, version = current(component), latest(component)
    if parse(version) <= parse(have):
        print(f"{component} {have} is the newest", file=sys.stderr)
        return

    if component == "runtime":
        print(f"current={have}\nversion={version}")
        return

    minimum = minimum_runtime(component, version)
    runtime = runtime_version()
    if minimum and parse(minimum) > parse(runtime):
        print(f"::warning::{component} {version} needs ONNX Runtime {minimum}, "
              f"and this repository is on {runtime}", file=sys.stderr)
        return

    apply(component, version, minimum)
    print(f"{component} {have} -> {version}", file=sys.stderr)
    print(f"version={version}")


if __name__ == "__main__":
    main()
