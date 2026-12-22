@_exported import ObjectiveCClang

public typealias ObjCBool = ObjectiveCClang.ObjCBool

@inlinable public func _convertBoolToObjCBool(_ b: Bool) -> ObjCBool {
    return ObjCBool(value: b)
}

@inlinable public func _convertObjCBoolToBool(_ b: ObjCBool) -> Bool {
    return b.value
}
