@_exported import Foundation
@_exported import CoreGraphics
@_exported import QuartzCore
@_exported import AppKit

// =====================================================================
// P2.3 — MSL shader interpreter for the software renderer
//
// Interprets the arithmetic subset of MSL vertex/fragment functions:
//   vertex  VOut v(VIn in [[stage_in]], constant U& u [[buffer(0)]])
//   fragment float4 f(VOut in [[stage_in]], constant U& u [[buffer(0)]],
//                     texture2d<float> t [[texture(0)]], sampler s [[sampler(0)]])
// with struct declarations, float/float2/3/4 values, swizzles, arithmetic,
// min/max/clamp/mix/..., texture sampling, uniform buffers ([[buffer(n)]])
// and if/else + discard_fragment().
// =====================================================================

public struct _XVec: Equatable {
    public var c: [Float]
    public init(_ c: [Float]) { self.c = c }
    public static func s(_ x: Float) -> _XVec { return _XVec([x]) }
    public static func v(_ a: Float...) -> _XVec { return _XVec(a) }
    public var x: Float { return c.count > 0 ? c[0] : 0 }
    public var y: Float { return c.count > 1 ? c[1] : 0 }
    public var z: Float { return c.count > 2 ? c[2] : 0 }
    public var w: Float { return c.count > 3 ? c[3] : 0 }
    public var count: Int { return c.count }
    public func swizzle(_ name: String) -> _XVec? {
        let map: [Character: Int] = ["x": 0, "y": 1, "z": 2, "w": 3, "r": 0, "g": 1, "b": 2, "a": 3]
        var out: [Float] = []
        for ch in name {
            guard let idx = map[ch], idx < c.count else { return nil }
            out.append(c[idx])
        }
        return out.isEmpty ? nil : _XVec(out)
    }
}

public indirect enum _XExpr {
    case num(Float)
    case name(String)
    case member(_XExpr, String)
    case call(_XExpr, [_XExpr])
    case bin(String, _XExpr, _XExpr)
    case neg(_XExpr)
}

public indirect enum _XStmt {
    case ret(_XExpr)
    case assign(String, _XExpr, String)   // lhs, rhs, op ("=", "+=", ...)
    case decl(String, _XExpr?)
    case discard
    case ifStmt(_XExpr, [_XStmt], [_XStmt])
}

public struct _XFunc {
    public var params: [String]
    public var body: [_XStmt]
}

// ---- expression/statement parser -------------------------------------------

