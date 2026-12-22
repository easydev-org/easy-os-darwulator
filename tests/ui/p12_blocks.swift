import Foundation

@objc(BlockTarget)
class BlockTarget: NSObject {
    @objc dynamic func value() -> Int { return 1 }
}

@_silgen_name("dw_objc_msg0")
func dw_objc_msg0(_ obj: UnsafeRawPointer?, _ sel: UnsafePointer<CChar>?) -> UnsafeRawPointer?

func mkSel(_ s: String) -> UnsafeMutablePointer<CChar> {
    let p = UnsafeMutablePointer<CChar>.allocate(capacity: s.utf8.count + 1)
    for (i, b) in Array(s.utf8).enumerated() { p[i] = CChar(bitPattern: b) }
    p[s.utf8.count] = 0
    return p
}

// Raw pointer to a C function with the block invoke ABI (block, self, _cmd).
@_silgen_name("dw_block_invoke_777")
func dwBlockInvoke777(_ blk: UnsafeMutableRawPointer?, _ selfObj: UnsafeMutableRawPointer?, _ cmd: UnsafeMutableRawPointer?) -> Int

@main
struct BlockTest {
    static func main() {
        // Block literal layout: isa | flags | reserved | invoke | descriptor.
        let fakeBlock = UnsafeMutablePointer<UInt64>.allocate(capacity: 5)
        fakeBlock[0] = 0; fakeBlock[1] = 0; fakeBlock[2] = 0
        fakeBlock[3] = 0; fakeBlock[4] = 0
        // Function pointer: declare the symbol address via a C trampoline we
        // can take the address of by casting the function value.
        let invokePtr = unsafeBitCast(dwBlockInvoke777 as @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int, to: UnsafeRawPointer.self)
        fakeBlock[2] = UInt64(UInt(bitPattern: invokePtr))
        let blockPtr = UnsafeRawPointer(fakeBlock)
        let imp = imp_implementationWithBlock(blockPtr)
        print("imp=\(imp != nil) blockRoundtrip=\(imp_getBlock(imp) == blockPtr)")
        typealias ImpFn = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?) -> Int
        let fn = unsafeBitCast(imp!, to: ImpFn.self)
        let direct = fn(UnsafeRawPointer(bitPattern: 0x1234), UnsafeRawPointer(bitPattern: 0x5678))
        print("trampoline=\(direct)")
        let t = BlockTarget()!
        let cls = object_getClass(t)
        let sel = mkSel("value")
        let rawObj = Unmanaged.passUnretained(t).toOpaque()
        let before = Int(bitPattern: dw_objc_msg0(rawObj, sel))
        let old = class_replaceMethod(cls, sel, imp, "q16@0:8")
        print("replaced=\(old != nil)")
        let r = Int(bitPattern: dw_objc_msg0(rawObj, sel))
        print("block_result=\(r) before=\(before)")
        let removed = imp_removeBlock(imp)
        print("removed=\(removed) after=\(imp_getBlock(imp) == nil)")
        if let old = old { _ = class_replaceMethod(cls, sel, old, "q16@0:8") }
        let restored = Int(bitPattern: dw_objc_msg0(rawObj, sel))
        print("restored=\(restored)")
        print("P12_BLOCKS_DONE")
    }
}
