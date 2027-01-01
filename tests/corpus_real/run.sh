#!/usr/bin/env bash
# Real-corpus gate: runs downloaded upstream macOS x86_64 binaries under
# darwulator-rt and checks their core behaviour.  These are real third-party
# programs (jq 1.8.2, fd 10.5.2, ripgrep 16.0.0), not synthetic clients.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
RT=./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt
export DARWULATOR_LIBDIRS="$ROOT/tests/tier2:$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/cxx"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
check() { # name actual expected
  if [ "$2" = "$3" ]; then echo "$1: ok"; else echo "$1: FAIL got=[$2] want=[$3]"; fail=1; fi
}

# ---- jq: JSON filter core ----
printf '{"users":[{"name":"Alice","age":30},{"name":"Bob","age":25}]}\n' > "$TMP/in.json"
check jq-version "$(timeout 10 $RT "$HERE/bin/jq" --version 2>/dev/null)" "jq-1.8.2"
check jq-field "$(timeout 10 $RT "$HERE/bin/jq" -c '.users[0].name' < "$TMP/in.json" 2>/dev/null)" '"Alice"'
check jq-map "$(timeout 10 $RT "$HERE/bin/jq" -c '.users | map(.age) | add' < "$TMP/in.json" 2>/dev/null)" "55"
check jq-sort "$(timeout 10 $RT "$HERE/bin/jq" -c '.users | sort_by(.age) | .[0].name' < "$TMP/in.json" 2>/dev/null)" '"Bob"'
check jq-select "$(timeout 10 $RT "$HERE/bin/jq" -c '.users[] | select(.age > 26) | .name' < "$TMP/in.json" 2>/dev/null)" '"Alice"'
check jq-arith "$(timeout 10 $RT "$HERE/bin/jq" -n -c '1+1, 2*3, 10, 3.5' 2>/dev/null | tr '\n' ',')" "2,6,10,3.5,"
check jq-object "$(timeout 10 $RT "$HERE/bin/jq" -n -c '{"x":1} + {"y":2}' 2>/dev/null)" '{"x":1,"y":2}'
check jq-range "$(timeout 10 $RT "$HERE/bin/jq" -n -c '[range(5)]' 2>/dev/null)" '[0,1,2,3,4]'

# ---- fd: file discovery ----
mkdir -p "$TMP/srch/sub"
printf 'hello world\nsecond line\n' > "$TMP/srch/a.txt"
printf 'no match here\n' > "$TMP/srch/b.txt"
printf 'hello again\n' > "$TMP/srch/sub/c.md"
check fd-version "$(timeout 10 $RT "$HERE/bin/fd" --version 2>/dev/null | head -1)" "fd 10.5.2"
fd_out="$(timeout 10 $RT "$HERE/bin/fd" -t f txt "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ',')"
check fd-search "$fd_out" "a.txt,b.txt,"
fd_ext="$(timeout 10 $RT "$HERE/bin/fd" -t f -e md . "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ',')"
check fd-ext "$fd_ext" "sub/c.md,"

# ---- ripgrep: content search ----
check rg-version "$(timeout 10 $RT "$HERE/bin/rg" --version 2>/dev/null | head -1 | awk '{print $1}')" "ripgrep"
rg_out="$(timeout 10 $RT "$HERE/bin/rg" -n -e hello "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ';')"
check rg-search "$rg_out" "a.txt:1:hello world;sub/c.md:1:hello again;"
check rg-count "$(timeout 10 $RT "$HERE/bin/rg" -c -e hello "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ';')" "a.txt:1;sub/c.md:1;"
check rg-nomatch "$(timeout 10 $RT "$HERE/bin/rg" -e zzzznomatch "$TMP/srch" >/dev/null 2>&1; echo $?)" "1"

# ---- bat: syntax highlighting / line numbers ----
printf 'hello\nworld\n' > "$TMP/bat.txt"
check bat-version "$(timeout 10 $RT "$HERE/bin/bat" --version 2>/dev/null | awk '{print $1, $2}')" "bat 0.27.0"
check bat-plain "$(timeout 10 $RT "$HERE/bin/bat" --plain --style=plain "$TMP/bat.txt" 2>/dev/null | tr '\n' '|')" "hello|world|"
bat_n="$(timeout 10 $RT "$HERE/bin/bat" -n --style=plain --color=never "$TMP/bat.txt" 2>/dev/null | sed 's/^ *//' | tr '\n' '|')"
check bat-numbers "$bat_n" "1 hello|2 world|"

# ---- hyperfine: benchmark harness (spawns a shell) ----
hf="$(timeout 20 $RT "$HERE/bin/hyperfine" --runs 1 --warmup 0 'echo hi' 2>/dev/null)"
check hyperfine-version "$(timeout 10 $RT "$HERE/bin/hyperfine" --version 2>/dev/null)" "hyperfine 2.0.0"
check hyperfine-bench "$(printf '%s' "$hf" | grep -c 'Benchmark 1: echo hi')" "1"
check hyperfine-time "$(printf '%s' "$hf" | grep -c 'Wall Time')" "1"