private struct _XParser {
    let chars: [Character]
    var i: Int = 0
    init(_ s: String) { chars = Array(s) }
    var eof: Bool { return i >= chars.count }
    mutating func skipWS() { while i < chars.count && (chars[i] == " " || chars[i] == "\n" || chars[i] == "\t" || chars[i] == "\r") { i += 1 } }
    static func isIdStart(_ c: Character) -> Bool { return c.isLetter || c == "_" }
    static func isId(_ c: Character) -> Bool { return c.isLetter || c.isNumber || c == "_" }
    mutating func ident() -> String {
        skipWS()
        var s = ""
        if i < chars.count && _XParser.isIdStart(chars[i]) {
            while i < chars.count && _XParser.isId(chars[i]) { s.append(chars[i]); i += 1 }
        }
        return s
    }
    mutating func peek(_ s: String) -> Bool {
        skipWS()
        let cs = Array(s)
        if i + cs.count > chars.count { return false }
        for k in 0..<cs.count where chars[i + k] != cs[k] { return false }
        return true
    }
    mutating func match(_ s: String) -> Bool {
        if peek(s) { i += Array(s).count; return true }
        return false
    }
    mutating func parseNumber() -> Float {
        skipWS()
        var t = ""
        var seenDot = false
        while i < chars.count {
            let c = chars[i]
            if c.isNumber { t.append(c); i += 1 }
            else if c == "." && !seenDot { seenDot = true; t.append(c); i += 1 }
            else if c == "f" || c == "F" { i += 1; break }
            else if c == "e" || c == "E" {
                t.append(c); i += 1
                if i < chars.count && (chars[i] == "+" || chars[i] == "-") { t.append(chars[i]); i += 1 }
            }
            else { break }
        }
        return Float(t) ?? 0
    }
    mutating func parsePrimary() -> _XExpr {
        skipWS()
        if eof { return .num(0) }
        if chars[i] == "(" {
            i += 1
            let e = parseExpr()
            skipWS()
            if i < chars.count && chars[i] == ")" { i += 1 }
            return e
        }
        if chars[i] == "-" { i += 1; return .neg(parsePrimary()) }
        if chars[i] == "+" { i += 1; return parsePrimary() }
        if chars[i] == "!" { i += 1; return .bin("==", parsePrimary(), .num(0)) }
        if chars[i].isNumber || (chars[i] == "." && i + 1 < chars.count && chars[i + 1].isNumber) {
            return .num(parseNumber())
        }
        var e: _XExpr
        if _XParser.isIdStart(chars[i]) {
            let id = ident()
            if id == "true" { e = .num(1) } else if id == "false" { e = .num(0) } else { e = .name(id) }
        } else {
            i += 1
            return .num(0)
        }
        while true {
            skipWS()
            if i < chars.count && chars[i] == "(" {
                i += 1
                var args: [_XExpr] = []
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
                e = .call(e, args)
            } else if i < chars.count && chars[i] == "." {
                // `.member` (swizzle or struct field); skip whitespace after dot
                i += 1
                let m = ident()
                e = .member(e, m)
            } else if i < chars.count && chars[i] == "[" {
                // array subscript: treat as member "[]" unsupported → skip to ]
                var d = 1
                i += 1
                var inner = ""
                while i < chars.count && d > 0 {
                    if chars[i] == "[" { d += 1 }
                    if chars[i] == "]" { d -= 1; if d == 0 { i += 1; break } }
                    inner.append(chars[i]); i += 1
                }
                var ip = _XParser(inner); e = .call(.name("__index"), [e, ip.parseExpr()])
            } else { break }
        }
        return e
    }
    mutating func parseTerm() -> _XExpr {
        var e = parsePrimary()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "*" || chars[i] == "/" || chars[i] == "%") {
                let op = String(chars[i]); i += 1
                e = .bin(op, e, parsePrimary())
            } else { break }
        }
        return e
    }
    mutating func parseAdd() -> _XExpr {
        var e = parseTerm()
        while true {
            skipWS()
            if i < chars.count && (chars[i] == "+" || chars[i] == "-") {
                let op = String(chars[i]); i += 1
                e = .bin(op, e, parseTerm())
            } else { break }
        }
        return e
    }
    mutating func parseExpr() -> _XExpr {
        var e = parseAdd()
        while true {
            skipWS()
            if match("==") { e = .bin("==", e, parseAdd()) }
            else if match("!=") { e = .bin("!=", e, parseAdd()) }
            else if match("<=") { e = .bin("<=", e, parseAdd()) }
            else if match(">=") { e = .bin(">=", e, parseAdd()) }
            else if i < chars.count && chars[i] == "<" { i += 1; e = .bin("<", e, parseAdd()) }
            else if i < chars.count && chars[i] == ">" { i += 1; e = .bin(">", e, parseAdd()) }
            else if match("&&") { e = .bin("&&", e, parseAdd()) }
            else if match("||") { e = .bin("||", e, parseAdd()) }
            else { break }
        }
        // ternary: cond ? a : b
        skipWS()
        if i < chars.count && chars[i] == "?" {
            i += 1
            let a = parseExpr()
            skipWS()
            if i < chars.count && chars[i] == ":" { i += 1 }
            let b = parseExpr()
            return .call(.name("__select"), [e, a, b])
        }
        return e
    }

    static func isTypeName(_ s: String) -> Bool {
        let types: Set<String> = ["float", "float2", "float3", "float4", "half", "half2", "half3", "half4",
                                  "int", "int2", "int3", "int4", "uint", "uint2", "uint3", "uint4",
                                  "bool", "float2x2", "float3x3", "float4x4", "float4x4", "uchar4", "short4"]
        return types.contains(s)
    }

    mutating func parseStatements(structs: Set<String>) -> [_XStmt] {
        var out: [_XStmt] = []
        while true {
            skipWS()
            if eof { break }
            if chars[i] == "}" { break }
            if chars[i] == ";" { i += 1; continue }
            if peek("if") && i + 2 < chars.count && !_XParser.isId(chars[i + 2]) {
                _ = ident()
                skipWS()
                if i < chars.count && chars[i] == "(" {
                    i += 1
                    let cond = parseExpr()
                    skipWS()
                    if i < chars.count && chars[i] == ")" { i += 1 }
                    let thenB = parseBlock(structs: structs)
                    skipWS()
                    var elseB: [_XStmt] = []
                    if peek("else") && i + 4 < chars.count && !_XParser.isId(chars[i + 4]) {
                        _ = ident()
                        elseB = parseBlock(structs: structs)
                    }
                    out.append(.ifStmt(cond, thenB, elseB))
                }
                continue
            }
            if chars[i] == "{" { _ = parseBlock(structs: structs); continue }
            // read a statement until ';' at paren/brace depth 0
            var stmt = ""
            var d = 0
            while i < chars.count {
                let c = chars[i]
                if c == "(" || c == "[" { d += 1 }
                if c == ")" || c == "]" { d -= 1 }
                if c == ";" && d == 0 { i += 1; break }
                if c == "{" && d == 0 {
                    // block without if: skip
                    _ = parseBlock(structs: structs); continue
                }
                stmt.append(c); i += 1
            }
            let t = _xTrim(stmt)
            if t.isEmpty { continue }
            if t.hasPrefix("return") {
                let rest = _xTrim(String(t.dropFirst(6)))
                var rp2 = _XParser(rest); out.append(.ret(rp2.parseExpr()))
                continue
            }
            if t.contains("discard_fragment") { out.append(.discard); continue }
            // find assignment operator at top level
            let tc = Array(t)
            var depth = 0
            var opIdx = -1
            var opLen = 0
            var opStr = "="
            var k = 0
            while k < tc.count {
                let c = tc[k]
                if c == "(" || c == "[" { depth += 1 }
                if c == ")" || c == "]" { depth -= 1 }
                if depth == 0 {
                    if c == "=" && k + 1 < tc.count && tc[k + 1] == "=" { k += 2; continue }
                    if c == "!" || c == "<" || c == ">" { if k + 1 < tc.count && tc[k + 1] == "=" { k += 2; continue } }
                    if c == "=" {
                        if k > 0 && (tc[k - 1] == "+" || tc[k - 1] == "-" || tc[k - 1] == "*" || tc[k - 1] == "/") {
                            opStr = String(tc[k - 1]) + "="; opIdx = k - 1; opLen = 2
                        } else { opStr = "="; opIdx = k; opLen = 1 }
                        break
                    }
                }
                k += 1
            }
            if opIdx >= 0 {
                let lhs = _xTrim(String(tc[0..<opIdx]))
                let rhs = _xTrim(String(tc[(opIdx + opLen)...]))
                var rp = _XParser(rhs); let rhsExpr = rp.parseExpr()
                // declaration? `float4 p = ...` / `VOut o = ...` / `float x`
                let ltoks = lhs.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
                if ltoks.count >= 2 && (_XParser.isTypeName(ltoks[0]) || structs.contains(ltoks[0])) {
                    out.append(.decl(ltoks[ltoks.count - 1], rhsExpr))
                } else {
                    out.append(.assign(lhs, rhsExpr, opStr))
                }
                continue
            }
            // declaration without initializer: `float4 p;`
            let ltoks = t.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
            if ltoks.count >= 2 && (_XParser.isTypeName(ltoks[0]) || structs.contains(ltoks[0])) {
                out.append(.decl(ltoks[ltoks.count - 1], nil))
            }
        }
        return out
    }

    mutating func parseBlock(structs: Set<String>) -> [_XStmt] {
        skipWS()
        if i < chars.count && chars[i] == "{" {
            i += 1
            let body = parseStatements(structs: structs)
            skipWS()
            if i < chars.count && chars[i] == "}" { i += 1 }
            return body
        }
        return parseStatements(structs: structs)
    }
}

