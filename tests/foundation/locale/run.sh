#!/usr/bin/env bash
# Phase 1: locale-aware NSDateFormatter (en/de/fr/es/ja/zh month + weekday
# names, short/long forms, parsing localized names, fallback to English).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
loc=en_US ok=true Wednesday, 1 May 2024
loc=de_DE ok=true Mittwoch, 1 Mai 2024
loc=fr_FR ok=true mercredi, 1 mai 2024
loc=es_ES ok=true miércoles, 1 mayo 2024
loc=ja_JP ok=true 水曜日, 1 5月 2024
loc=zh_CN ok=true 星期三, 1 五月 2024
parse=true
short=mer., 1 mai 2024
fallback=May
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_LOCALE_PASS"; else echo "PHASE1_LOCALE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
