#!/usr/bin/env bash
# Phase 12c: KVO/KVC — addObserver/setValue(_:forKey:) invokes the observer's
# observeValueForKeyPath:ofObject:change:context: (with change + context),
# value(forKey:) reads the property, removeObserver stops notifications.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p12_kvo.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
kvo=before=init after=alpha events=name:kind=0:ctx=1
kvo2=value=beta count=1
P12_KVO_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE12_KVO_PASS"; else echo "PHASE12_KVO_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
