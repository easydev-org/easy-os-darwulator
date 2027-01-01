// P2.2 (P0-1): Animation / Transition depth.
//
// `Animation` previously carried only (kind, duration) and `_draw` only
// recorded an "animation" label.  This file adds:
//   * the real Animation surface as free functions (kept out of
//     SwiftUI.swift so the existing type's layout is unchanged):
//     curve evaluation `_dwAnimCurve(kind:t:)`, `_dwAnimValue(_:at:)` with
//     delay/repeatCount/repeatForever/speed semantics, and
//     `_dwAnimDescriptor(_:)` -> "kind:dur=0.25,delay=0,repeat=inf,...".
//   * transition descriptor helpers for AnyTransition:
//     `_dwTransitionDescriptor(_:)` and `AnyTransition.withDescriptor(_:)`
//     (a side table keyed by the transition's `name`, since AnyTransition
//     itself has only `name`).
//   * the deterministic animation progress used by `_draw`:
//     `_dwAnimationProgress` (default 0.5; the env var DW_SW_ANIM_T or
//     `_dwSetAnimationProgress(_:)` overrides it for first/middle/last frames).
//
// `_draw` (SwiftUI.swift) calls the helpers in its "animation" / "transition"
// branches to render the interpolated middle frame (alpha + scale + offset)
// and to record the transition geometry into `stats.transitionDetails`.
import Foundation
import CoreGraphics

// ---- current animation progress -------------------------------------------
nonisolated(unsafe) private var _dwAnimProgressOverride: Double? = nil

/// Progress t in [0, 1] for the deterministic animation frame.  Defaults to
/// the middle frame (0.5).  `DW_SW_ANIM_T=0.25` in the environment or
/// `_dwSetAnimationProgress(…)` selects another frame.
public var _dwAnimationProgress: Double {
    if let o = _dwAnimProgressOverride { return max(0, min(1, o)) }
    if let s = ProcessInfo.processInfo.environment["DW_SW_ANIM_T"], let v = Double(s) { return max(0, min(1, v)) }
    return 0.5
}
public func _dwSetAnimationProgress(_ t: Double?) { _dwAnimProgressOverride = t }

// ---- Animation curve + chained semantics ----------------------------------
/// Eased progress for an animation kind at linear time `t` (0..1).
public func _dwAnimCurve(_ kind: String, _ t: Double) -> Double {
    let x = max(0, min(1, t))
    switch kind {
    case "linear": return x
    case "easeIn": return x * x
    case "easeOut": return 1 - (1 - x) * (1 - x)
    case "easeInOut": return x < 0.5 ? 2 * x * x : 1 - 2 * (1 - x) * (1 - x)
    case "spring": return 1 - (1 - x) * (1 - x) * (1 - x)          // critically damped
    default: return x < 0.5 ? 2 * x * x : 1 - 2 * (1 - x) * (1 - x)
    }
}

/// Chained animation semantics parsed from `Animation.label`
/// ("kind:dur=0.25,delay=0.1,repeat=3,autoreverse=1,forever=1").
public func _dwAnimValue(_ animation: Animation, at linearT: Double) -> Double {
    let meta = _dwAnimMeta(animation)
    var t = max(0, min(1, linearT))
    if meta.delay > 0 && meta.duration > 0 {
        let total = meta.duration + meta.delay
        let active = t * total
        t = active <= meta.delay ? 0 : (active - meta.delay) / meta.duration
    }
    if meta.forever { t = t.truncatingRemainder(dividingBy: 1.0) }
    else if let reps = meta.repeatCount, reps > 0 {
        let phase = (t * Double(reps)).truncatingRemainder(dividingBy: 1.0)
        if meta.autoreverse && Int(t * Double(reps)) % 2 == 1 { t = 1 - phase } else { t = phase }
    }
    return _dwAnimCurve(animation.kind.rawValue, t)
}

public struct _DwAnimMeta {
    public var kind: String
    public var duration: Double
    public var delay: Double
    public var repeatCount: Int?
    public var autoreverse: Bool
    public var forever: Bool
    public var speed: Double
}

