#!/usr/bin/env python3
"""P23 Mach-O fixups fuzz corpus.

Mutates a valid x86_64 Mach-O in deterministic ways (truncation, bad magic,
bad CPU type, oversized segments, unaligned segments, random byte flips,
random header fields) and asserts that darwulator-rt rejects or runs each
sample cleanly: no signal crash, no Rust panic, no hang.  A valid image must
still run correctly after the corpus.
"""
import os, random, struct, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
os.chdir(ROOT)
RT = "./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt"
BASE = open("tests/hello/hello.swift.macho", "rb").read()
OUT = os.environ.get("CUBE_OUT", os.path.join(os.environ.get("TMPDIR", "/tmp"), "dw_oracle_fuzz"))
os.makedirs(OUT, exist_ok=True)


def patch_seg(data, name, field, value):
    """Patch a field in the first LC_SEGMENT_64 whose name matches."""
    ncmds = struct.unpack_from("<I", data, 16)[0]
    off = 32
    for _ in range(ncmds):
        cmd, sz = struct.unpack_from("<II", data, off)
        if cmd == 0x19 and data[off + 8:off + 24].split(b"\0")[0].decode() == name:
            struct.pack_into("<Q", data, off + field, value)
            return True
        off += sz
    return False


def cases():
    yield "empty", b""
    yield "short", b"\xcf\xfa\xed\xfe"
    yield "badmagic", b"XXXX" + BASE[4:]
    yield "truncated", BASE[: len(BASE) // 2]
    yield "truncated_end", BASE[:-16]
    yield "zeroed", b"\xcf\xfa\xed\xfe" + b"\x00" * 200
    yield "fatbad", b"\xca\xfe\xba\xbe" + b"\x00" * 100
    # header mutations
    for name, off, val in [
        ("bad_cputype", 4, 0x01000012),
        ("bad_filetype", 12, 0x99),
        ("huge_ncmds", 16, 0xffffffff),
        ("huge_cmdsize", 20, 0x7fffffff),
    ]:
        b = bytearray(BASE)
        struct.pack_into("<I", b, off, val)
        yield name, bytes(b)
    # segment mutations
    for name, field, val in [
        ("huge_vmsize", 32, 0x7fff_ffff_0000),
        ("unaligned_vmaddr", 24, 0x100000001),
        ("huge_fileoff", 40, 0xffff_ffff),
        ("huge_filesize", 48, 0xffff_ffff),
    ]:
        b = bytearray(BASE)
        if patch_seg(b, "__TEXT", field, val):
            yield name, bytes(b)
    # chained fixups header mutations (LC_DYLD_CHAINED_FIXUPS dataoff/datasize)
    ncmds = struct.unpack_from("<I", BASE, 16)[0]
    off = 32
    for _ in range(ncmds):
        cmd, sz = struct.unpack_from("<II", BASE, off)
        if cmd == 0x8000_0034:
            for tag, field, val in [("fixups_bad_off", 8, 0x7fff_fff0), ("fixups_bad_size", 12, 0x7fff_fff0)]:
                b = bytearray(BASE)
                struct.pack_into("<I", b, off + field, val)
                yield tag, bytes(b)
            break
        off += sz
    # deterministic random flips
    rnd = random.Random(7)
    for i in range(16):
        b = bytearray(BASE)
        for _ in range(8):
            p = rnd.randrange(0, len(b))
            b[p] = rnd.randrange(256)
        yield "mut%d" % i, bytes(b)


def main():
    bad = 0
    n = 0
    for name, data in cases():
        n += 1
        path = os.path.join(OUT, name + ".macho")
        open(path, "wb").write(data)
        try:
            r = subprocess.run([RT, path], capture_output=True, timeout=8)
            rc = r.returncode
            out = (r.stdout + r.stderr).decode("utf-8", "replace")
            crash = rc < 0 or rc in (134, 139) or "panicked" in out or "RUST_BACKTRACE" in out
            status = "ok" if not crash else "CRASH"
            print("%-20s rc=%-4d %s" % (name, rc, status))
            if crash:
                bad += 1
        except subprocess.TimeoutExpired:
            print("%-20s TIMEOUT" % name)
            bad += 1
    # a valid image must still run correctly
    r = subprocess.run([RT, "tests/hello/hello.swift.macho"], capture_output=True, timeout=10)
    good = b"hello darwin from swift mach-o" in r.stdout and r.returncode == 0
    print("valid=ok" if good else "valid=FAIL")
    if not good:
        bad += 1
    print("fuzz cases=%d bad=%d" % (n, bad))
    if bad:
        print("PHASE23_FUZZ_FAIL")
        return 1
    print("PHASE23_FUZZ_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