/// Parse an MSL function body into statements.
public func _dwParseMSLBody(_ body: String, structs: Set<String>) -> [_XStmt] {
    var p = _XParser(body)
    return p.parseStatements(structs: structs)
}

// ---- interpreter ------------------------------------------------------------

public final class _MSLContext {
    public var env: [String: _XVec] = [:]
    /// buffer parameter name → (struct type name or "", float data)
    public var buffers: [String: (type: String, data: [Float])] = [:]
    /// uniform struct type name → field name → float offset
    public var uniformOffsets: [String: [String: Int]] = [:]
    /// uniform struct type name → ordered fields (for field widths)
    public var uniformFields: [String: [_DWStructField]] = [:]
    /// buffer param name → its struct type name (for field lookup)
    public var bufferTypes: [String: String] = [:]
    public var textures: [String: MTLTexture] = [:]
    public var samplers: [String: MTLSamplerState] = [:]
    public var discard = false
    public init() {}
}

public func _dwUniformLayout(_ fields: [_DWStructField]) -> [String: Int] {
    var offsets: [String: Int] = [:]
    var off = 0
    for f in fields {
        var size = 4, align = 4
        switch f.type {
        case "float2", "int2", "uint2": size = 8; align = 8
        case "float3", "int3", "uint3": size = 16; align = 16
        case "float4", "int4", "uint4": size = 16; align = 16
        case "float4x4": size = 64; align = 16
        default: size = 4; align = 4
        }
        off = (off + align - 1) / align * align
        offsets[f.name] = off
        off += size
    }
    return offsets
}

private func _xBroadcast(_ a: _XVec, _ b: _XVec) -> (Int, _XVec, _XVec) {
    if a.count == b.count { return (a.count, a, b) }
    if a.count == 1 { return (b.count, _XVec([Float](repeating: a.x, count: b.count)), b) }
    if b.count == 1 { return (a.count, a, _XVec([Float](repeating: b.x, count: a.count))) }
    let n = min(a.count, b.count)
    return (n, _XVec(Array(a.c.prefix(n))), _XVec(Array(b.c.prefix(n))))
}

