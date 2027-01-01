#!/usr/bin/env bash
# P2.1 PDF gate: CGPDFContextCreateWithURL + BeginPage/EndPage/Close write a
# real PDF-1.4 (page content streams for fill/stroke ops) and CGPDFDocument
# reads it back (page count, MediaBox, missing-file = NULL).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
PDF_OUT="${TMPDIR:-/tmp}/dw_pdf_probe.pdf"
rm -f "$PDF_OUT"
out="$(TZ=UTC PDF_OUT="$PDF_OUT" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
rm -f "$PDF_OUT"
want="$(cat <<'EXP'
ctx=1
closed=1
magic=%PDF-1.4 eof=1
doc=1 pages=2
page2=200x100
page1=200x100 nil=1
info=ver=1.4 enc=0 unlocked=1 rot=0
missing=1
PDF_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_PDF_PASS"; else echo "MODERN_PDF_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi

# P2.1 PDF rendering: CGContextDrawPDFPage replays the page content stream into
# a raster context (red fill 10,10 30x20 + blue 2px stroke 60,40 20x20).
dout="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/drawprobe.macho" 2>/dev/null)"
printf '%s\n' "$dout"
dwant="$(cat <<'EXP'
ctx=true
pages=1
red=255,0,0 outside=0,0,0 stroke=0,0,255 ops=5
DRAW_PROBE_DONE
EXP
)"
if [ "$dout" = "$dwant" ]; then echo "MODERN_PDF_DRAW_PASS"; else echo "MODERN_PDF_DRAW_FAIL"; diff <(printf '%s\n' "$dwant") <(printf '%s\n' "$dout") || true; exit 1; fi

# P2.1 PDFKit: PDFDocument/PDFPage backed by the CoreGraphics PDF reader.
kout="$(TZ=UTC DW_PDFK_PATH="${TMPDIR:-/tmp}/dw_pdf_draw_probe.pdf" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/pdfkitprobe.macho" 2>/dev/null)"
printf '%s\n' "$kout"
kwant="$(cat <<'EXP'
pdfkit=doc=1 pages=1 ver=1.4 enc=0
pdfkit=page=1 box=100x80 rot=0 ref=1
pdfkit=draw=255,0,0
pdfkit=thumb=1 size=8x8
pdfobj=scan=1 ops=6 nums=3
EXP
)"
if [ "$kout" = "$kwant" ]; then echo "MODERN_PDFKIT_PASS"; else echo "MODERN_PDFKIT_FAIL"; diff <(printf '%s\n' "$kwant") <(printf '%s\n' "$kout") || true; exit 1; fi
rm -f "${TMPDIR:-/tmp}/dw_pdf_draw_probe.pdf"
