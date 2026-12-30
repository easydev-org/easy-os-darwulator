
// =====================================================================
// P19 — SwiftUI v2 renderer support: _v2Measure/_v2Draw + modifier drawing
// =====================================================================

extension _SwiftUIRenderer {
    func _v2Measure(_ n: _VNode, proposed: CGSize, env: _Env) -> CGSize {
        let pw = proposed.width, ph = proposed.height
        switch n.kind {
        case "Menu":
            let label = n.children.first
            var ls = CGSize(width: 80, height: 24)
            if let l = label { ls = _measure(l, proposed: CGSize(width: -1, height: -1), env: env) }
            return CGSize(width: max(60, ls.width + 28), height: max(24, ls.height + 6))
        case "LabeledContent":
            let kids = _flatten(n.children)
            var lw: CGFloat = 0, cw: CGFloat = 0, h: CGFloat = 0
            if kids.count > 0 { let s = _measure(kids[0], proposed: CGSize(width: -1, height: -1), env: env); lw = s.width; h = max(h, s.height) }
            if kids.count > 1 { let s = _measure(kids[1], proposed: CGSize(width: -1, height: -1), env: env); cw = s.width; h = max(h, s.height) }
            return CGSize(width: pw >= 0 ? pw : lw + 16 + cw, height: h)
        case "ViewRepresentable":
            // NSViewRepresentable: measure from the materialized NSView's
            // intrinsic/fitting size (proposal-aware if available).
            if let v = n.nsView {
                let fit = v.fittingSize
                var w = fit.width, h = fit.height
                if let iv = v as? NSControl, w <= 0 || h <= 0 { w = iv.intrinsicContentSize.width; h = iv.intrinsicContentSize.height }
                if w <= 0 || h <= 0 { w = 10; h = 10 }
                return CGSize(width: pw >= 0 ? min(pw, max(w, 0)) : w, height: ph >= 0 ? min(ph, max(h, 0)) : h)
            }
            return CGSize(width: 10, height: 10)
        case "ShareLink", "DisclosureGroup", "OutlineGroup", "PhaseAnimator", "KeyframeAnimator", "Tab", "ToolbarItem", "ToolbarItemGroup":
            let kids = _flatten(n.children)
            if n.kind == "DisclosureGroup" {
                let label = kids.first
                var lh: CGFloat = 20, lw: CGFloat = 0
                if let l = label { let s = _measure(l, proposed: CGSize(width: -1, height: -1), env: env); lw = s.width; lh = max(lh, s.height) }
                if n.props["expanded"] == "1", kids.count > 1 {
                    let c = _measure(kids[1], proposed: CGSize(width: pw, height: -1), env: env)
                    return CGSize(width: pw >= 0 ? pw : max(lw + 20, c.width), height: lh + c.height)
                }
                return CGSize(width: max(lw + 20, 80), height: lh)
            }
            if n.kind == "OutlineGroup" {
                var maxW: CGFloat = 0, totalH: CGFloat = 0
                for k in kids {
                    let lvl = Int(_swDouble(k.props["outlineLevel"] ?? "0"))
                    let s = _measure(k, proposed: CGSize(width: pw >= 0 ? max(0, pw - CGFloat(lvl) * 16) : -1, height: -1), env: env)
                    maxW = max(maxW, s.width + CGFloat(lvl) * 16)
                    totalH += s.height
                }
                return CGSize(width: pw >= 0 ? pw : maxW, height: totalH)
            }
            if n.kind == "ShareLink" || n.kind == "ToolbarItem" || n.kind == "ToolbarItemGroup" || n.kind == "Tab" {
                if let k = kids.last { return _measure(k, proposed: proposed, env: env) }
                if let k = kids.first { return _measure(k, proposed: proposed, env: env) }
                return CGSize(width: 80, height: 24)
            }
            if let k = kids.first { return _measure(k, proposed: proposed, env: env) }
            return CGSize(width: 0, height: 0)
        case "Table":
            let rows = Int(_swDouble(n.props["rows"] ?? "0"))
            let rh: CGFloat = 24
            return CGSize(width: pw >= 0 ? pw : 300, height: max(rh, rh * CGFloat(rows + 1)))
        case "AsyncImage":
            if let k = _flatten(n.children).first { return _measure(k, proposed: proposed, env: env) }
            return CGSize(width: 100, height: 100)
        case "TimelineView":
            let child: _VNode
            if let b = n.timelineBuilder { child = b(Date(timeIntervalSince1970: 0)); n.children = [child] } else { child = n.children.first ?? _VNode(kind: "Empty") }
            return _measure(child, proposed: proposed, env: env)
        default:
            let kids = _flatten(n.children)
            var w: CGFloat = 0, h: CGFloat = 0
            for k in kids { let s = _measure(k, proposed: proposed, env: env); w = max(w, s.width); h = max(h, s.height) }
            return CGSize(width: pw >= 0 ? pw : w, height: ph >= 0 ? ph : h)
        }
    }

