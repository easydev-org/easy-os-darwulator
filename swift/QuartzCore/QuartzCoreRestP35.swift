// P27.28: QuartzCore remaining surface members (signature-aware).

import Foundation
import CoreGraphics
import QuartzCore

public typealias mach_port_t = UInt32
public typealias CGLContextObj = OpaquePointer
public typealias CGLPixelFormatObj = OpaquePointer
public struct CVTimeStamp { public init() {} }
public typealias MTLTexture = AnyObject
public typealias MTLDevice = AnyObject

public extension CAMetalDrawable {
    var texture: any MTLTexture { fatalError() }
}
public extension CAMetalLayer {
    var preferredDevice: (any MTLDevice)? { fatalError() }
}
public extension CAOpenGLLayer {
    func canDraw(inCGLContext ctx: CGLContextObj, pixelFormat pf: CGLPixelFormatObj, forLayerTime t: CFTimeInterval, displayTime ts: UnsafePointer<CVTimeStamp>?) -> Bool { fatalError() }
}
public extension CAOpenGLLayer {
    func copyCGLContext(forPixelFormat pf: CGLPixelFormatObj) -> CGLContextObj { fatalError() }
}
public extension CAOpenGLLayer {
    func copyCGLPixelFormat(forDisplayMask mask: UInt32) -> CGLPixelFormatObj { fatalError() }
}
public extension CAOpenGLLayer {
    func draw(inCGLContext ctx: CGLContextObj, pixelFormat pf: CGLPixelFormatObj, forLayerTime t: CFTimeInterval, displayTime ts: UnsafePointer<CVTimeStamp>?) { fatalError() }
}
public extension CAOpenGLLayer {
    func releaseCGLContext(_ ctx: CGLContextObj) { fatalError() }
}
public extension CAOpenGLLayer {
    func releaseCGLPixelFormat(_ pf: CGLPixelFormatObj) { fatalError() }
}
public extension CARemoteLayerServer {
    var serverPort: mach_port_t { fatalError() }
}
public extension CARenderer {
    func beginFrame(atTime t: CFTimeInterval, timeStamp ts: UnsafeMutablePointer<CVTimeStamp>?) { fatalError() }
}
public extension CARenderer {
    func setDestination(_ tex: any MTLTexture) { fatalError() }
}
