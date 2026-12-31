#!/usr/bin/env bash
# P3.6 media gate: AVFoundation playback timeline (rate/seek/currentTime,
# periodic + boundary observers, play-to-end pause + didPlayToEndTime
# notification, failed item for a missing file) and WebKit DOM access from
# JavaScript (body.textContent, getElementById, title).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
rm -f "${TMPDIR:-/tmp}/dw_media_probe.wav"
want="$(cat <<'EXP'
media=asset=1 item=1 player=1 playable=1
duration=2.00 status=1
play=rate=1 tcs=2
advance=periodic=1 t=0.5
advance2=periodic=2 t=1.5
seek=time=0.5 done=1
end=rate=0 tcs=0 ended=1 boundary=1 notify=1
missing=asset=1 status=2
webkit=title=DOM Page
dom=DOM Page|Hello DOM text=has-text
dom2=byid=Para text
MEDIA_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_MEDIA_PASS"; else echo "MODERN_MEDIA_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
