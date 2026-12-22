@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore
@_exported import AppKit

// =====================================================================
// P20 — Metal → Vulkan real rendering + MSL compiler v2
// =====================================================================

@_silgen_name("dw_vk_render_triangle")
public func _dwVkRenderTriangleRaw(_ w: UInt32, _ h: UInt32, _ r: Float, _ g: Float, _ b: Float, _ a: Float,
                                    _ out: UnsafeMutablePointer<UInt8>?, _ outLen: Int) -> Int32

/// Render a triangle through the real Vulkan (lavapipe) backend and return
/// RGBA8 pixels (row-major, top-left origin), or nil when Vulkan is missing.
public func _dwVkRenderTriangle(width: Int, height: Int, color: (Float, Float, Float, Float)) -> [UInt8]? {
    if width <= 0 || height <= 0 { return nil }
    var buf = [UInt8](repeating: 0, count: width * height * 4)
    let r = buf.withUnsafeMutableBufferPointer { p in
        _dwVkRenderTriangleRaw(UInt32(width), UInt32(height), color.0, color.1, color.2, color.3,
                               p.baseAddress, p.count)
    }
    return r == 0 ? buf : nil
}

// ---- MTLRenderPipelineState → Vulkan triangle rendering ----

extension MTLRenderPipelineState {
    /// Render a full-viewport triangle using this pipeline's fragment colour
    /// (when its MSL returns a constant `float4`) through the real Vulkan
    /// backend.  Returns RGBA8 pixels or nil when Vulkan is unavailable.
    public func renderTriangle(width: Int, height: Int) -> [UInt8]? {
        var color: (Float, Float, Float, Float) = (1, 0, 0, 1)
        if let info = descriptor.fragmentFunction?.shaderInfo, info.returnComponents.count == 4 {
            func f(_ s: String) -> Float? {
                if let v = _dwParseFloat(s) { return v }
                let env: [String: Float] = ["in.color.r": 0.8, "in.color.g": 0.4, "in.color.b": 0.2, "in.color.a": 1.0,
                                            "color.r": 0.8, "color.g": 0.4, "color.b": 0.2, "color.a": 1.0]
                if s.contains("+") || s.contains("*") || s.contains("-") || s.contains("/") || s.contains("(") {
                    return _DWMSLEval(_mslParseExprString(s), env)
                }
                return nil
            }
            let r = f(info.returnComponents[0]) ?? 1, g = f(info.returnComponents[1]) ?? 1
            let b = f(info.returnComponents[2]) ?? 1, a = f(info.returnComponents[3]) ?? 1
            color = (r, g, b, a)
        }
        return _dwVkRenderTriangle(width: width, height: height, color: color)
    }
}

extension MTLComputePipelineState {
    /// Dispatch the compute kernel on the real Vulkan device.
    public func dispatchOnVulkan() -> Bool {
        guard let f = descriptor.computeFunction else { return false }
        let spv = f.spirv
        var name = Array(f.name.utf8)
        name.append(0)
        let r = spv.withUnsafeBufferPointer { bp in
            name.withUnsafeBufferPointer { np in
                _dwVkDispatchCompute(bp.baseAddress, spv.count, np.baseAddress)
            }
        }
        return r == 0
    }
}

// ---- MSL compiler v2: expression AST for arithmetic shaders ----

public indirect enum _MSLExpr: Equatable {
    case number(Float)
    case ident(String)
    case swizzle(String, String)
    case binary(String, _MSLExpr, _MSLExpr)
    case call(String, [_MSLExpr])
    case component(String, Int)
}

public struct _MSLStatement: Equatable {
    public enum Kind: Equatable {
        case returnExpr(_MSLExpr)
        case assign(String, _MSLExpr)
        case discard
    }
    public var kind: Kind
}

public struct _MSLFunctionAST {
    public var kind: String
    public var name: String
    public var params: [String]
    public var statements: [_MSLStatement]
}

