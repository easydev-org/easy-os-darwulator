// P27.34: QuartzCore remaining initializers / methods.

import Foundation
import CoreGraphics
import QuartzCore

public extension CAAnimation { public convenience init?(coder: NSCoder) { self.init() } }
public extension CAConstraint { public convenience init?(coder: NSCoder) { self.init() } }
public extension CADisplayLink { public func add(to runloop: RunLoop, forMode mode: RunLoop.Mode) { } }
public extension CADisplayLink { public func remove(from runloop: RunLoop, forMode mode: RunLoop.Mode) { } }
public extension CAEDRMetadata { public convenience init?(coder: NSCoder) { self.init() } }
public extension CAEmitterCell { public convenience init?(coder: NSCoder) { self.init() } }
public extension CALayer { public convenience init?(coder: NSCoder) { self.init() } }
public extension CAMediaTimingFunction { public convenience init?(coder: NSCoder) { self.init(name: .linear) } }
public extension CARemoteLayerClient { public convenience init(serverPort port: mach_port_t) { self.init() } }
public extension CARenderer { public convenience init(MTLTexture tex: AnyObject, options dict: [AnyHashable : Any]? = nil) { self.init() } }
public extension CARenderer { public convenience init(mtlTexture tex: AnyObject, options dict: [AnyHashable : Any]? = nil) { self.init() } }
public extension CAValueFunction { public convenience init?(coder: NSCoder) { self.init() } }
