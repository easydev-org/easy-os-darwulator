// P27.29: NSLayoutDimension / NSLayoutAnchor multiplier constraint methods.

import Foundation
import CoreGraphics

public extension NSLayoutDimension {
    func constraint(equalTo anchor: NSLayoutDimension, multiplier m: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .equal, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: 0)
    }
    func constraint(greaterThanOrEqualTo anchor: NSLayoutDimension, multiplier m: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: 0)
    }
    func constraint(greaterThanOrEqualTo anchor: NSLayoutDimension, multiplier m: CGFloat, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .greaterThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: c)
    }
    func constraint(lessThanOrEqualTo anchor: NSLayoutDimension, multiplier m: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: 0)
    }
    func constraint(lessThanOrEqualTo anchor: NSLayoutDimension, multiplier m: CGFloat, constant c: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view as Any, attribute: attribute, relatedBy: .lessThanOrEqual, toItem: anchor.view, attribute: anchor.attribute, multiplier: m, constant: c)
    }
}
