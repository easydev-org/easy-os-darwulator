// P40: Apple-ABI extension symbols on CoreGraphics/AppKit types (Apple's
// clients bind Foundation/AppKit-module extensions of CG structs).
extension CGRect {
    public func fill(using operation: NSCompositingOperation) { _ = operation }
}

// Apple-SDK clients spell NSCompositingOperation in the ObjC module (So22).
@_silgen_name("$sSo6CGRectV6AppKitE4fill5usingySo22NSCompositingOperationV_tF")
public func _dwCGRectFill(_ rect: CGRect, _ op: NSCompositingOperation) { _ = (rect, op) }

// NSImage(imageLiteralResourceName:) / NSSound.beep() in AppKit-module spelling
@_silgen_name("$sSo7NSImageC6AppKitE24imageLiteralResourceNameABSS_tcfC")
public func _dwNSImageLiteral(_ name: String) -> NSImage { return NSImage(named: name) ?? NSImage() }
@_silgen_name("$sSo7NSSoundC6AppKitE4beepyyFZ")
public func _dwNSSoundBeep() {}
