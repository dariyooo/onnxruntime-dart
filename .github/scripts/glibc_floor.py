#!/usr/bin/env python3
"""Refuses a Linux library that needs a newer glibc than Ubuntu 22.04 has.

A library built on a newer image links cleanly, passes every test on that image
and then fails to load on an older distribution. Runs on the finished archives,
so what is checked is what ships.
"""

from __future__ import annotations

import pathlib
import re
import subprocess
import sys
import tarfile
import tempfile

# What Ubuntu 22.04 provides. Debian 12 and snap core22 have at least this.
CEILING = {"GLIBC": (2, 35), "GLIBCXX": (3, 4, 30), "CXXABI": (1, 3, 13)}

VERSION = re.compile(r"\b(GLIBC|GLIBCXX|CXXABI)_(\d+(?:\.\d+)*)\b")


def _parse(name: str) -> tuple[str, tuple[int, ...]]:
    family, number = name.split("_", 1)
    return family, tuple(int(part) for part in number.split("."))


def needed(library: pathlib.Path) -> set[str]:
    """Every glibc and libstdc++ version [library] requires."""
    out = subprocess.run(
        ("objdump", "-p", str(library)), capture_output=True, text=True
    ).stdout
    # Only the references. A library also lists versions it defines itself.
    references = out.partition("Version References:")[2]
    return {match.group(0) for match in VERSION.finditer(references)}


def too_new(versions: set[str]) -> list[str]:
    return sorted(
        name for name in versions if _parse(name)[1] > CEILING[_parse(name)[0]]
    )


def check(root: pathlib.Path) -> None:
    checked, failed = 0, False
    for archive in sorted(root.rglob("*.tar.gz")):
        with tempfile.TemporaryDirectory() as tmp:
            with tarfile.open(archive) as tar:
                tar.extractall(tmp)
            for library in sorted(pathlib.Path(tmp).rglob("*.so*")):
                versions = needed(library)
                # Every library here links libc, so none means objdump failed.
                if not any(v.startswith("GLIBC_") for v in versions):
                    raise SystemExit(f"{library.name}: no glibc versions found")
                checked += 1
                highest = {
                    family: max(
                        (v for v in versions if _parse(v)[0] == family),
                        key=_parse,
                        default="none",
                    )
                    for family in CEILING
                }
                print(f"{archive.name}: {library.name} needs "
                      f"{', '.join(highest.values())}")
                if above := too_new(versions):
                    failed = True
                    print(f"::error::{library.name} needs {', '.join(above)}, "
                          f"which Ubuntu 22.04 does not have")
    if not checked:
        raise SystemExit(f"no Linux library under {root}")
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    check(pathlib.Path(sys.argv[1]))
