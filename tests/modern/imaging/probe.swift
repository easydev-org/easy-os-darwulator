// P2.1 imaging gate (CoreGraphics side): CGContext fills -> makeImage ->
// RGBA rasterization, CGImage draw into a second context, CGImage from raw
// RGBA pixels.  The ImageIO C surface (PNG/JPEG/GIF/WebP decode + PNG encode)
// is covered by imageio.macho in the same run.sh.
import Foundation
import CoreGraphics

@main
struct ImagingProbe {
    static func main() {
        let w = 8, h = 6
        let ctx = CGContext(width: w, height: h)
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 4, height: 6))
        ctx.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        ctx.fill(CGRect(x: 4, y: 0, width: 4, height: 6))
        let img = ctx.makeImage()!
        let buf = ctx._rasterBuffer()
        let ro = (w - 1) * 4
        print("ctx=w=\(img.width) h=\(img.height) bytes=\(buf.count) left=\(buf[0]),\(buf[1]),\(buf[2]),\(buf[3]) right=\(buf[ro]),\(buf[ro+1]),\(buf[ro+2]),\(buf[ro+3])")

        // draw the image into a second context (pixel copy path)
        let dst = CGContext(width: w, height: h)
        dst.draw(img, in: CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)))
        let db = dst._rasterBuffer()
        print("draw=left=\(db[0]),\(db[1]),\(db[2]),\(db[3]) right=\(db[ro]),\(db[ro+1]),\(db[ro+2]),\(db[ro+3])")

        // image built from raw RGBA pixels (green block)
        var px = [UInt8](repeating: 0, count: 2 * 2 * 4)
        for i in 0..<4 { px[i * 4] = 0; px[i * 4 + 1] = 255; px[i * 4 + 2] = 0; px[i * 4 + 3] = 255 }
        let raw = CGImage(width: 2, height: 2, rgba: px, label: "green")
        let c3 = CGContext(width: 2, height: 2)
        c3.draw(raw, in: CGRect(x: 0, y: 0, width: 2, height: 2))
        let b3 = c3._rasterBuffer()
        print("raw=w=\(raw.width) h=\(raw.height) px=\(b3[0]),\(b3[1]),\(b3[2]),\(b3[3])")
        print("IMAGING_PROBE_DONE")
    }
}