private func _xEval(_ e: _XExpr, _ ctx: _MSLContext) -> _XVec {
    switch e {
    case .num(let n): return _XVec.s(n)
    case .neg(let a):
        let v = _xEval(a, ctx); return _XVec(v.c.map { -$0 })
    case .name(let id):
        if let v = ctx.env[id] { return v }
        if id == "true" { return _XVec.s(1) }
        if id == "false" { return _XVec.s(0) }
        return _XVec.s(0)
    case .member(let base, let m):
        if case .name(let root) = base {
            if let v = ctx.env[root + "." + m] { return v }
            if let buf = ctx.buffers[root] {
                let ty = ctx.bufferTypes[root] ?? ""
                if let offs = ctx.uniformOffsets[ty], let fo = offs[m] {
                    let n = buf.data.count
                    let idx = fo / 4
                    if idx < n {
                        let width = _dwFieldWidth(ty, m, ctx)
                        var out: [Float] = []
                        for k in 0..<width { out.append(idx + k < n ? buf.data[idx + k] : 0) }
                        return _XVec(out)
                    }
                }
                return _XVec.s(0)
            }
        }
        let v = _xEval(base, ctx)
        if let s = v.swizzle(m) { return s }
        return _XVec.s(0)
    case .bin(let op, let a, let b):
        let va = _xEval(a, ctx), vb = _xEval(b, ctx)
        if op == "&&" { return _XVec.s((va.x != 0 && vb.x != 0) ? 1 : 0) }
        if op == "||" { return _XVec.s((va.x != 0 || vb.x != 0) ? 1 : 0) }
        let (n, x, y) = _xBroadcast(va, vb)
        var out = [Float](repeating: 0, count: n)
        for k in 0..<n {
            let p = x.c[k], q = y.c[k]
            switch op {
            case "+": out[k] = p + q
            case "-": out[k] = p - q
            case "*": out[k] = p * q
            case "/": out[k] = q == 0 ? 0 : p / q
            case "%": out[k] = q == 0 ? 0 : p.truncatingRemainder(dividingBy: q)
            case "<": out[k] = p < q ? 1 : 0
            case ">": out[k] = p > q ? 1 : 0
            case "<=": out[k] = p <= q ? 1 : 0
            case ">=": out[k] = p >= q ? 1 : 0
            case "==": out[k] = p == q ? 1 : 0
            case "!=": out[k] = p != q ? 1 : 0
            default: out[k] = 0
            }
        }
        return _XVec(out)
    case .call(let callee, let args):
        // method call: t.sample(s, uv) / t.read(...)
        if case .member(let base, let method) = callee, case .name(let root) = base, let tex = ctx.textures[root] {
            if method == "sample" {
                let sampler: MTLSamplerState? = args.count > 0 ? _xSamplerArg(args[0], ctx) : nil
                let uv = args.count > 1 ? _xEval(args[1], ctx) : _XVec.v(0, 0)
                let sm = sampler?.descriptor
                let s = tex.sample(u: uv.x, v: uv.count > 1 ? uv.y : 0, sampler: sm)
                return _XVec.v(s.0, s.1, s.2, s.3)
            }
            if method == "read" {
                let coord = args.count > 0 ? _xEval(args[0], ctx) : _XVec.v(0, 0)
                let px = tex.getPixel(x: Int(coord.x), y: Int(coord.count > 1 ? coord.y : 0))
                return _XVec.v(Float(px.r) / 255, Float(px.g) / 255, Float(px.b) / 255, Float(px.a) / 255)
            }
        }
        guard case .name(let fn) = callee else { return _XVec.s(0) }
        let vals = args.map { _xEval($0, ctx) }
        switch fn {
        case "float", "half", "int", "uint": return _XVec.s(vals.first?.x ?? 0)
        case "float2", "half2", "int2", "uint2":
            if vals.count == 1 { return _XVec([vals[0].x, vals[0].count > 1 ? vals[0].c[1] : vals[0].x]) }
            return _XVec([vals.first?.x ?? 0, vals.count > 1 ? vals[1].x : 0])
        case "float3", "half3", "int3", "uint3":
            if vals.count == 1 {
                let a = vals[0]; return _XVec([a.x, a.count > 1 ? a.c[1] : a.x, a.count > 2 ? a.c[2] : a.x])
            }
            if vals.count == 2 { return _XVec([vals[0].x, vals[0].y, vals[1].x]) }
            return _XVec([vals.count > 0 ? vals[0].x : 0, vals.count > 1 ? vals[1].x : 0, vals.count > 2 ? vals[2].x : 0])
        case "float4", "half4", "int4", "uint4":
            if vals.count == 1 {
                let a = vals[0]
                if a.count == 1 { return _XVec([a.x, a.x, a.x, a.x]) }
                if a.count == 2 { return _XVec([a.x, a.y, a.x, a.y]) }
                if a.count == 3 { return _XVec([a.x, a.y, a.z, 1]) }
                return a
            }
            if vals.count == 2 {
                if vals[0].count == 3 { return _XVec([vals[0].x, vals[0].y, vals[0].z, vals[1].x]) }
                return _XVec([vals[0].x, vals[0].y, vals[1].x, vals[1].count > 1 ? vals[1].c[1] : 0])
            }
            return _XVec([vals.count > 0 ? vals[0].x : 0, vals.count > 1 ? vals[1].x : 0,
                          vals.count > 2 ? vals[2].x : 0, vals.count > 3 ? vals[3].x : 0])
        case "min", "max", "step", "pow":
            guard vals.count >= 2 else { return vals[0] }
            let (n, x, y) = _xBroadcast(vals[0], vals[1])
            var out = [Float](repeating: 0, count: n)
            for k in 0..<n {
                switch fn {
                case "min": out[k] = Swift.min(x.c[k], y.c[k])
                case "max": out[k] = Swift.max(x.c[k], y.c[k])
                case "step": out[k] = y.c[k] < x.c[k] ? 0 : 1
                default: out[k] = _xPow(x.c[k], y.c[k])
                }
            }
            return _XVec(out)
        case "clamp":
            guard vals.count >= 3 else { return vals.first ?? _XVec.s(0) }
            let lo = vals[1], hi = vals[2]
            return _XVec(vals[0].c.enumerated().map { k, v in
                Swift.min(Swift.max(v, lo.count > k ? lo.c[k] : lo.x), hi.count > k ? hi.c[k] : hi.x)
            })
        case "mix", "lerp":
            guard vals.count >= 3 else { return vals.first ?? _XVec.s(0) }
            let (n, x, y) = _xBroadcast(vals[0], vals[1])
            let t = vals[2]
            return _XVec((0..<n).map { k in
                let tt = t.count > k ? t.c[k] : t.x
                return x.c[k] * (1 - tt) + y.c[k] * tt
            })
        case "smoothstep":
            guard vals.count >= 3 else { return _XVec.s(0) }
            let e0 = vals[0].x, e1 = vals[1].x
            let t = Swift.min(Swift.max((vals[2].x - e0) / (e1 - e0), 0), 1)
            return _XVec.s(t * t * (3 - 2 * t))
        case "abs": return _XVec(vals[0].c.map { Swift.abs($0) })
        case "floor": return _XVec(vals[0].c.map { Float(Int($0.rounded(.down))) })
        case "ceil": return _XVec(vals[0].c.map { Float(Int($0.rounded(.up))) })
        case "round": return _XVec(vals[0].c.map { Float(Int($0.rounded())) })
        case "fract": return _XVec(vals[0].c.map { $0 - Float(Int($0.rounded(.down))) })
        case "saturate": return _XVec(vals[0].c.map { Swift.min(Swift.max($0, 0), 1) })
        case "sqrt": return _XVec(vals[0].c.map { _xSqrt($0) })
        case "sin": return _XVec(vals[0].c.map { _xSin($0) })
        case "cos": return _XVec(vals[0].c.map { _xCos($0) })
        case "exp": return _XVec(vals[0].c.map { _xExp($0) })
        case "log": return _XVec(vals[0].c.map { _xLog(Swift.max($0, 1e-9)) })
        case "dot":
            let (n, x, y) = _xBroadcast(vals[0], vals[1])
            var s: Float = 0
            for k in 0..<n { s += x.c[k] * y.c[k] }
            return _XVec.s(s)
        case "length":
            var s: Float = 0
            for v in vals[0].c { s += v * v }
            return _XVec.s(_xSqrt(s))
        case "distance":
            let (n, x, y) = _xBroadcast(vals[0], vals[1])
            var s: Float = 0
            for k in 0..<n { let d = x.c[k] - y.c[k]; s += d * d }
            return _XVec.s(_xSqrt(s))
        case "normalize":
            var s: Float = 0
            for v in vals[0].c { s += v * v }
            let l = _xSqrt(s)
            return l > 0 ? _XVec(vals[0].c.map { $0 / l }) : vals[0]
        case "__select":
            return vals[0].x != 0 ? vals[1] : vals[2]
        case "__index":
            return _XVec.s(0)
        default:
            return vals.first ?? _XVec.s(0)
        }
    }
}