    func _v2Draw(_ n: _VNode, rect: CGRect, env: _Env, ctx: CGContext) {
        switch n.kind {
        case "Menu":
            let label = n.children.first
            ctx.setFillColor(_swCGColor("f0f0f0"))
            ctx.fillRoundedRect(rect, cornerRadius: 5)
            if let l = label {
                let s = _measure(l, proposed: CGSize(width: -1, height: -1), env: env)
                let lr = CGRect(x: rect.minX + 6, y: rect.minY + (rect.height - s.height) / 2, width: s.width, height: s.height)
                n.childRects = [lr]
                _draw(l, rect: lr, env: env, ctx: ctx)
            }
            ctx.drawText("v", at: CGPoint(x: rect.maxX - 16, y: rect.minY + (rect.height - 12) / 2), fontSize: 12, color: CGColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1))
            if let mb = n.mod?.menuBuilder {
                let m = mb()
                stats.texts.append("[menu:\(_labelText(m))]")
            }
            return
        case "LabeledContent":
            let kids = _flatten(n.children)
            var x = rect.minX
            if kids.count > 0 {
                let s = _measure(kids[0], proposed: CGSize(width: -1, height: -1), env: env)
                let lr = CGRect(x: x, y: rect.minY + (rect.height - s.height) / 2, width: s.width, height: s.height)
                _draw(kids[0], rect: lr, env: env, ctx: ctx)
                x += s.width + 16
            }
            if kids.count > 1 {
                let s = _measure(kids[1], proposed: CGSize(width: -1, height: -1), env: env)
                let cr = CGRect(x: rect.maxX - s.width, y: rect.minY + (rect.height - s.height) / 2, width: s.width, height: s.height)
                n.childRects = [cr]
                _draw(kids[1], rect: cr, env: env, ctx: ctx)
            }
            return
        case "ShareLink":
            let kids = _flatten(n.children)
            if let k = kids.last ?? kids.first {
                let s = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                let r = CGRect(x: rect.minX, y: rect.minY + (rect.height - s.height) / 2, width: s.width, height: s.height)
                _draw(k, rect: r, env: env, ctx: ctx)
            }
            stats.texts.append("[share]")
            return
        case "DisclosureGroup":
            let kids = _flatten(n.children)
            let expanded = n.props["expanded"] == "1"
            let label = kids.first
            var lh: CGFloat = rect.height
            if let l = label {
                let s = _measure(l, proposed: CGSize(width: -1, height: -1), env: env)
                lh = s.height
                let lr = CGRect(x: rect.minX + 16, y: rect.minY, width: s.width, height: s.height)
                _draw(l, rect: lr, env: env, ctx: ctx)
            }
            ctx.drawText(expanded ? "v" : ">", at: CGPoint(x: rect.minX + 2, y: rect.minY + 2), fontSize: 12, color: CGColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1))
            if expanded, kids.count > 1 {
                let cr = CGRect(x: rect.minX + 16, y: rect.minY + lh, width: rect.width - 16, height: rect.height - lh)
                let cs = _measure(kids[1], proposed: CGSize(width: cr.width, height: -1), env: env)
                _draw(kids[1], rect: CGRect(origin: cr.origin, size: CGSize(width: cr.width, height: min(cr.height, cs.height))), env: env, ctx: ctx)
            }
            return
        case "OutlineGroup":
            let kids = _flatten(n.children)
            var y = rect.minY
            var rects: [CGRect] = []
            for k in kids {
                let lvl = Int(_swDouble(k.props["outlineLevel"] ?? "0"))
                let indent = CGFloat(lvl) * 16
                let s = _measure(k, proposed: CGSize(width: max(0, rect.width - indent), height: -1), env: env)
                let r = CGRect(x: rect.minX + indent, y: y, width: max(0, rect.width - indent), height: s.height)
                if lvl > 0 {
                    ctx.drawText(">", at: CGPoint(x: rect.minX + indent - 12, y: y + 2), fontSize: 10, color: CGColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1))
                }
                rects.append(r)
                _draw(k, rect: r, env: env, ctx: ctx)
                y += s.height
            }
            n.childRects = rects
            return
        case "ViewRepresentable":
            // The representable's NSView is hosted by the AppKit tree
            // (_buildAppKitView); record it for observability and draw a
            // neutral placeholder box in the CGContext snapshot.
            let name = n.props["repr"] ?? "Representable"
            if !stats.representableCalls.contains(name) { stats.representableCalls.append(name) }
            if let v = n.nsView {
                ctx.setFillColor(CGColor(red: 0.93, green: 0.93, blue: 0.95, alpha: 1))
                ctx.fill(rect)
                _ = v
            }
            return
        case "PhaseAnimator", "KeyframeAnimator", "ToolbarItem", "ToolbarItemGroup", "Tab":
            let kids = _flatten(n.children)
            if let k = kids.last ?? kids.first {
                let s = _measure(k, proposed: CGSize(width: -1, height: -1), env: env)
                let r = CGRect(origin: rect.origin, size: CGSize(width: min(rect.width, s.width), height: min(rect.height, s.height)))
                _draw(k, rect: r, env: env, ctx: ctx)
            }
            return
        case "Table":
            let rows = Int(_swDouble(n.props["rows"] ?? "0"))
            let rh: CGFloat = 24
            ctx.setFillColor(CGColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1))
            ctx.fill(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rh))
            for i in 0..<rows {
                ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
                ctx.fill(CGRect(x: rect.minX, y: rect.minY + rh * CGFloat(i + 1), width: rect.width, height: rh))
                ctx.setStrokeColor(CGColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1))
                ctx.setLineWidth(1)
                ctx.stroke(CGRect(x: rect.minX, y: rect.minY + rh * CGFloat(i + 1), width: rect.width, height: rh))
            }
            stats.texts.append("[table:\(rows)]")
            return
        case "AsyncImage":
            let kids = _flatten(n.children)
            if let k = kids.first {
                let s = _measure(k, proposed: rect.size, env: env)
                _draw(k, rect: CGRect(origin: rect.origin, size: CGSize(width: min(rect.width, s.width), height: min(rect.height, s.height))), env: env, ctx: ctx)
            }
            return
        case "TimelineView":
            let child: _VNode
            if let b = n.timelineBuilder { child = b(Date(timeIntervalSince1970: 0)); n.children = [child] } else { child = n.children.first ?? _VNode(kind: "Empty") }
            _draw(child, rect: rect, env: env, ctx: ctx)
            return
        default:
            for c in _flatten(n.children) {
                let s = _measure(c, proposed: rect.size, env: env)
                _draw(c, rect: CGRect(origin: rect.origin, size: s), env: env, ctx: ctx)
            }
        }
    }
}
