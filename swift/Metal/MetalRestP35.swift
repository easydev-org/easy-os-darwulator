// P27.28: Metal remaining surface members (signature-aware).

import Foundation
import CoreGraphics

public extension MTLTexture {
    var iosurface: IOSurfaceRef? { fatalError() }
}