# ---- zoxide: database write + query ----
check zoxide-version "$(timeout 10 $RT "$HERE/bin/zoxide" --version 2>/dev/null)" "zoxide 0.11.0"
check zoxide-init "$(timeout 10 $RT "$HERE/bin/zoxide" init bash 2>/dev/null | head -1)" "# shellcheck shell=bash"
mkdir -p "$TMP/zproj"
HOME="$TMP" timeout 10 $RT "$HERE/bin/zoxide" add "$TMP/zproj" >/dev/null 2>&1
check zoxide-query "$(HOME="$TMP" timeout 10 $RT "$HERE/bin/zoxide" query zproj 2>/dev/null)" "$TMP/zproj"

# ---- xsv: CSV toolkit ----
printf 'a,b\n1,2\n3,4\n' > "$TMP/t.csv"
check xsv-version "$(timeout 10 $RT "$HERE/bin/xsv" --version 2>/dev/null)" "0.13.0"
check xsv-count "$(timeout 10 $RT "$HERE/bin/xsv" count "$TMP/t.csv" 2>/dev/null)" "2"
check xsv-select "$(timeout 10 $RT "$HERE/bin/xsv" select b "$TMP/t.csv" 2>/dev/null | tr '\n' ',')" "b,2,4,"

# ---- third wave: hexyl / sd / dust / just / genact ----
check hexyl-version "$(timeout 10 $RT "$HERE/bin/hexyl" --version 2>/dev/null)" "hexyl 0.17.0"
printf 'hello\n' > "$TMP/hx.txt"
hex_line="$(timeout 10 $RT "$HERE/bin/hexyl" --color=never "$TMP/hx.txt" 2>/dev/null | sed -n '2p')"
check hexyl-dump "$(printf '%s' "$hex_line" | grep -c '68 65 6c 6c 6f 0a')" "1"
check sd-version "$(timeout 10 $RT "$HERE/bin/sd" --version 2>/dev/null)" "sd 1.0.0"
check sd-replace "$(printf 'foo bar foo\n' | timeout 10 $RT "$HERE/bin/sd" 'foo' 'baz' 2>/dev/null)" "baz bar baz"
check dust-version "$(timeout 10 $RT "$HERE/bin/dust" --version 2>/dev/null)" "Dust 1.2.8"
mkdir -p "$TMP/dsub"; printf '12345' > "$TMP/dsub/f.bin"
check dust-size "$(timeout 10 $RT "$HERE/bin/dust" "$TMP/dsub" 2>/dev/null | grep -c 'f.bin')" "1"
check just-version "$(timeout 10 $RT "$HERE/bin/just" --version 2>/dev/null)" "just 1.60.0"
printf 'build:\n\techo built-ok\n' > "$TMP/justfile"
check just-run "$(cd "$TMP" && timeout 15 "$ROOT/crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt" "$HERE/bin/just" build 2>/dev/null | tail -1)" "built-ok"
check genact-version "$(timeout 10 $RT "$HERE/bin/genact" --version 2>/dev/null)" "genact 1.6.0"
check genact-modules "$(timeout 10 $RT "$HERE/bin/genact" -l 2>/dev/null | head -2 | tr '\n' '|')" "Available modules:|  ansible|"

# ---- Go binaries (yq 4.55.1, lazygit 0.69.0): Go runtime on real threads ----
printf 'name: demo\nitems:\n  - 1\n  - 2\n' > "$TMP/y.yml"
check yq-version "$(timeout 10 $RT "$HERE/bin/yq" --version 2>/dev/null | awk '{print $NF}')" "v4.55.1"
check yq-field "$(timeout 10 $RT "$HERE/bin/yq" '.name' "$TMP/y.yml" 2>/dev/null)" "demo"
check yq-json "$(timeout 10 $RT "$HERE/bin/yq" -o json -I 0 '.' "$TMP/y.yml" 2>/dev/null)" '{"name":"demo","items":[1,2]}'
check yq-eval "$(timeout 10 $RT "$HERE/bin/yq" -n '1 + 2' 2>/dev/null)" "3"
check lazygit-version "$(timeout 10 $RT "$HERE/bin/lazygit" --version 2>/dev/null | grep -c 'version=0.69.0')" "1"

# ---- fourth wave: fzf / jaq / dua ----
check fzf-version "$(timeout 10 $RT "$HERE/bin/fzf" --version 2>/dev/null | awk '{print $1}')" "0.77.0"
printf 'apple\nbanana\napricot\n' > "$TMP/fz.txt"
check fzf-filter "$(timeout 10 $RT "$HERE/bin/fzf" --filter=ap < "$TMP/fz.txt" 2>/dev/null | tr '\n' ',')" "apple,apricot,"
check jaq-version "$(timeout 10 $RT "$HERE/bin/jaq" --version 2>/dev/null)" "jaq 3.2.0"
check jaq-eval "$(echo '{"a":[1,2,3]}' | timeout 10 $RT "$HERE/bin/jaq" -c '.a | map(. * 2)' 2>/dev/null)" "[2,4,6]"
check jaq-field "$(echo '{"a":1}' | timeout 10 $RT "$HERE/bin/jaq" '.a' 2>/dev/null)" "1"
check dua-version "$(timeout 10 $RT "$HERE/bin/dua" --version 2>/dev/null)" "dua 3.2.0"
check dua-help "$(timeout 10 $RT "$HERE/bin/dua" --help 2>/dev/null | grep -c -- '--format')" "1"