private func _dwFieldWidth(_ ty: String, _ field: String, _ ctx: _MSLContext) -> Int {
    guard let fields = ctx.uniformFields[ty] else { return 1 }
    for f in fields where f.name == field {
        switch f.type {
        case "float2", "int2", "uint2": return 2
        case "float3", "int3", "uint3": return 3
        case "float4", "int4", "uint4": return 4
        default: return 1
        }
    }
    return 1
}

private func _xSamplerArg(_ e: _XExpr, _ ctx: _MSLContext) -> MTLSamplerState? {
    if case .name(let n) = e { return ctx.samplers[n] }
    return ctx.samplers.values.first
}

/// Execute a function body and return its return value (nil when no return).
public func _dwExecMSL(_ stmts: [_XStmt], _ ctx: _MSLContext, depth: Int = 0) -> _XVec? {
    if depth > 32 { return nil }
    for st in stmts {
        switch st {
        case .ret(let e):
            // returning a struct variable: prefer `<var>.color` if present
            if case .name(let nm) = e {
                if let c = ctx.env[nm + ".color"] { return c }
                if let c = ctx.env[nm] { return c }
                if let c = ctx.env[nm + ".position"] { return c }
            }
            return _xEval(e, ctx)
        case .assign(let lhs, let rhs, let op):
            var v = _xEval(rhs, ctx)
            if op != "=" {
                let cur = _xEval(.name(lhs), ctx)
                let o = String(op.dropLast())
                let (n, x, y) = _xBroadcast(cur, v)
                var out = [Float](repeating: 0, count: n)
                for k in 0..<n {
                    switch o {
                    case "+": out[k] = x.c[k] + y.c[k]
                    case "-": out[k] = x.c[k] - y.c[k]
                    case "*": out[k] = x.c[k] * y.c[k]
                    case "/": out[k] = y.c[k] == 0 ? 0 : x.c[k] / y.c[k]
                    default: out[k] = y.c[k]
                    }
                }
                v = _XVec(out)
            }
            ctx.env[lhs] = v
        case .decl(let name, let initE):
            ctx.env[name] = initE.map { _xEval($0, ctx) } ?? _XVec.s(0)
        case .discard:
            ctx.discard = true
            return nil
        case .ifStmt(let cond, let thenB, let elseB):
            if _xEval(cond, ctx).x != 0 {
                if let r = _dwExecMSL(thenB, ctx, depth: depth + 1) { return r }
            } else {
                if let r = _dwExecMSL(elseB, ctx, depth: depth + 1) { return r }
            }
        }
    }
    return nil
}

// ---- MSL render path (vertex structs + varyings + uniforms + textures) ----

public struct _MSLVertexOut {
    public var clip: _XVec            // float4 clip position
    public var varyings: [String: _XVec]
}

private func _dwReadAttr(_ vd: MTLVertexDescriptor?, _ attrIndex: Int, _ vid: Int,
                         _ vbufs: [Int: (MTLBuffer, Int)], _ vbytes: [Int: [Float]]) -> _XVec? {
    guard let vd = vd, attrIndex < vd.attributes.items.count else { return nil }
    let a = vd.attributes.items[attrIndex]
    if a.format == .invalid { return nil }
    let layout = (a.bufferIndex < vd.layouts.items.count) ? vd.layouts.items[a.bufferIndex] : MTLVertexBufferLayoutDescriptor()
    let stride = layout.stride > 0 ? layout.stride : a.format.bytesPerVertex
    let comps: Int
    switch a.format {
    case .float: comps = 1
    case .float2: comps = 2
    case .float3: comps = 3
    case .float4: comps = 4
    default: comps = 4
    }
    let byteOff = vid * stride + a.offset
    if let (buf, base) = vbufs[a.bufferIndex] {
        let f = buf.readFloats(count: comps, at: base + byteOff)
        return f.isEmpty ? nil : _XVec(f)
    }
    if let bytes = vbytes[a.bufferIndex] {
        let fi = byteOff / 4
        if fi < bytes.count {
            var out: [Float] = []
            for k in 0..<comps where fi + k < bytes.count { out.append(bytes[fi + k]) }
            return out.isEmpty ? nil : _XVec(out)
        }
    }
    return nil
}

