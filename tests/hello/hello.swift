// Phase 0 sample: a pure-Swift x86_64 Mach-O with no Swift stdlib dependency
// (compiled with -parse-as-library -parse-stdlib -nostdimport), importing only
// one symbol from our Rust libSystem.
@_silgen_name("dw_print_hello")
func dw_print_hello()

@_cdecl("main")
public func entry() -> Builtin.Int32 {
    dw_print_hello()
    return Builtin.zeroInitializer()
}
