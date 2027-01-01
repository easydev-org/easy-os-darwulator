#!/usr/bin/env bash
# P3.6 media gate: AVFoundation playback timeline (rate/seek/currentTime,
# periodic + boundary observers, play-to-end pause + didPlayToEndTime
# notification, failed item for a missing file) and WebKit DOM access from
# JavaScript (body.textContent, getElementById, title).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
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

# ---- P3.6 AVFAudio: AVAudioPlayer state machine on a 2 s WAV ----
out_audio="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/audioprobe.macho" 2>/dev/null)"
printf '%s\n' "$out_audio"
rm -f "${TMPDIR:-/tmp}/dw_audio_probe.wav"
want_audio="$(cat <<'EXP'
audio=loaded=1 err=1 dur=2.0 channels=1
prep=1 playing=0 time=0.0
play=playing=1
adv=time=0.5 playing=1
pause=playing=0 time=0.5
seek=time=0.5
end=time=2.0 playing=0 finished=1 ok=1
replay=time=0.1 playing=1
stop=time=0.0 playing=0
loop1=time=0.0 playing=1 loops=0
loop2=time=2.0 playing=0 finished=1
data=loaded=1 dur=2.0
AUDIO_PROBE_DONE
EXP
)"
if [ "$out_audio" = "$want_audio" ]; then echo "MODERN_AUDIO_PASS"; else echo "MODERN_AUDIO_FAIL"; diff <(printf '%s\n' "$want_audio") <(printf '%s\n' "$out_audio") || true; exit 1; fi

# ---- P3.6 AVFoundation: AVAssetExportSession presets/types/export/cancel/fail ----
out_export="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/exportprobe.macho" 2>/dev/null)"
printf '%s\n' "$out_export"
want_export="$(cat <<'EXP'
presets=11 passthrough=1
session=created=1 preset=1 status=1
types=8 hasMpeg4=1 hasQTMovie=1
compat=1 timeRange=0.0
export=finished=1 status=3 progress=1.0 size=2048
cancel=status=5
fail=done=1 status=4
EXPORT_PROBE_DONE
EXP
)"
if [ "$out_export" = "$want_export" ]; then echo "MODERN_EXPORT_PASS"; else echo "MODERN_EXPORT_FAIL"; diff <(printf '%s\n' "$want_export") <(printf '%s\n' "$out_export") || true; exit 1; fi

# ---- P3.6 AVFAudio: AVAudioEngine offline manual rendering ----
out_eng="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/audioprobe2.macho" 2>/dev/null)"
printf '%s\n' "$out_eng"
want_eng="$(cat <<'EXP'
fmt=rate=48000 ch=1 common=1 std=1 inter=0
buf=cap=8 len=4 stride=1 fc=1
eng=ok=1 manual=1 st=0 len=4 out=1,2,3,4 stime=4
time=valid=1 st=100 rate=48000 host=0
EXP
)"
if [ "$out_eng" = "$want_eng" ]; then echo "MODERN_AUDIO_ENGINE_PASS"; else echo "MODERN_AUDIO_ENGINE_FAIL"; diff <(printf '%s\n' "$want_eng") <(printf '%s\n' "$out_eng") || true; exit 1; fi

# ---- P3.6 AVFoundation: AVAssetReader / AVAssetReaderTrackOutput ----
python3 - "$TMPDIR" <<'PY'
import struct, sys, os
p = os.path.join(sys.argv[1] if sys.argv[1] else "/tmp", "dw_reader_probe.wav")
sr = 8000; n = sr * 2
data = b"\x00\x00" * n
hdr = b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVEfmt " + struct.pack("<IHHIIHH", 16, 1, 1, sr, sr * 2, 2, 16) + b"data" + struct.pack("<I", len(data))
open(p, "wb").write(hdr + data)
PY
out_reader="$(TZ=UTC DW_WAV="${TMPDIR:-/tmp}/dw_reader_probe.wav" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/readerprobe.macho" 2>/dev/null)"
printf '%s\n' "$out_reader"
rm -f "${TMPDIR:-/tmp}/dw_reader_probe.wav"
want_reader="$(cat <<'EXP'
reader=asset=1 status=2 canAdd=1 started=1 chunks=2 total=32044 first=15660 status2=2
cancel=before=1 after=4
missing=reader=1
READER_PROBE_DONE
EXP
)"
if [ "$out_reader" = "$want_reader" ]; then echo "MODERN_READER_PASS"; else echo "MODERN_READER_FAIL"; diff <(printf '%s\n' "$want_reader") <(printf '%s\n' "$out_reader") || true; exit 1; fi

