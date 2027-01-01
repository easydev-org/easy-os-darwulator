#!/usr/bin/env bash
# Render a demo SwiftUI app + macOS-style window chrome (traffic lights) and
# write a PNG screenshot (360x248) via the software rasterizer.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
OUT="${1:-/tmp/dw_shot.png}"
TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" \
  timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/shot.swift.macho" >/dev/null 2>&1
python3 - "$OUT" <<'PY'
import struct, sys, zlib
W, H = 360, 248
d = open("/tmp/shot.rgba", "rb").read()
def chunk(t, b):
    c = t + b
    return struct.pack(">I", len(b)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)
raw = b"".join(b"\x00" + d[y*W*4:(y+1)*W*4] for y in range(H))
out = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(out)
print("wrote", sys.argv[1], len(out), "bytes", W, "x", H)
PY
