#!/usr/bin/env python3
"""P23 symbol-leak gate: our dylibs must not export non-Apple helper symbols
into the app-visible namespace, except for the documented `dw_` / `_dw_`
private bridge prefixes and Swift runtime / ObjC runtime metadata.

Exports are classified:
  * swift/objc metadata: _$s, _$S, _OBJC_, _OBJC_CLASS_$_..., __swift*, _swift*
  * Apple C symbols: exported by libFoundation/libAppKit/... with their
    Darwin underscore names (_NS*, _CF*, _kCF*, _class_*, _objc_*, ...)
  * private bridge: _dw_*, dw_* (darwulator internal C ABI, documented)
  * LEAK: anything else
"""
import os, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
os.chdir(ROOT)

LIBS = [
    "swift/Foundation/libFoundation.dylib",
    "swift/AppKit/libAppKit.dylib",
    "swift/Combine/libCombine.dylib",
    "swift/OSLog/libOSLog.dylib",
    "swift/UniformTypeIdentifiers/libUniformTypeIdentifiers.dylib",
    "swift/UserNotifications/libUserNotifications.dylib",
    "swift/CoreGraphics/libCoreGraphics.dylib",
    "swift/QuartzCore/libQuartzCore.dylib",
    "swift/Metal/libMetal.dylib",
    "swift/SwiftUI/libSwiftUI.dylib",
    "swift/Observation/libObservation.dylib",
    "swift/ObjectiveC/libObjectiveC.dylib",
]

APPLE_PREFIXES = (
    "_$s", "_$S", "_$e", "_$E", "_OBJC_", "_OBJC_CLASS_$_", "_OBJC_METACLASS_$_",
    "__swift", "_swift", "__Block", "__NS", "__Unwind", "___",
    "_NS", "_CF", "_kCF", "_CG", "_CT", "_CA", "_MTL", "_MTK",
    "_class_", "_sel_", "_method_", "_object_", "_imp_", "_objc_", "_protocol_",
    "_property_", "_ivar_", "_except", "_dispatch_", "_os_", "_xpc_",
    "_pthread_", "_malloc", "_free", "_calloc", "_realloc", "_mem", "_str",
    "_printf", "_puts", "_fopen", "_fclose", "_fwrite", "_fread", "_abort",
    "_exit", "_getenv", "_clock_", "_nanosleep", "_usleep", "_syscall",
    "_dl", "_qsort", "_bsearch", "_sqrt", "_floor", "_ceil", "_sin", "_cos",
    "_pow", "_exp", "_log", "_fmod", "_round", "_trunc", "_nearbyint", "_rint",
    "_snprintf", "_vsnprintf", "_vfprintf", "_fprintf", "_fputc", "_fputs",
    "_fflush", "_setjmp", "_longjmp", "_sigaction", "_signal", "_kill",
    "_getpid", "_open", "_read", "_write", "_close", "_lseek", "_stat",
    "_fstat", "_mmap", "_mprotect", "_munmap", "_madvise", "_sem_",
    "_sysconf", "_getcwd", "_realpath", "_readlink", "_access", "_mkdir",
    "_rmdir", "_unlink", "_rename", "_opendir", "_readdir", "_closedir",
    "_mach_", "_task_", "_thread_", "_host_", "_vm_", "_mig_",
    "_bzero", "_bcopy", "_errno", "_sin", "_cos", "_tan", "_asin", "_acos",
    "_atan", "_atan2", "_sinh", "_cosh", "_tanh", "_log2", "_log10", "_exp2",
    "_ldexp", "_frexp", "_modf", "_hypot", "_cbrt", "_erf", "_tgamma",
    "_isnan", "_isinf", "_signbit", "_copysign", "_fabs", "_fmin", "_fmax",
    "_fma", "_remainder", "_scalbn", "_ilogb", "_logb", "_nextafter",
    "_NSLog", "_NSHomeDirectory", "_NSTemporaryDirectory",
    "_CGAffineTransform", "_CGPoint", "_CGSize", "_CGRect", "_CGVector",
    "_kCG", "_kCT", "_kCA", "_kSec", "_Sec", "_UIApplication",
    "_objc_msgSend", "_objc_alloc", "_objc_retain", "_objc_release",
    "_objc_autorelease", "_objc_storeStrong", "_objc_sync_",
    "_swift_", "__darwin", "_darwin", "_uname", "_gettimeofday", "_time",
    "_localtime", "_gmtime", "_strftime", "_mktime", "_tzset",
    "_strtod", "_strtol", "_strtoll", "_strtoul", "_strtoull", "_atoi",
    "_atof", "_atol", "_qsort_r", "_rand", "_srand", "_random", "_arc4random",
    "_getentropy", "_uuid_", "_mach_absolute_time", "_mach_timebase_info",
    "_setlocale", "_localeconv", "_nl_langinfo", "_iconv",
)

PRIVATE_PREFIXES = ("_dw", "dw", "__dw")


def main():
    leaks = []
    total = 0
    for lib in LIBS:
        if not os.path.isfile(lib):
            print("MISSING", lib)
            leaks.append((lib, "<missing>"))
            continue
        r = subprocess.run(["/usr/bin/llvm-nm", "-g", "--defined-only", lib],
                           capture_output=True, text=True)
        if r.returncode != 0:
            print("nm failed", lib, r.stderr[:120])
            leaks.append((lib, "<nm failed>"))
            continue
        syms = []
        for line in r.stdout.splitlines():
            parts = line.split()
            if len(parts) >= 3:
                syms.append(parts[2])
        bad = []
        for s in syms:
            if s.startswith(APPLE_PREFIXES) or s.startswith(PRIVATE_PREFIXES):
                continue
            bad.append(s)
        total += len(syms)
        print("%-52s exports=%-6d leaks=%d" % (lib, len(syms), len(bad)))
        for b in sorted(set(bad))[:20]:
            print("  LEAK", b)
        for b in bad:
            leaks.append((lib, b))
    print("TOTAL symbols=%d leaks=%d" % (total, len(leaks)))
    if leaks:
        print("PHASE23_SYMLEAK_FAIL")
        return 1
    print("PHASE23_SYMLEAK_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
