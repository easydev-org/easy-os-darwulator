#!/usr/bin/env bash
# P27.3z+26: real behaviour for styles (datePicker/gauge/progress/controlGroup/
# disclosure/labeledContent), environmentObject, gesture variants, transaction,
# accessibilityActions/traits, actionSheet, preference-value modifiers,
# rowSeparator/rowInsets/navigationTitle/foregroundStyle and misc modifiers.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p273f.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
styles=count=6 names=["controlGroupStyle", "datePickerStyle", "disclosureGroupStyle", "gaugeStyle", "labeledContentStyle", "progressViewStyle"] texts=["DateStyled", "GaugeStyled", "ProgressStyled", "GroupStyled", "DisclosureStyled", "LabeledStyled"]
envobj=["MyModel"]
gesture=["gesture", "gesture", "gesture", "gesture", "gesture"]
txn=["txn"]
a11y=actions=1 traits=4 labels=[]
sheet=action=["Choose"] alerts=["Choose"]
pref=["backgroundPreferenceValue:PrefKey=3", "overlayPreferenceValue:PrefKey=5"] texts=["ov5", "p1", "p2", "bg3", "p3"]
row=sep=["1", "0"] insets=["rowInsets:6.0"] nav=["Title"]
misc3=fg=["007aff"] eq=true events=15 traits=5
P273F_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_STYLES_PASS"; else echo "PHASE27_SWIFTUI_STYLES_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
