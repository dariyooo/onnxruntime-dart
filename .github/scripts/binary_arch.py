#!/usr/bin/env python3
"""What architecture a binary is actually built for, read from its header.

Written because a file's path is not evidence of its contents. The DirectX
Shader Compiler ships ARM64EC binaries under `bin/arm64`, which a native ARM64
process cannot load, and the only symptom is `LoadLibrary` failing with error
87 deep inside a graphics driver. A cross-compiled artifact that came out for
the wrong target would fail the same way, in a user's application rather than
in CI, for the targets we publish but have no hardware to load-test on.

So each archive is checked against the target it claims before it is published.
"""

from __future__ import annotations

import pathlib
import struct

# Canonical token -> what each object format calls it.
ELF = {0x03: "x86", 0x28: "arm", 0x3E: "x64", 0xB7: "arm64"}
MACHO = {7: "x86", 0x01000007: "x64", 12: "arm", 0x0100000C: "arm64"}
PE = {0x14C: "x86", 0x1C4: "arm", 0x8664: "x64", 0xAA64: "arm64"}

# What the build matrix calls it -> the canonical token.
TARGETS = {
    "x86_64": "x64",
    "x64": "x64",
    "x86": "x86",
    "x86_64-v8a": "x64",
    "arm64": "arm64",
    "aarch64": "arm64",
    "arm64-v8a": "arm64",
    "armeabi-v7a": "arm",
}


def architectures(path: pathlib.Path) -> set[str]:
    """Every architecture this binary carries, empty if it is not one we read.

    A set rather than one value because Mach-O files can be universal, and
    reporting only the first slice would call a binary wrong for a target it
    actually contains.
    """
    with path.open("rb") as handle:
        head = handle.read(4096)
    if len(head) < 64:
        return set()

    def one(value: str | None) -> set[str]:
        return {value} if value else set()

    if head[:4] == b"\x7fELF":
        return one(ELF.get(struct.unpack_from("<H", head, 0x12)[0]))

    # Little-endian only: nothing we build targets a big-endian Apple platform.
    magic = struct.unpack_from("<I", head, 0)[0]
    if magic in (0xFEEDFACE, 0xFEEDFACF):
        return one(MACHO.get(struct.unpack_from("<I", head, 4)[0]))
    if magic in (0xBEBAFECA, 0xCAFEBABE):  # universal, either byte order
        count = struct.unpack_from(">I", head, 4)[0]
        found = set()
        for i in range(min(count, 32)):
            entry = 8 + i * 20
            if entry + 4 > len(head):
                break
            found |= one(MACHO.get(struct.unpack_from(">I", head, entry)[0]))
        return found

    if head[:2] == b"MZ":
        offset = struct.unpack_from("<I", head, 0x3C)[0]
        if offset + 6 > len(head) or head[offset : offset + 4] != b"PE\0\0":
            return set()
        # ARM64EC and ARM64X both claim AMD64 here and are told apart by the
        # load config, which is past what was read. Neither is something we
        # build, so a Windows ARM64 artifact reporting x64 is wrong however it
        # came to be, and the caller reports it as such.
        return one(PE.get(struct.unpack_from("<H", head, offset + 4)[0]))

    return set()  # wasm, or a static library, or something else entirely


def thin(path: pathlib.Path, arch: str) -> None:
    """Keeps only the [arch] slice of a universal Mach-O, in place.

    Flutter refuses a code asset holding more than one architecture. Each slice
    is a complete file with its own signature, so copying it out is enough.
    """
    blob = path.read_bytes()
    if blob[:4] != b"\xca\xfe\xba\xbe":
        return
    for i in range(struct.unpack_from(">I", blob, 4)[0]):
        cpu, _, offset, size, _ = struct.unpack_from(">5I", blob, 8 + i * 20)
        if MACHO.get(cpu) == TARGETS[arch]:
            path.write_bytes(blob[offset : offset + size])
            return
    raise SystemExit(f"{path.name} has no {arch} slice")