/// Parse the structured `label` produced by the P40 chaining helpers
/// ("easeInOut:dur=0.25,delay=0.05,repeat=3,autoreverse=1,speed=2").
public func _dwAnimMeta(_ animation: Animation) -> _DwAnimMeta {
    var m = _DwAnimMeta(kind: animation.kind.rawValue, duration: animation.duration, delay: 0, repeatCount: nil, autoreverse: true, forever: false, speed: 1)
    for part in animation.label.split(separator: ",") {
        let kv = part.split(separator: "=", maxSplits: 1).map(String.init)
        guard kv.count == 2 else { continue }
        switch kv[0] {
        case "dur": m.duration = Double(kv[1]) ?? m.duration
        case "delay": m.delay = Double(kv[1]) ?? 0
        case "speed": m.speed = max(0.0001, Double(kv[1]) ?? 1)
        case "repeat": m.repeatCount = Int(kv[1])
        case "autoreverse": m.autoreverse = kv[1] == "1"
        case "forever": m.forever = kv[1] == "1"
        default: break
        }
    }
    return m
}

public func _dwAnimDescriptor(_ animation: Animation) -> String {
    let m = _dwAnimMeta(animation)
    var s = "\(m.kind):dur=\(m.duration)"
    if m.delay > 0 { s += ",delay=\(m.delay)" }
    if m.speed != 1 { s += ",speed=\(m.speed)" }
    if m.forever { s += ",repeat=inf" } else if let r = m.repeatCount { s += ",repeat=\(r)" }
    if m.repeatCount != nil || m.forever { s += ",autoreverse=\(m.autoreverse ? 1 : 0)" }
    return s
}

// ---- AnyTransition descriptors (side table keyed by name) -----------------
nonisolated(unsafe) private var _dwTransitionDesc: [String: String] = [:]

public func _dwTransitionDescriptor(_ t: AnyTransition) -> String {
    return _dwTransitionDesc[t.name] ?? t.name
}
public func _dwTransitionRegister(_ name: String, _ descriptor: String) { _dwTransitionDesc[name] = descriptor }

/// Round-trip a transition's name -> descriptor for the `_draw` stats.
public func _dwTransitionParts(_ t: AnyTransition) -> [String] {
    return _dwTransitionDescriptor(t).split(separator: "+").map(String.init)
}

// ---- transition geometry at an insertion progress --------------------------
/// Returns (alpha, dxFraction, dyFraction, scale) for a transition descriptor
/// at insertion progress p (0 = fully inserted, 1 = starting point).
///   move(edge:leading/trailing/top/bottom)  → unit offset from the edge
///   push(from:leading/…)                    → unit offset like move
///   opacity                                 → alpha = 1 - p
///   scale                                   → scale = 1 - p
///   slide                                   → dy = p
///   offset(x:y:)                            → unit offset (approximated 1,1)
///   asymmetric(a+b)                         → insertion part (first) only
///   combined(a+b)                           → union of both
public func _dwTransitionGeometry(_ descriptor: String, progress p: Double) -> (alpha: Double, dx: Double, dy: Double, scale: Double) {
    var alpha = 1.0, dx = 0.0, dy = 0.0, scale = 1.0
    let q = max(0, min(1, p))
    for part in descriptor.split(separator: "+").map(String.init) {
        let s = part.trimmingCharacters(in: CharacterSet(charactersIn: " "))
        if s == "opacity" { alpha *= (1 - q) }
        else if s.hasPrefix("move(edge:") {
            let edge = s.replacingOccurrences(of: "move(edge:", with: "").replacingOccurrences(of: ")", with: "")
            switch edge {
            case "leading": dx -= q
            case "trailing": dx += q
            case "top": dy -= q
            case "bottom": dy += q
            default: dx += q
            }
        } else if s.hasPrefix("push(from:") {
            let edge = s.replacingOccurrences(of: "push(from:", with: "").replacingOccurrences(of: ")", with: "")
            switch edge {
            case "leading": dx -= q
            case "trailing": dx += q
            case "top": dy -= q
            case "bottom": dy += q
            default: dx += q
            }
        } else if s.hasPrefix("offset(x:y:") || s == "offset" { dx += q; dy += q }
        else if s.hasPrefix("scale") { scale *= (1 - q) }
        else if s == "slide" { dy += q }
        else if s.hasPrefix("blurReplace") { alpha *= (1 - q * 0.5) }
        else if s.hasPrefix("asymmetric(") {
            // insertion = first half
            let inner = s.replacingOccurrences(of: "asymmetric(", with: "").dropLast()
            if let amp = inner.firstIndex(of: "&") {
                let ins = String(inner[..<amp])
                let g = _dwTransitionGeometry(ins, progress: q)
                alpha *= g.alpha; dx += g.dx; dy += g.dy; scale *= g.scale
            }
        }
    }
    return (alpha, dx, dy, scale)
}
