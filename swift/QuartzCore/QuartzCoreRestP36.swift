// P27.28: QuartzCore remaining surface members (signature-aware).

import Foundation
import CoreGraphics
import QuartzCore

public extension CALayer {
    func setNeedsDisplay(_ r: CGRect) { fatalError() }
}