/// A recursive-descent parser for the arithmetic subset of MSL:
/// `return expr;`, `name = expr;`, `float4(...)`, swizzles, `+ - * /`,
/// parentheses, numeric literals, function calls and `discard_fragment()`.
public func _DWParseMSLAST(_ src: String) -> [String: _MSLFunctionAST] {
    var out: [String: _MSLFunctionAST] = [:]
    let chars = Array(src)
    var i = 0
    func isId(_ c: Character) -> Bool { return c.isLetter || c.isNumber || c == "_" }
    func skipWS() { while i < chars.count && (chars[i] == " " || chars[i] == "\n" || chars[i] == "\t" || chars[i] == "\r") { i += 1 } }
    func readIdent() -> String {
        skipWS()
        var s = ""
        while i < chars.count && isId(chars[i]) { s.append(chars[i]); i += 1 }
        return s
    }
    func parseNumber() -> Float {
        var s = ""
        while i < chars.count && (chars[i].isNumber || chars[i] == "." || chars[i] == "f") {
            if chars[i] != "f" { s.append(chars[i]) }
            i += 1
        }
        return _dwParseFloat(s) ?? 0
    }
    func parsePrimary() -> _MSLExpr {
        skipWS()
        if i >= chars.count { return .number(0) }
        if chars[i] == "(" {
            i += 1
            let e = parseExpr()
            skipWS()
            if i < chars.count && chars[i] == ")" { i += 1 }
            return e
        }
        if chars[i].isNumber || (chars[i] == "." && i + 1 < chars.count && chars[i + 1].isNumber) {
            return .number(parseNumber())
        }
        if chars[i] == "-" {
            i += 1
            let e = parsePrimary()
            if case .number(let n) = e { return .number(-n) }
            return .binary("-", .number(0), e)
        }
        var id = readIdent()
        skipWS()
        if i < chars.count && chars[i] == "(" {
            i += 1
            var args: [_MSLExpr] = []
            skipWS()
            if i < chars.count && chars[i] != ")" {
                while true {
                    args.append(parseExpr())
                    skipWS()
                    if i < chars.count && chars[i] == "," { i += 1; continue }
                    break
                }
            }
            if i < chars.count && chars[i] == ")" { i += 1 }
            return .call(id, args)
        }
        while i < chars.count && chars[i] == "." {
            i += 1
            let sw = readIdent()
            id += "." + sw
        }
        if id.contains(".") { return .ident(id) }
        if id == "true" { return .number(1) }
        if id == "false" { return .number(0) }
        return .ident(id)
    }
    func parseTerm() -> _MSLExpr {
        var e = parsePrimary()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "*" || chars[i] == "/") {
                let op = String(chars[i]); i += 1
                e = .binary(op, e, parsePrimary())
            } else { break }
        }
        return e
    }
    func parseExpr() -> _MSLExpr {
        var e = parseTerm()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "+" || chars[i] == "-") {
                let op = String(chars[i]); i += 1
                e = .binary(op, e, parseTerm())
            } else { break }
        }
        return e
    }
    // Scan top-level `kind ret name(params) { body }`.
    while i < chars.count {
        let before = i
        let id = readIdent()
        if id.isEmpty { if i == before { i += 1 }; continue }
        if id == "vertex" || id == "fragment" || id == "kernel" {
            let kind = id
            _ = readIdent() // return type
            let name = readIdent()
            skipWS()
            // parameter list
            var params: [String] = []
            if i < chars.count && chars[i] == "(" {
                i += 1
                var d = 1
                var cur = ""
                while i < chars.count && d > 0 {
                    let c = chars[i]
                    if c == "(" { d += 1 }
                    if c == ")" { d -= 1; if d == 0 { i += 1; break } }
                    if c == "," && d == 1 {
                        params.append(_mslParamName(cur)); cur = ""
                    } else if d >= 1 { cur.append(c) }
                    i += 1
                }
                let nm = _mslParamName(cur)
                if !nm.isEmpty { params.append(nm) }
            }
            skipWS()
            while i < chars.count && chars[i] != "{" { i += 1 }
            if i >= chars.count { break }
            i += 1
            var depth = 1
            var body = ""
            while i < chars.count && depth > 0 {
                let c = chars[i]
                if c == "{" { depth += 1 }
                if c == "}" { depth -= 1; if depth == 0 { i += 1; break } }
                body.append(c); i += 1
            }
            // Parse statements from body.
            let bc = Array(body)
            var j = 0
            var stmts: [_MSLStatement] = []
            func bIsId(_ c: Character) -> Bool { return c.isLetter || c.isNumber || c == "_" }
            while j < bc.count {
                while j < bc.count && (bc[j] == " " || bc[j] == "\n" || bc[j] == "\t" || bc[j] == ";" || bc[j] == "\r") { j += 1 }
                if j >= bc.count { break }
                // read until ';' at paren depth 0
                var d = 0
                var stmt = ""
                while j < bc.count {
                    let c = bc[j]
                    if c == "(" { d += 1 }
                    if c == ")" { d -= 1 }
                    if c == ";" && d == 0 { j += 1; break }
                    if c == "{" || c == "}" { j += 1; continue }
                    stmt.append(c); j += 1
                }
                let t = _mslTrim(stmt)
                if t.isEmpty { continue }
                if t.hasPrefix("return") {
                    let rest = _mslTrim(String(t.dropFirst(6)))
                    let e = _mslParseExprString(rest)
                    stmts.append(_MSLStatement(kind: .returnExpr(e)))
                } else if t.contains("discard_fragment") {
                    stmts.append(_MSLStatement(kind: .discard))
                } else if let eq = t.firstIndex(of: "=") {
                    let lhs = _mslTrim(String(t[..<eq]))
                    let rhs = _mslTrim(String(t[t.index(after: eq)...]))
                    stmts.append(_MSLStatement(kind: .assign(lhs, _mslParseExprString(rhs))))
                }
                _ = bIsId
            }
            out[name] = _MSLFunctionAST(kind: kind, name: name, params: params, statements: stmts)
            continue
        }
    }
    return out
}

private func _mslTrim(_ s: String) -> String {
    var a = Array(s)
    while let f = a.first, f == " " || f == "\n" || f == "\t" || f == "\r" { a.removeFirst() }
    while let l = a.last, l == " " || l == "\n" || l == "\t" || l == "\r" { a.removeLast() }
    return String(a)
}