private func _dwBindBuffers(_ info: _DWShaderInfo, _ ctx: _MSLContext,
                            _ bufs: [Int: (MTLBuffer, Int)], _ bytes: [Int: [Float]]) {
    for (name, b) in info.paramBindings where b.kind == "buffer" {
        var data: [Float] = []
        if let (buf, base) = bufs[b.index] {
            data = buf.readFloats(count: (buf.length - base) / 4, at: base)
        } else if let by = bytes[b.index] {
            data = by
        }
        ctx.buffers[name] = (type: info.paramTypes[name] ?? "", data: data)
        ctx.bufferTypes[name] = info.paramTypes[name] ?? ""
        let ty = info.paramTypes[name] ?? ""
        if let fields = info.structFields[ty] {
            ctx.uniformOffsets[ty] = _dwUniformLayout(fields)
            ctx.uniformFields[ty] = fields
        }
    }
}

public func _dwEvalVertex(_ vinfo: _DWShaderInfo, _ vid: Int,
                          _ vbufs: [Int: (MTLBuffer, Int)], _ vbytes: [Int: [Float]],
                          _ vd: MTLVertexDescriptor?) -> _MSLVertexOut? {
    let body = _dwParseMSLBody(vinfo.body, structs: Set(vinfo.structs))
    let ctx = _MSLContext()
    _dwBindBuffers(vinfo, ctx, vbufs, vbytes)
    for (name, b) in vinfo.paramBindings {
        switch b.kind {
        case "vertex_id": ctx.env[name] = _XVec.s(Float(vid))
        case "stage_in":
            let attrs = vinfo.stageInAttrs
            for (ai, member) in attrs.enumerated() {
                if let v = _dwReadAttr(vd, ai, vid, vbufs, vbytes) { ctx.env[name + "." + member] = v }
            }
        default: break
        }
    }
    let r = _dwExecMSL(body, ctx)
    var clip = _XVec.v(0, 0, 0, 1)
    var varyings: [String: _XVec] = [:]
    if vinfo.returnsStruct {
        // Find the struct variable returned (e.g. `return o;`).
        var retVar = ""
        for st in body {
            if case .ret(let e) = st, case .name(let nm) = e { retVar = nm }
        }
        let prefix = retVar.isEmpty ? "" : retVar + "."
        let attrs = vinfo.outAttrs
        let posField = vinfo.structPositionField[vinfo.outStruct] ?? "position"
        if let p = ctx.env[prefix + posField] { clip = p }
        else if let p = ctx.env[prefix + "position"] { clip = p }
        else if let p = ctx.env["position"] { clip = p }
        else if let p = r { clip = p }
        for m in attrs where m != posField {
            if let v = ctx.env[prefix + m] { varyings[m] = v }
        }
        // also expose direct assignments like `o.color`/`color` even if attrs empty
        for (k, v) in ctx.env {
            if k.hasPrefix(prefix) && !k.hasPrefix(prefix + prefix) {
                let m = String(k.dropFirst(prefix.count))
                if m != "position" && varyings[m] == nil && !m.contains(".") { varyings[m] = v }
            }
        }
    } else if let r = r {
        clip = r
        for (k, v) in ctx.env { if !k.contains(".") { varyings[k] = v } }
    }
    if clip.count < 3 { clip = _XVec([clip.x, clip.count > 1 ? clip.c[1] : 0, 0, 1]) }
    if clip.count == 3 { clip = _XVec([clip.c[0], clip.c[1], clip.c[2], 1]) }
    return _MSLVertexOut(clip: clip, varyings: varyings)
}

public func _dwEvalFragment(_ finfo: _DWShaderInfo, _ varyings: [String: _XVec],
                            _ fbufs: [Int: (MTLBuffer, Int)], _ fbytes: [Int: [Float]],
                            _ textures: [Int: MTLTexture], _ samplers: [Int: MTLSamplerState]) -> (Float, Float, Float, Float)? {
    let body = _dwParseMSLBody(finfo.fragBody, structs: Set(finfo.structs))
    let ctx = _MSLContext()
    _dwBindBuffers(finfo, ctx, fbufs, fbytes)
    for (k, v) in varyings { ctx.env[k] = v }
    for (name, b) in finfo.paramBindings {
        switch b.kind {
        case "stage_in":
            let attrs = finfo.stageInAttrs
            for m in attrs {
                if let v = varyings[m] { ctx.env[name + "." + m] = v }
            }
            // position in stage_in: NDC of the pixel (approximate)
            if let p = varyings["position"] { ctx.env[name + ".position"] = p }
        case "texture":
            if let t = textures[b.index] { ctx.textures[name] = t }
        case "sampler":
            if let s = samplers[b.index] { ctx.samplers[name] = s }
        default: break
        }
    }
    // If the fragment reads `t.sample(...)` on a bound texture that has no explicit
    // param name match, bind any texture to the first texture param.
    if finfo.paramBindings.values.contains(where: { $0.kind == "texture" }) {
        for (name, b) in finfo.paramBindings where b.kind == "texture" && ctx.textures[name] == nil {
            if let t = textures[b.index] { ctx.textures[name] = t }
        }
    }
    let r = _dwExecMSL(body, ctx)
    if ctx.discard { return nil }
    if let r = r {
        if r.count >= 4 { return (r.c[0], r.c[1], r.c[2], r.c[3]) }
        if r.count == 3 { return (r.c[0], r.c[1], r.c[2], 1) }
        if r.count == 1 { return (r.x, r.x, r.x, 1) }
    }
    // Fragment assigned to a struct var (e.g. `float4 c; c = ...; return c;`)
    return (1, 1, 1, 1)
}

