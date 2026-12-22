#!/usr/bin/env python3
"""Which upstream version of each component a run uses.

Usually none is named and everything is what the checkout pins. A release tag
names its own, so `runtime-v1.30.1` builds 1.30.1 whatever the submodule is on,
and a dispatch can name several to test them together:

    versions.py "runtime=1.30.1 webgpu=0.4.0 genai=0.17.1"
    versions.py --tag ep-cuda-v0.2.0

Prints `<component>=<version>` for the workflow, plus the upstream tag to build
from for the two components that are compiled here.
"""

from __future__ import annotations

import argparse
import re

COMPONENTS = ("runtime", "webgpu", "cuda", "qnn", "genai")

# What our release tags call each component.
TAGS = {
    "runtime": "runtime",
    "ep-webgpu": "webgpu",
    "ep-cuda": "cuda",
    "ep-qnn": "qnn",
    "genai": "genai",
}

VERSION = re.compile(r"\d+\.\d+\.\d+")


def parse(text: str) -> dict[str, str]:
    chosen: dict[str, str] = {}
    for item in text.split():
        name, _, version = item.partition("=")
        if name not in COMPONENTS or not VERSION.fullmatch(version):
            raise SystemExit(
                f"{item!r} is not <component>=X.Y.Z, with the component one of "
                f"{', '.join(COMPONENTS)}"
            )
        chosen[name] = version
    return chosen


def from_tag(tag: str) -> dict[str, str]:
    """The version a release tag names. Empty for a tag this does not cover."""
    prefix, _, version = tag.rpartition("-v")
    if prefix in TAGS and VERSION.fullmatch(version):
        return {TAGS[prefix]: version}
    return {}


def source_refs(chosen: dict[str, str]) -> dict[str, str]:
    """The upstream tag each compiled component is built from.

    WebGPU has tags of its own. Named without one it comes from the runtime's,
    which holds the plugin that was current then.
    """
    refs = {}
    if version := chosen.get("runtime"):
        refs["runtime_ref"] = refs["webgpu_ref"] = f"v{version}"
    if version := chosen.get("webgpu"):
        refs["webgpu_ref"] = f"plugin-ep-webgpu/v{version}"
    return refs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("versions", nargs="?", default="")
    parser.add_argument("--tag", default="")
    args = parser.parse_args()

    chosen = {**from_tag(args.tag), **parse(args.versions)}
    for key, value in {**chosen, **source_refs(chosen)}.items():
        print(f"{key}={value}")


if __name__ == "__main__":
    main()
