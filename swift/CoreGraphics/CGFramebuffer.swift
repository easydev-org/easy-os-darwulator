
// =====================================================================
// CGFramebuffer — present a CGContext (SwiftUI/AppKit window snapshot) to a
// Linux framebuffer device (/dev/fb0 on easyos or a regular file on the host).
// =====================================================================

@_silgen_name("dw_fb_open")
func _dwFbOpen(_ path: UnsafePointer<CChar>?, _ w: UnsafeMutablePointer<Int32>?, _ h: UnsafeMutablePointer<Int32>?,
               _ line: UnsafeMutablePointer<Int32>?, _ bpp: UnsafeMutablePointer<Int32>?) -> Int32
@_silgen_name("dw_fb_pwrite")
func _dwFbPwrite(_ fd: Int32, _ buf: UnsafePointer<UInt8>?, _ len: Int, _ off: Int64) -> Int64
@_silgen_name("dw_fb_pread")
func _dwFbPread(_ fd: Int32, _ buf: UnsafeMutablePointer<UInt8>?, _ len: Int, _ off: Int64) -> Int64
@_silgen_name("dw_fb_close")
func _dwFbClose(_ fd: Int32) -> Int32

public final class CGFramebuffer {
    public let fd: Int32
    public let width: Int
    public let height: Int
    public let lineLength: Int
    public let bitsPerPixel: Int
    public var path: String
    /// When true, `present`/`presentPixels` only draw into the offscreen back
    /// buffer; call `swap()` to blit the dirty region to the device.
    public var doubleBuffered: Bool = false
    /// Offscreen back buffer (device pixel format, `lineLength * height` bytes).
    public private(set) var backBuffer: [UInt8] = []
    /// Dirty region accumulated since the last swap (x, y, w, h).
    public private(set) var dirtyX: Int = 0
    public private(set) var dirtyY: Int = 0
    public private(set) var dirtyW: Int = 0
    public private(set) var dirtyH: Int = 0
    /// Number of bytes written to the device by the last swap (dirty rect).
    public private(set) var lastSwapBytes: Int = 0
    public private(set) var swapCount: Int = 0

    public init?(path: String) {
        var w: Int32 = 0, h: Int32 = 0, line: Int32 = 0, bpp: Int32 = 32
        let pfd: Int32 = path.withCString { cs in
            _dwFbOpen(cs, &w, &h, &line, &bpp)
        }
        if pfd < 0 { return nil }
        self.fd = pfd
        self.width = Int(w)
        self.height = Int(h)
        self.lineLength = Int(line)
        self.bitsPerPixel = Int(bpp)
        self.path = path
        self.backBuffer = [UInt8](repeating: 0, count: max(0, Int(line) * Int(h)))
    }

    deinit { _ = _dwFbClose(fd) }

    /// Mark a rectangle as dirty in the back buffer.
    private func markDirty(_ x: Int, _ y: Int, _ w: Int, _ h: Int) {
        if w <= 0 || h <= 0 { return }
        if dirtyW == 0 || dirtyH == 0 {
            dirtyX = x; dirtyY = y; dirtyW = w; dirtyH = h
        } else {
            let x0 = min(dirtyX, x), y0 = min(dirtyY, y)
            let x1 = max(dirtyX + dirtyW, x + w), y1 = max(dirtyY + dirtyH, y + h)
            dirtyX = x0; dirtyY = y0; dirtyW = x1 - x0; dirtyH = y1 - y0
        }
    }

    /// Blit the dirty region of the back buffer to the device (swap).
    @discardableResult
    public func swap() -> Bool {
        if dirtyW <= 0 || dirtyH <= 0 { return true }
        let bppBytes = max(1, bitsPerPixel / 8)
        var ok = true
        var written = 0
        var yy = dirtyY
        while yy < dirtyY + dirtyH {
            if yy < 0 || yy >= height { yy += 1; continue }
            let rowStart = yy * lineLength + dirtyX * bppBytes
            let rowLen = dirtyW * bppBytes
            if rowStart < 0 || rowStart + rowLen > backBuffer.count { yy += 1; continue }
            let n = backBuffer.withUnsafeBufferPointer { buf in
                _dwFbPwrite(fd, buf.baseAddress! + rowStart, rowLen, Int64(rowStart))
            }
            if n != Int64(rowLen) { ok = false } else { written += rowLen }
            yy += 1
        }
        lastSwapBytes = written
        dirtyW = 0; dirtyH = 0; dirtyX = 0; dirtyY = 0
        swapCount += 1
        return ok
    }