# ---- P3.6 AVFoundation: AVAssetWriter / AVAssetWriterInput ----
out_writer="$(TZ=UTC DW_OUT="${TMPDIR:-/tmp}/dw_writer_probe.wav" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/writerprobe.macho" 2>/dev/null)"
printf '%s\n' "$out_writer"
rm -f "${TMPDIR:-/tmp}/dw_writer_probe.wav"
want_writer="$(cat <<'EXP'
writer=ok=1 canAdd=1
write=started=1 ready=1 append=1 status=1
finish=done=1 status=2 len=1044 riff=1 wave=1
cancel=status=4 missing=1
WRITER_PROBE_DONE
EXP
)"
if [ "$out_writer" = "$want_writer" ]; then echo "MODERN_WRITER_PASS"; else echo "MODERN_WRITER_FAIL"; diff <(printf '%s\n' "$want_writer") <(printf '%s\n' "$out_writer") || true; exit 1; fi

# ---- P3.6 AVFAudio codecs: AVAudioFile WAV/MP3 + AVAudioConverter ----
out_codec="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/audioprobe3.macho" 2>/dev/null)"
printf '%s\n' "$out_codec"
want_codec="$(cat <<'EXP'
wav=write=1 read=1 len=22050 rate=44100 ch=1
wavread=ok=1 frames=22050
mp3=write=1 bytes=N magic=1
mp3read=ok=1 len=N
conv=ok=1 frames=11025
AUDIO_CODEC_PROBE_DONE
EXP
)"
out_codec="$(printf '%s\n' "$out_codec" | sed -E 's/^(mp3=write=1 bytes=)[0-9]+/\1N/; s/^(mp3read=ok=1 len=)[0-9]+/\1N/')"
if [ "$out_codec" = "$want_codec" ]; then echo "MODERN_AUDIO_CODEC_PASS"; else echo "MODERN_AUDIO_CODEC_FAIL"; diff <(printf '%s\n' "$want_codec") <(printf '%s\n' "$out_codec") || true; exit 1; fi

# ---- P3.6 AVFoundation video codecs: VP8/VP9 (libvpx) via AVAssetWriter/Reader ----
out_vpx="$(TZ=UTC TMPDIR="${TMPDIR:-/tmp}" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/vpxprobe.macho" 2>/dev/null)"
printf '%s\n' "$out_vpx"
want_vpx="$(cat <<'EXP'
vpx=vp8 writer=1 appended=3 finished=1 ivf=1 fourcc=1 bytes=N reader=1 frames=3 match=3 lastB=N status=2
vpx=vp9 writer=1 appended=3 finished=1 ivf=1 fourcc=1 bytes=N reader=1 frames=3 match=3 lastB=N status=2
VPX_PROBE_DONE
EXP
)"
out_vpx="$(printf '%s\n' "$out_vpx" | sed -E 's/ bytes=[0-9]+/ bytes=N/; s/ lastB=-?[0-9]+/ lastB=N/')"
if [ "$out_vpx" = "$want_vpx" ]; then echo "MODERN_VPX_PASS"; else echo "MODERN_VPX_FAIL"; diff <(printf '%s\n' "$want_vpx") <(printf '%s\n' "$out_vpx") || true; exit 1; fi
