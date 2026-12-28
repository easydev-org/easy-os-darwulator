// P28.2: ObjC-visible entry points for AppKit classes used by mixed ObjC/C++
// clients. Declared in extensions so the class vtable layout is unchanged
// (prebuilt UI test Mach-Os call AppKit methods by vtable slot).
import Foundation
import CoreGraphics

extension NSApplication {
    @objc(sharedApplication) class func sharedApplicationObjC() -> NSApplication {
        return NSApplication.sharedApplication()
    }
    @objc(activationPolicy) func activationPolicyObjC() -> Int {
        // 0 regular, 1 accessory, 2 prohibited (matches the ObjC enum).
        switch activationPolicy() {
        case .regular: return 0
        case .accessory: return 1
        case .prohibited: return 2
        }
    }
    @objc(setActivationPolicy:) func setActivationPolicyObjC(_ p: Int) -> Int32 {
        return setActivationPolicy(p)
    }
    @objc(activateIgnoringOtherApps:) func activateIgnoringOtherAppsObjC(_ flag: Int32) {
        activateIgnoringOtherApps(flag)
    }
    @objc(finishLaunching) func finishLaunchingObjC() {
        finishLaunching()
    }
    @objc(run) func runObjC() {
        run()
    }
}

extension NSImage {
    @objc(initWithSize:) convenience init(sizeObjC: CGSize) {
        self.init(size: sizeObjC)
    }
    @objc(size) func sizeObjC() -> CGSize { return size }
    @objc(setSize:) func setSizeObjC(_ s: CGSize) { size = s }
    @objc(name) func nameObjC2() -> NSString? {
        if let n = name() { return NSString(utf8String: n) }
        return nil
    }
    @objc(initWithCGImage:size:) convenience init(cgImageObjC: CGImage, sizeObjC: CGSize) {
        self.init(cgImage: cgImageObjC)
        self.size = sizeObjC
    }
}

extension NSImageRep {
    @objc(pixelsWide) func dwPixelsWide() -> Int { return pixelsWide }
    @objc(pixelsHigh) func dwPixelsHigh() -> Int { return pixelsHigh }
    @objc(setPixelsWide:) func dwSetPixelsWide(_ v: Int) { pixelsWide = v }
    @objc(setPixelsHigh:) func dwSetPixelsHigh(_ v: Int) { pixelsHigh = v }
    @objc(bitsPerSample) func dwBitsPerSample() -> Int { return bitsPerSample }
    @objc(samplesPerPixel) func dwSamplesPerPixel() -> Int { return samplesPerPixel }
    @objc(hasAlpha) func dwHasAlpha() -> Bool { return hasAlpha }
    @objc(isPlanar) func dwIsPlanar() -> Bool { return isPlanar }
    @objc(bytesPerRow) func dwBytesPerRow() -> Int { return bytesPerRow }
    @objc(colorSpaceName) func dwColorSpaceName() -> NSString { return NSString(utf8String: colorSpaceName) }
}

extension NSBitmapImageRep {
    @objc(initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:)
    convenience init(planesObjC: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?, pixelsWide width: Int, pixelsHigh height: Int, bitsPerSample bps: Int, samplesPerPixel spp: Int, hasAlpha: Bool, isPlanar: Bool, colorSpaceName: NSString, bytesPerRow rowBytes: Int, bitsPerPixel bpp: Int) {
        var arr: [UnsafeMutablePointer<UInt8>?] = []
        if let p = planesObjC { for i in 0..<4 { arr.append(p[i]) } }
        self.init(bitmapDataPlanes: arr.isEmpty ? nil : arr, pixelsWide: width, pixelsHigh: height, bitsPerSample: bps, samplesPerPixel: spp, hasAlpha: hasAlpha, isPlanar: isPlanar, colorSpaceName: colorSpaceName as String, bytesPerRow: rowBytes, bitsPerPixel: bpp)
    }
    @objc(representationUsingType:properties:) func representationUsingTypeObjC(_ type: UInt, properties: NSDictionary?) -> NSData? {
        guard let d = representation(using: Int(type), properties: [:]) else { return nil }
        return NSData(bytes: d.bytes, count: d.count)
    }
}