def verify(path: pathlib.Path, arch: str) -> None:
    """Raises if [path] is a binary built for something other than [arch]."""
    # The file first, because most targets have an architecture and wasm does
    # not. Asking the table first would refuse to package a web build for
    # having an architecture no machine code in it claims.
    found = architectures(path)
    if not found:
        return  # Not an object file we read, so nothing to contradict.

    want = TARGETS.get(arch)
    if want is None:
        raise SystemExit(
            f"{path.name} is machine code for {', '.join(sorted(found))}, but "
            f"nothing here knows what architecture the target {arch!r} means. "
            f"Add it to TARGETS."
        )
    if want not in found:
        raise SystemExit(
            f"{path.name} is built for {', '.join(sorted(found))}, but this "
            f"artifact is for {arch}. Publishing it would fail to load on the "
            f"target it names, which is a build configuration problem, not a "
            f"packaging one."
        )


# What Android's linker will find on a device without the app shipping it.
# Deliberately short: anything else has to travel in the archive, and the
# NDK's libc++ is the one people reach for by accident, because it links
# cleanly on the build machine and is absent on the phone.
ANDROID_PROVIDED = {
    "libc.so",
    "libdl.so",
    "libm.so",
    "liblog.so",
    "libz.so",
    "libandroid.so",
    "libEGL.so",
    "libGLESv2.so",
    "libGLESv3.so",
    "libvulkan.so",
    "libnativewindow.so",
    "libneuralnetworks.so",
    "ld-android.so",
}


def dependencies(path: pathlib.Path) -> list[str]:
    """The DT_NEEDED names of a 64-bit little-endian ELF, or an empty list.

    Returns nothing rather than raising for anything it cannot read. A file
    this cannot parse is not evidence of a bad dependency, and a packaging
    step that dies on a struct error reports the wrong problem.
    """
    try:
        return _dependencies(path)
    except (struct.error, ValueError, IndexError):
        return []


def _dependencies(path: pathlib.Path) -> list[str]:
    blob = path.read_bytes()
    if blob[:6] != b"\x7fELF\x02\x01":
        return []

    phoff = struct.unpack_from("<Q", blob, 0x20)[0]
    phentsize, phnum = struct.unpack_from("<HH", blob, 0x36)
    loads: list[tuple[int, int, int]] = []
    dynamic = None
    for i in range(phnum):
        at = phoff + i * phentsize
        kind = struct.unpack_from("<I", blob, at)[0]
        offset, vaddr = struct.unpack_from("<QQ", blob, at + 8)
        filesz = struct.unpack_from("<Q", blob, at + 32)[0]
        if kind == 1:  # PT_LOAD
            loads.append((vaddr, filesz, offset))
        elif kind == 2:  # PT_DYNAMIC
            dynamic = offset
    if dynamic is None:
        return []

    def to_file(vaddr: int) -> int | None:
        for start, size, offset in loads:
            if start <= vaddr < start + size:
                return offset + (vaddr - start)
        return None

    at, strtab, wanted = dynamic, None, []
    while True:
        tag, value = struct.unpack_from("<qQ", blob, at)
        if tag == 0:  # DT_NULL
            break
        if tag == 5:  # DT_STRTAB
            strtab = value
        elif tag == 1:  # DT_NEEDED, an offset into it
            wanted.append(value)
        at += 16

    base = to_file(strtab) if strtab is not None else None
    if base is None:
        return []
    return [
        blob[base + o : blob.index(b"\0", base + o)].decode() for o in wanted
    ]


def verify_android_dependencies(
    path: pathlib.Path,
    alongside: tuple[str, ...] = (),
) -> None:
    """Raises if [path] needs a library Android will not have.

    Checked because the Android targets are the ones we cannot run. An arm64
    emulator needs an arm64 host, the only arm64 host with an emulator is
    macOS, and the hosted ones are virtual machines without a hypervisor. So
    a dependency that resolves on the build machine and not on a phone would
    otherwise reach a user before it reached us.
    """
    # What ships in the same archive counts as present. GenAI links libmat.so,
    # which Android does not have and upstream puts in the same .aar, so the
    # question is not whether the device provides it but whether we carry it.
    missing = sorted(set(dependencies(path)) - ANDROID_PROVIDED - set(alongside))
    if missing:
        raise SystemExit(
            f"{path.name} needs {', '.join(missing)}, which Android does not "
            f"provide and this archive does not carry. Ship it alongside, or "
            f"link it statically, or this fails at load time on a device."
        )
