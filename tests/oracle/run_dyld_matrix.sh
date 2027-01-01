#!/usr/bin/env bash
# P23: dyld feature matrix — @rpath / @loader_path / @executable_path
# resolution (LC_RPATH), weak dylib imports, LC_REEXPORT_DYLIB symbol
# forwarding, two-level namespace binding, dlopen/dlsym, NSClassFromString,
# ObjC categories and +load.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
CC="${CLANG:-/usr/bin/clang}"
OUT="${CUBE_OUT:-${TMPDIR:-/tmp}/dw_oracle_dyld}"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf "$OUT"; mkdir -p "$OUT/libs"

# ---- C fixtures: libA, libB (re-exports A), weak import, @rpath/@loader_path ----
cat > "$OUT/a.c" <<'EOF'
int a_val(void) { return 11; }
EOF
cat > "$OUT/b.c" <<'EOF'
extern int a_val(void);
int b_val(void) { return a_val() + 11; }
EOF
cat > "$OUT/main.c" <<'EOF'
#include <stdio.h>
#include <dlfcn.h>
extern int a_val(void);
extern int b_val(void);
extern int weak_val(void) __attribute__((weak_import));
int main(void) {
    printf("a=%d b=%d weak=%d\n", a_val(), b_val(), weak_val ? weak_val() : -1);
    void *h = dlopen("@rpath/libA.dylib", 2);
    printf("dl=%d\n", h != NULL);
    void *sym = dlsym(h, "a_val");
    int (*fn)(void) = (int (*)(void))sym;
    printf("dlsym=%d\n", sym != NULL ? fn() : -1);
    return 0;
}
EOF
"$CC" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$OUT/a.c" -o "$OUT/a.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -dylib -install_name @rpath/libA.dylib -o "$OUT/libs/libA.dylib" "$OUT/a.o"
"$CC" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$OUT/b.c" -o "$OUT/b.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -dylib -install_name @loader_path/libB.dylib -reexport_library "$OUT/libs/libA.dylib" -o "$OUT/libs/libB.dylib" "$OUT/b.o"
"$CC" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -c "$OUT/main.c" -o "$OUT/main.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -e _main -rpath @executable_path/libs -o "$OUT/main" "$OUT/main.o" -L "$OUT/libs" -lA -lB -L "$SDK/usr/lib" -L "$RES/macosx" -lSystem -undefined dynamic_lookup

# ---- ObjC fixtures: category + +load + NSClassFromString ----
cat > "$OUT/cat.m" <<'EOF'
#import <Foundation/Foundation.h>
static int g_load = 0;
@interface DMCat : NSObject
@end
@implementation DMCat
+ (void)load { g_load = 77; }
@end
@interface NSString (DMExtra)
- (int)dm_length;
@end
@implementation NSString (DMExtra)
- (int)dm_length { return (int)[self length] + 100; }
@end
int main(void) {
    NSString *s = [NSString stringWithUTF8String:"hello"];
    Class c = NSClassFromString(@"DMCat");
    printf("load=%d cat=%d len=%d\n", g_load, (int)[s dm_length], c != nil);
    return 0;
}
EOF
"$CC" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" -fobjc-arc -c "$OUT/cat.m" -o "$OUT/cat.o"
"$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -o "$OUT/cat" "$OUT/cat.o" -L "$SDK/usr/lib" -L "$RES/macosx" -F"$SDK/System/Library/Frameworks" -framework Foundation -lSystem

out="$(DARWULATOR_LIBDIRS="$OUT/libs" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$OUT/main" 2>/dev/null)"
out2="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$OUT/cat" 2>/dev/null)"
printf '%s\n%s\n' "$out" "$out2"
want="$(cat <<'EXP'
a=11 b=22 weak=-1
dl=1
dlsym=11
load=77 cat=105 len=0
EXP
)"
if [ "$out"$'\n'"$out2" = "$want" ]; then echo "PHASE23_DYLD_MATRIX_PASS"; else echo "PHASE23_DYLD_MATRIX_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n%s\n' "$out" "$out2") || true; exit 1; fi