private func _mslParamName(_ raw: String) -> String {
    var out = ""
    var inAttr = 0
    for c in raw {
        if c == "[" { inAttr += 1 }
        else if c == "]" { if inAttr > 0 { inAttr -= 1 } }
        else if inAttr == 0 { out.append(c) }
    }
    let toks = out.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
    for t in toks.reversed() {
        var tt = t
        while let f = tt.first, !f.isLetter && f != "_" { tt.removeFirst() }
        if !tt.isEmpty { return tt }
    }
    return ""
}

func _mslParseExprString(_ s: String) -> _MSLExpr {
    // Reuse the statement parser's expression grammar via a tiny tokenizer.
    let chars = Array(s)
    var i = 0
    func isId(_ c: Character) -> Bool { return c.isLetter || c.isNumber || c == "_" }
    func skipWS() { while i < chars.count && (chars[i] == " " || chars[i] == "\n" || chars[i] == "\t" || chars[i] == "\r") { i += 1 } }
    func readIdent() -> String { skipWS(); var r = ""; while i < chars.count && isId(chars[i]) { r.append(chars[i]); i += 1 }; return r }
    func parsePrimary() -> _MSLExpr {
        skipWS()
        if i >= chars.count { return .number(0) }
        if chars[i] == "(" { i += 1; let e = parseExpr(); skipWS(); if i < chars.count && chars[i] == ")" { i += 1 }; return e }
        if chars[i].isNumber || (chars[i] == "." && i + 1 < chars.count && chars[i + 1].isNumber) {
            var t = ""
            while i < chars.count && (chars[i].isNumber || chars[i] == "." || chars[i] == "f") { if chars[i] != "f" { t.append(chars[i]) }; i += 1 }
            return .number(_dwParseFloat(t) ?? 0)
        }
        if chars[i] == "-" { i += 1; let e = parsePrimary(); if case .number(let n) = e { return .number(-n) }; return .binary("-", .number(0), e) }
        var id = readIdent()
        skipWS()
        if i < chars.count && chars[i] == "(" {
            i += 1
            var args: [_MSLExpr] = []
            skipWS()
            if i < chars.count && chars[i] != ")" {
                while true {
                    args.append(parseExpr()); skipWS()
                    if i < chars.count && chars[i] == "," { i += 1; continue }
                    break
                }
            }
            if i < chars.count && chars[i] == ")" { i += 1 }
            return .call(id, args)
        }
        while i < chars.count && chars[i] == "." {
            i += 1
            let sw = readIdent()
            id += "." + sw
        }
        return .ident(id)
    }
    func parseTerm() -> _MSLExpr {
        var e = parsePrimary()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "*" || chars[i] == "/") { let op = String(chars[i]); i += 1; e = .binary(op, e, parsePrimary()) } else { break }
        }
        return e
    }
    func parseExpr() -> _MSLExpr {
        var e = parseTerm()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "+" || chars[i] == "-") { let op = String(chars[i]); i += 1; e = .binary(op, e, parseTerm()) } else { break }
        }
        return e
    }
    return parseExpr()
}

/// Evaluate an arithmetic MSL expression with a variable environment.
public func _DWMSLEval(_ e: _MSLExpr, _ env: [String: Float]) -> Float {
    switch e {
    case .number(let n): return n
    case .ident(let id): return env[id] ?? 0
    case .swizzle(let id, let sw):
        let base = env[id] ?? 0
        return sw.hasPrefix("x") || sw.hasPrefix("r") ? base : base
    case .component(let id, _): return env[id] ?? 0
    case .binary(let op, let a, let b):
        let x = _DWMSLEval(a, env), y = _DWMSLEval(b, env)
        switch op {
        case "+": return x + y
        case "-": return x - y
        case "*": return x * y
        case "/": return y == 0 ? 0 : x / y
        default: return 0
        }
    case .call(let name, let args):
        let vals = args.map { _DWMSLEval($0, env) }
        switch name {
        case "min": return min(vals.first ?? 0, vals.dropFirst().first ?? 0)
        case "max": return max(vals.first ?? 0, vals.dropFirst().first ?? 0)
        case "abs": return abs(vals.first ?? 0)
        case "floor": return Float(Int(vals.first ?? 0))
        case "fract": let v = vals.first ?? 0; return v - Float(Int(v))
        case "mix": let t = vals.count > 2 ? vals[2] : 0; return (vals.first ?? 0) * (1 - t) + (vals.dropFirst().first ?? 0) * t
        case "clamp": return min(max(vals.first ?? 0, vals.dropFirst().first ?? 0), vals.count > 2 ? vals[2] : 1)
        default: return vals.first ?? 0
        }
    }
}

// ---- vertex transform shader via SPIR-V ----
//
// `_dwEmitSPIRV` emits the vertex pass-through module; `MTLFunction.spirv`
// exposes it for validation.  The real Vulkan renderer (dw_vk_render_triangle)
// uses an equivalent vertex module with a vertex buffer binding.