# ---- fifth wave: lazydocker / tailspin ----
check lazydocker-version "$(timeout 10 $RT "$HERE/bin/lazydocker" --version 2>/dev/null | head -1)" "Version: 0.25.2"
printf '2026-01-01 INFO hello world\n' > "$TMP/app.log"
check tspin-version "$(timeout 10 $RT "$HERE/bin/tspin" --version 2>/dev/null)" "tspin 7.0.0"
check tspin-highlight "$(timeout 10 $RT "$HERE/bin/tspin" < "$TMP/app.log" 2>/dev/null | sed "s/\x1b\[[0-9;]*m//g" | grep -c "INFO hello world")" "1"

# ---- yazi / ya: Rust TUI (DiskArbitration placeholder + fcntl F_DUPFD_CLOEXEC) ----
check yazi-version "$(timeout 10 $RT "$HERE/bin/yazi" --version 2>/dev/null | grep -c 'Version: 26.9.1')" "1"
check ya-version "$(timeout 10 $RT "$HERE/bin/ya" --version 2>/dev/null | grep -c 'Version: 26.9.1')" "1"

# ---- sixth wave: xh (Rust HTTP client) ----
check xh-version "$(timeout 10 $RT "$HERE/bin/xh" --version 2>/dev/null | head -1)" "xh 0.26.3"
check xh-help "$(timeout 10 $RT "$HERE/bin/xh" --help 2>/dev/null | grep -c 'sending HTTP requests')" "1"

# ---- ninth wave: typos 1.30.2 (spell checker) + diskus 0.9.0 (disk usage) ----
check typos-version "$(timeout 10 $RT "$HERE/bin/typos" --version 2>/dev/null)" "typos-cli 1.30.2"
mkdir -p "$TMP/typos_proj"
printf 'The quick brown fox\n' > "$TMP/typos_proj/a.txt"
printf 'teh quick brown fox\n' > "$TMP/typos_proj/b.txt"
check typos-detect "$(timeout 15 $RT "$HERE/bin/typos" "$TMP/typos_proj" 2>/dev/null | grep -c 'should be `the`')" "1"
check diskus-version "$(timeout 10 $RT "$HERE/bin/diskus" --version 2>/dev/null)" "diskus 0.9.0"
check diskus-size "$(timeout 15 $RT "$HERE/bin/diskus" "$TMP/typos_proj" 2>/dev/null | grep -cE '^[0-9]+$')" "1"

# ---- eighth wave: tokei 12.1.2 (Rust code counter; filesystem walk + JSON) ----
check tokei-version "$(timeout 10 $RT "$HERE/bin/tokei" --version 2>/dev/null)" "tokei 12.1.2 compiled with serialization support: json, cbor, yaml"
mkdir -p "$TMP/tk_proj"
printf 'fn main() {\n    println!("hi");\n}\n' > "$TMP/tk_proj/a.rs"
printf '# comment\nprint(1)\n' > "$TMP/tk_proj/b.py"
check tokei-rust-lines "$(timeout 15 $RT "$HERE/bin/tokei" "$TMP/tk_proj" 2>/dev/null | grep -E '^ Rust' | awk '{print $3}')" "3"
check tokei-python-comments "$(timeout 15 $RT "$HERE/bin/tokei" "$TMP/tk_proj" 2>/dev/null | grep -E '^ Python' | awk '{print $5}')" "1"
check tokei-json "$(timeout 15 $RT "$HERE/bin/tokei" -o json "$TMP/tk_proj" 2>/dev/null | grep -c '"Rust"')" "1"
check tokei-total-files "$(timeout 15 $RT "$HERE/bin/tokei" -o json "$TMP/tk_proj" 2>/dev/null | python3 -c 'import json,sys; d=json.load(sys.stdin); print(sum(len(v["reports"]) for v in d.values()))' 2>/dev/null)" "2"

# ---- seventh wave: zellij 0.46.2 (large Rust TUI; OpenGL/CloudKit/libcurl stubs) ----
check zellij-version "$(timeout 10 $RT "$HERE/bin/zellij" --version 2>/dev/null | grep -c 'zellij 0.46.2')" "1"
check zellij-help "$(timeout 10 $RT "$HERE/bin/zellij" --help 2>/dev/null | grep -c 'A terminal workspace')" "1"

if [ "$fail" = 0 ]; then echo "CORPUS_REAL_PASS"; else echo "CORPUS_REAL_FAIL"; exit 1; fi