public func _dwRenderMSLTriangles(_ vinfo: _DWShaderInfo, _ finfo: _DWShaderInfo,
                                  _ tris: [(Int, Int, Int)],
                                  _ target: MTLTexture, _ vp: MTLViewport, _ scissor: MTLScissorRect?,
                                  _ vbufs: [Int: (MTLBuffer, Int)], _ vbytes: [Int: [Float]],
                                  _ fbufs: [Int: (MTLBuffer, Int)], _ fbytes: [Int: [Float]],
                                  _ textures: [Int: MTLTexture], _ samplers: [Int: MTLSamplerState],
                                  _ depthTex: MTLTexture?, _ depthCmp: MTLCompareFunction, _ depthWrite: Bool, _ cull: UInt,
                                  _ ca: MTLRenderPipelineColorAttachmentDescriptor,
                                  _ vd: MTLVertexDescriptor?) {
    var cache: [Int: _MSLVertexOut] = [:]
    func vout(_ idx: Int) -> _MSLVertexOut? {
        if let c = cache[idx] { return c }
        let v = _dwEvalVertex(vinfo, idx, vbufs, vbytes, vd)
        if let v = v { cache[idx] = v }
        return v
    }
    func toPx(_ p: _XVec) -> (Double, Double) {
        let x = Double(p.x), y = Double(p.y)
        let w = p.w == 0 ? 1 : Double(p.w)
        return (vp.originX + (x / w * 0.5 + 0.5) * vp.width, vp.originY + (1.0 - (y / w * 0.5 + 0.5)) * vp.height)
    }
    let linear = samplers.values.first.map { $0.descriptor.minFilter == .linear || $0.descriptor.magFilter == .linear } ?? false
    _ = linear
    let blend = ca.isBlendingEnabled
    func factor(_ f: MTLBlendFactor, _ src: (Float, Float, Float, Float), _ dst: (Float, Float, Float, Float)) -> (Float, Float, Float, Float) {
        switch f {
        case .zero: return (0, 0, 0, 0)
        case .one: return (1, 1, 1, 1)
        case .sourceColor: return (src.0, src.1, src.2, src.3)
        case .oneMinusSourceColor: return (1 - src.0, 1 - src.1, 1 - src.2, 1 - src.3)
        case .sourceAlpha: return (src.3, src.3, src.3, src.3)
        case .oneMinusSourceAlpha: return (1 - src.3, 1 - src.3, 1 - src.3, 1 - src.3)
        case .destinationColor: return (dst.0, dst.1, dst.2, dst.3)
        case .oneMinusDestinationColor: return (1 - dst.0, 1 - dst.1, 1 - dst.2, 1 - dst.3)
        case .destinationAlpha: return (dst.3, dst.3, dst.3, dst.3)
        case .oneMinusDestinationAlpha: return (1 - dst.3, 1 - dst.3, 1 - dst.3, 1 - dst.3)
        default: return (1, 1, 1, 1)
        }
    }
    func combine(_ op: MTLBlendOperation, _ s: Float, _ d: Float) -> Float {
        switch op {
        case .add: return s + d
        case .subtract: return s - d
        case .reverseSubtract: return d - s
        case .min: return Swift.min(s, d)
        case .max: return Swift.max(s, d)
        }
    }
    for (ia, ib, ic) in tris {
        guard let a = vout(ia), let b = vout(ib), let c = vout(ic) else { continue }
        let (ax, ay) = toPx(a.clip), (bx, by) = toPx(b.clip), (cx, cy) = toPx(c.clip)
        let scMinX = Double(scissor?.x ?? 0), scMinY = Double(scissor?.y ?? 0)
        let scMaxX = scissor.map { Double($0.x + $0.width - 1) } ?? Double(target.width - 1)
        let scMaxY = scissor.map { Double($0.y + $0.height - 1) } ?? Double(target.height - 1)
        let minX = Swift.max(scMinX, _xFloor(Swift.min(ax, bx, cx)))
        let maxX = Swift.min(Swift.min(Double(target.width - 1), scMaxX), _xCeil(Swift.max(ax, bx, cx)))
        let minY = Swift.max(scMinY, _xFloor(Swift.min(ay, by, cy)))
        let maxY = Swift.min(Swift.min(Double(target.height - 1), scMaxY), _xCeil(Swift.max(ay, by, cy)))
        if maxX < minX || maxY < minY { continue }
        let area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if Swift.abs(area) < 1e-9 { continue }
        if cull == 1 && area > 0 { continue }
        if cull == 2 && area < 0 { continue }
        var y = minY
        while y <= maxY {
            var x = minX
            while x <= maxX {
                let px = x + 0.5, py = y + 0.5
                let w0 = ((by - cy) * (px - cx) + (cx - bx) * (py - cy)) / area
                let w1 = ((cy - ay) * (px - cx) + (ax - cx) * (py - cy)) / area
                let w2 = 1.0 - w0 - w1
                if w0 >= 0 && w1 >= 0 && w2 >= 0 {
                    let fi = Float(w0), fj = Float(w1), fk = Float(w2)
                    // perspective-correct-ish interpolation (w=1 assumed)
                    let z = fi * a.clip.z + fj * b.clip.z + fk * c.clip.z
                    if let dt = depthTex, dt.depth.count == dt.width * dt.height {
                        let idx = Int(y) * dt.width + Int(x)
                        let cur = dt.depth[idx]
                        var pass = true
                        switch depthCmp {
                        case .never: pass = false
                        case .less: pass = z < cur
                        case .equal: pass = z == cur
                        case .lessEqual: pass = z <= cur
                        case .greater: pass = z > cur
                        case .notEqual: pass = z != cur
                        case .greaterEqual: pass = z >= cur
                        case .always: pass = true
                        }
                        if !pass { x += 1; continue }
                        if depthWrite { dt.depth[idx] = z }
                    }
                    // interpolate varyings
                    var vary: [String: _XVec] = [:]
                    var names = Set<String>()
                    for (k, _) in a.varyings { names.insert(k) }
                    for (k, _) in b.varyings { names.insert(k) }
                    for (k, _) in c.varyings { names.insert(k) }
                    for k in names {
                        let va = a.varyings[k] ?? _XVec.s(0), vb = b.varyings[k] ?? _XVec.s(0), vc = c.varyings[k] ?? _XVec.s(0)
                        let n = Swift.max(va.count, Swift.max(vb.count, vc.count))
                        var out = [Float](repeating: 0, count: n)
                        for q in 0..<n {
                            let p0 = q < va.count ? va.c[q] : 0
                            let p1 = q < vb.count ? vb.c[q] : 0
                            let p2 = q < vc.count ? vc.c[q] : 0
                            out[q] = fi * p0 + fj * p1 + fk * p2
                        }
                        vary[k] = _XVec(out)
                    }
                    // stage_in.position = clip xyzw (interpolated)
                    var posOut = [Float](repeating: 0, count: 4)
                    for q in 0..<4 {
                        posOut[q] = fi * (q < a.clip.count ? a.clip.c[q] : 0) + fj * (q < b.clip.count ? b.clip.c[q] : 0) + fk * (q < c.clip.count ? c.clip.c[q] : 0)
                    }
                    vary["position"] = _XVec(posOut)
                    if let rgba = _dwEvalFragment(finfo, vary, fbufs, fbytes, textures, samplers) {
                        var r = UInt8(Swift.max(0, Swift.min(255, Int((rgba.0 * 255).rounded()))))
                        var g = UInt8(Swift.max(0, Swift.min(255, Int((rgba.1 * 255).rounded()))))
                        var b = UInt8(Swift.max(0, Swift.min(255, Int((rgba.2 * 255).rounded()))))
                        var al = UInt8(Swift.max(0, Swift.min(255, Int((rgba.3 * 255).rounded()))))
                        if blend {
                            let sr = rgba.0, sg = rgba.1, sb = rgba.2, sa = rgba.3
                            let d = target.getPixel(x: Int(x), y: Int(y))
                            let dr = Float(d.r) / 255, dg = Float(d.g) / 255, db = Float(d.b) / 255, da = Float(d.a) / 255
                            let sf = factor(ca.sourceRGBBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                            let df = factor(ca.destinationRGBBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                            let sfa = factor(ca.sourceAlphaBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                            let dfa = factor(ca.destinationAlphaBlendFactor, (sr, sg, sb, sa), (dr, dg, db, da))
                            func q(_ v: Float) -> UInt8 { return UInt8(Swift.max(0, Swift.min(255, Int((v * 255).rounded())))) }
                            r = q(combine(ca.rgbBlendOperation, sr * sf.0, dr * df.0))
                            g = q(combine(ca.rgbBlendOperation, sg * sf.1, dg * df.1))
                            b = q(combine(ca.rgbBlendOperation, sb * sf.2, db * df.2))
                            al = q(combine(ca.alphaBlendOperation, sa * sfa.3, da * dfa.3))
                        }
                        target.setPixel(x: Int(x), y: Int(y), r: r, g: g, b: b, a: al)
                    }
                }
                x += 1
            }
            y += 1
        }
    }
}


// ---- math helpers (the Metal module has no libm import) ----
func _xSqrt(_ v: Float) -> Float { if v <= 0 { return 0 }; var x = v; for _ in 0..<20 { x = 0.5 * (x + v / x) }; return x }
func _xFloor(_ v: Double) -> Double { let t = Double(Int64(v)); return t > v ? t - 1 : t }
func _xCeil(_ v: Double) -> Double { let t = Double(Int64(v)); return t < v ? t + 1 : t }
func _xSin(_ v: Float) -> Float { var x = Double(v); x = x.truncatingRemainder(dividingBy: 2 * Double.pi); var term = x, sum = x; for k in 1..<12 { term *= -x * x / Double((2 * k) * (2 * k + 1)); sum += term }; return Float(sum) }
func _xCos(_ v: Float) -> Float { return _xSin(v + Float(Double.pi / 2)) }
func _xExp(_ v: Float) -> Float { var t = 1.0, sum = 1.0; for k in 1..<20 { t *= Double(v) / Double(k); sum += t }; return Float(sum) }
func _xLog(_ v: Float) -> Float { if v <= 0 { return 0 }; var x = Double(v), y = 0.0; while x > 2 { x /= 2; y += 1 }; while x < 1 { x *= 2; y -= 1 }; let t = (x - 1) / (x + 1); var term = t, sum = 0.0; for k in 1..<20 { sum += term / Double(2 * k - 1); term *= t * t }; return Float(2 * sum + y * Double(log(2.0) * 0 + 0.6931471805599453)) }
func _xPow(_ a0: Float, _ b: Float) -> Float { if b == 0 { return 1 }; var a = a0; if b == Float(Int(b)) { var r: Float = 1; var n = Int(b); if n < 0 { a = 1 / a; n = -n }; for _ in 0..<n { r *= a }; return r }; return _xExp(b * _xLog(a)) }


private func _xTrim(_ s: String) -> String {
    var a = Array(s)
    while let f = a.first, f == " " || f == "\n" || f == "\t" || f == "\r" { a.removeFirst() }
    while let l = a.last, l == " " || l == "\n" || l == "\t" || l == "\r" { a.removeLast() }
    return String(a)
}