    /// Blit a CGContext's rasterized pixels to the framebuffer. The context
    /// is clipped (or scaled 1:1) to the framebuffer size. `flipY` flips the
    /// rows for framebuffers whose origin is top-left (CGContext's is
    /// bottom-left); Linux fbdev expects top-left, so pass `true`.
    @discardableResult
    public func present(_ ctx: CGContext, flipY: Bool = true, x: Int = 0, y: Int = 0) -> Bool {
        let raster = _CGRaster(width: ctx.width, height: ctx.height)
        raster.render(ops: ctx.ops)
        return presentPixels(raster.pixels, srcWidth: raster.width, srcHeight: raster.height, flipY: flipY, x: x, y: y)
    }

    /// Blit an RGBA8 buffer (row-major, top-left origin unless flipY).
    @discardableResult
    public func presentPixels(_ rgba: [UInt8], srcWidth: Int, srcHeight: Int, flipY: Bool = true, x: Int = 0, y: Int = 0) -> Bool {
        let bppBytes = max(1, bitsPerPixel / 8)
        let outW = min(width - x, srcWidth)
        let outH = min(height - y, srcHeight)
        if outW <= 0 || outH <= 0 || x < 0 || y < 0 { return false }
        // Composite the source rows into the back buffer.
        var yy = 0
        while yy < outH {
            let srcRow = flipY ? (srcHeight - 1 - yy) : yy
            let srcBase = (srcRow * srcWidth) * 4
            let dstRow = y + yy
            var xx = 0
            while xx < outW {
                let i = srcBase + xx * 4
                let r = rgba[i], g = rgba[i + 1], b = rgba[i + 2], a = rgba[i + 3]
                // Composite over opaque black (the framebuffer has no alpha).
                let ar = UInt8((Int(r) * Int(a) + 127) / 255)
                let ag = UInt8((Int(g) * Int(a) + 127) / 255)
                let ab = UInt8((Int(b) * Int(a) + 127) / 255)
                let o = dstRow * lineLength + (x + xx) * bppBytes
                if o + bppBytes <= backBuffer.count {
                    if bppBytes >= 4 {
                        backBuffer[o] = ab; backBuffer[o + 1] = ag; backBuffer[o + 2] = ar; backBuffer[o + 3] = 0xFF
                    } else if bppBytes == 3 {
                        backBuffer[o] = ab; backBuffer[o + 1] = ag; backBuffer[o + 2] = ar
                    } else if bppBytes == 2 {
                        let v = (UInt16(ar >> 3) << 11) | (UInt16(ag >> 2) << 5) | UInt16(ab >> 3)
                        backBuffer[o] = UInt8(v & 0xFF); backBuffer[o + 1] = UInt8(v >> 8)
                    }
                }
                xx += 1
            }
            yy += 1
        }
        markDirty(x, y, outW, outH)
        if doubleBuffered { return true }
        return swap()
    }

    /// Read back one pixel (for verification).
    public func readPixel(x: Int, y: Int) -> (r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        if x < 0 || y < 0 || x >= width || y >= height { return (0, 0, 0, 0) }
        let bppBytes = max(1, bitsPerPixel / 8)
        var buf = [UInt8](repeating: 0, count: bppBytes)
        let off = Int64(y * lineLength + x * bppBytes)
        let n = _dwFbPread(fd, &buf, bppBytes, off)
        if n < bppBytes { return (0, 0, 0, 0) }
        if bppBytes >= 4 { return (buf[2], buf[1], buf[0], buf[3]) }
        if bppBytes == 3 { return (buf[2], buf[1], buf[0], 255) }
        return (0, 0, 0, 255)
    }

    /// Read a row back (RGBA8) for hashing/verification.
    public func readRow(y: Int, count: Int? = nil) -> [UInt8] {
        let n = count ?? width
        let bppBytes = max(1, bitsPerPixel / 8)
        var raw = [UInt8](repeating: 0, count: n * bppBytes)
        let off = Int64(y * lineLength)
        let got = _dwFbPread(fd, &raw, n * bppBytes, off)
        if got <= 0 { return [] }
        var out = [UInt8](repeating: 0, count: n * 4)
        var i = 0
        while i < n {
            let o = i * bppBytes
            if bppBytes >= 4 {
                out[i * 4] = raw[o + 2]; out[i * 4 + 1] = raw[o + 1]; out[i * 4 + 2] = raw[o]; out[i * 4 + 3] = raw[o + 3]
            } else if bppBytes == 3 {
                out[i * 4] = raw[o + 2]; out[i * 4 + 1] = raw[o + 1]; out[i * 4 + 2] = raw[o]; out[i * 4 + 3] = 255
            }
            i += 1
        }
        return out
    }
}
