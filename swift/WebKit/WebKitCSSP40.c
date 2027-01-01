/* P3.6: CSS block/inline/flex box layout + paint for WKWebView snapshots.
 *
 * A small, deterministic CSS box engine used by `-[WKWebView
 * takeSnapshotWithConfiguration:]` (replaces the earlier flat block-bar
 * renderer).  Understands:
 *   - block flow (div/p/h1..h6/header/footer/section/article/main/nav/aside/
 *     ul/li/pre/body) with margin/padding shorthand and longhands (px),
 *     border, width/height (px or %), background-color / bgcolor attribute,
 *     color (inherited; a box with only a background paints its text bar in
 *     the background colour — legacy snapshot behaviour).
 *   - inline elements (span/a/b/i/strong/em/code/small/mark/u/s) with their
 *     own color/background, flowing left-to-right and wrapping at the content
 *     right edge.  Text advance is ~6px per ASCII char (3px per space).
 *   - `display:flex` rows: children are laid out side by side (each child's
 *     declared width), container height = max child height (or explicit).
 *   - nested boxes: children lay out inside the parent's content box (after
 *     margin + border + padding).  `display:none` skips a subtree.
 * Layout runs twice (measure pass with px == NULL, then paint) so the
 * background/border is always painted under the children.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct CssNode {
    char tag[16];
    int isText;
    char *text;
    char style[512];
    struct CssNode **kids;
    int nkids, cap;
    struct CssNode *parent;
} CssNode;

static void css_push(CssNode *p, CssNode *k) {
    if (p->nkids == p->cap) {
        p->cap = p->cap ? p->cap * 2 : 4;
        p->kids = (CssNode **)realloc(p->kids, (size_t)p->cap * sizeof(CssNode *));
    }
    p->kids[p->nkids++] = k;
    k->parent = p;
}
static CssNode *css_alloc(const char *tag) {
    CssNode *n = (CssNode *)calloc(1, sizeof(CssNode));
    snprintf(n->tag, sizeof n->tag, "%s", tag);
    return n;
}
static void css_free(CssNode *n) {
    if (!n) return;
    for (int i = 0; i < n->nkids; i++) css_free(n->kids[i]);
    free(n->kids);
    free(n->text);
    free(n);
}

static unsigned long css_hex(const char *v) {
    while (*v == ' ' || *v == '#') v++;
    unsigned long x = 0; int n = 0;
    for (; n < 6; n++) {
        char c = v[n]; int d;
        if (c >= '0' && c <= '9') d = c - '0';
        else if (c >= 'a' && c <= 'f') d = c - 'a' + 10;
        else if (c >= 'A' && c <= 'F') d = c - 'A' + 10;
        else break;
        x = (x << 4) | (unsigned long)d;
    }
    if (n == 3) {
        unsigned long r = (x >> 8) & 0xf, g = (x >> 4) & 0xf, b = x & 0xf;
        return (r << 20) | (g << 12) | (b << 4);
    }
    return x & 0xffffff;
}

/* Find `key:` at a property boundary; returns value span. */
static int css_find_prop(const char *style, const char *key, const char **val, size_t *vlen) {
    if (!style) return 0;
    size_t kl = strlen(key);
    const char *p = style;
    while ((p = strstr(p, key)) != NULL) {
        int at_start = (p == style) || (p[-1] == ';' || p[-1] == ' ' || p[-1] == '\t');
        if (at_start && p[kl] == ':') {
            const char *v = p + kl + 1;
            while (*v == ' ' || *v == '\t') v++;
            const char *e = v;
            while (*e && *e != ';') e++;
            *val = v; *vlen = (size_t)(e - v);
            return 1;
        }
        p += kl;
    }
    return 0;
}
static int css_len_val(const char *v, size_t vl, int ref, int *ok) {
    int x = 0, any = 0; size_t i = 0;
    while (i < vl && v[i] >= '0' && v[i] <= '9') { x = x * 10 + (v[i] - '0'); i++; any = 1; }
    *ok = any;
    if (!any) return 0;
    if (i < vl && v[i] == '%') return ref * x / 100;
    return x;
}
static int css_px_prop(const char *style, const char *key, int def) {
    const char *v; size_t vl;
    if (!css_find_prop(style, key, &v, &vl)) return def;
    if (vl >= 4 && strncmp(v, "none", 4) == 0) return 0;
    if (vl >= 4 && strncmp(v, "auto", 4) == 0) return def;
    int ok = 0; int x = css_len_val(v, vl, 0, &ok);
    return ok ? x : def;
}
static void css_shorthand(const char *style, const char *key, int side[4], int defval) {
    side[0] = side[1] = side[2] = side[3] = defval;
    const char *v; size_t vl;
    if (!css_find_prop(style, key, &v, &vl)) return;
    int vals[4] = {0, 0, 0, 0}; int n = 0;
    size_t i = 0;
    while (i < vl && n < 4) {
        while (i < vl && (v[i] == ' ' || v[i] == '\t')) i++;
        if (i >= vl) break;
        if (strncmp(v + i, "auto", 4) == 0 && (i + 4 >= vl || v[i + 4] == ' ')) { vals[n++] = 0; i += 4; continue; }
        if (v[i] < '0' || v[i] > '9') break;
        int x = 0;
        while (i < vl && v[i] >= '0' && v[i] <= '9') { x = x * 10 + (v[i] - '0'); i++; }
        while (i < vl && (v[i] == 'p' || v[i] == 'x' || v[i] == '%')) i++;
        vals[n++] = x;
    }
    if (n == 1) { side[0] = side[1] = side[2] = side[3] = vals[0]; }
    else if (n == 2) { side[0] = side[2] = vals[0]; side[1] = side[3] = vals[1]; }
    else if (n == 3) { side[0] = vals[0]; side[1] = side[3] = vals[1]; side[2] = vals[2]; }
    else if (n == 4) { for (int k = 0; k < 4; k++) side[k] = vals[k]; }
}
static int css_color_prop(const char *style, const char *key, int *r, int *g, int *b) {
    const char *v; size_t vl;
    if (!css_find_prop(style, key, &v, &vl)) return 0;
    if (vl > 0 && v[0] == '#') {
        unsigned long x = css_hex(v + 1);
        *r = (int)((x >> 16) & 0xff); *g = (int)((x >> 8) & 0xff); *b = (int)(x & 0xff);
        return 1;
    }
    if (vl >= 4 && strncmp(v, "rgb(", 4) == 0) {
        int rr = 0, gg = 0, bb = 0;
        sscanf(v + 4, "%d,%d,%d", &rr, &gg, &bb);
        *r = rr; *g = gg; *b = bb; return 1;
    }
    if (vl >= 3 && strncmp(v, "red", 3) == 0) { *r = 255; *g = 0; *b = 0; return 1; }
    if (vl >= 5 && strncmp(v, "green", 5) == 0) { *r = 0; *g = 128; *b = 0; return 1; }
    if (vl >= 4 && strncmp(v, "blue", 4) == 0) { *r = 0; *g = 0; *b = 255; return 1; }
    if (vl >= 5 && strncmp(v, "black", 5) == 0) { *r = 0; *g = 0; *b = 0; return 1; }
    if (vl >= 5 && strncmp(v, "white", 5) == 0) { *r = 255; *g = 255; *b = 255; return 1; }
    return 0;
}

static int css_is_void_tag(const char *t) {
    return !strcmp(t, "br") || !strcmp(t, "img") || !strcmp(t, "meta") || !strcmp(t, "link") ||
           !strcmp(t, "input") || !strcmp(t, "hr");
}
static int css_is_inline_tag(const char *t) {
    return !strcmp(t, "span") || !strcmp(t, "a") || !strcmp(t, "b") || !strcmp(t, "i") ||
           !strcmp(t, "strong") || !strcmp(t, "em") || !strcmp(t, "code") || !strcmp(t, "small") ||
           !strcmp(t, "mark") || !strcmp(t, "u") || !strcmp(t, "s") || !strcmp(t, "br");
}

static CssNode *css_parse(const char *h) {
    CssNode *root = css_alloc("#root");
    CssNode *cur = root;
    const char *p = h;
    while (*p) {
        if (*p == '<') {
            if (strncmp(p, "<!--", 4) == 0) {
                const char *e = strstr(p + 4, "-->");
                if (!e) break;
                p = e + 3; continue;
            }
            if (strncmp(p, "<!", 2) == 0) {
                const char *e = strchr(p, '>');
                if (!e) break;
                p = e + 1; continue;
            }
            const char *gt = strchr(p, '>');
            if (!gt) break;
            char tagbuf[1024];
            size_t tl = (size_t)(gt - p - 1);
            if (tl >= sizeof tagbuf) tl = sizeof tagbuf - 1;
            memcpy(tagbuf, p + 1, tl); tagbuf[tl] = 0;
            p = gt + 1;
            char *s = tagbuf;
            while (*s == ' ' || *s == '\n' || *s == '\t') s++;
            if (*s == '/') {
                char name[16] = {0}; int k = 0;
                s++;
                while (*s && *s != ' ' && *s != '\n' && *s != '\t' && k < 15) name[k++] = (char)tolower((unsigned char)*s++);
                CssNode *w = cur;
                while (w && w != root && strcmp(w->tag, name) != 0) w = w->parent;
                if (w && w != root) cur = w->parent;
                continue;
            }
            char name[16] = {0}; int k = 0;
            while (*s && *s != ' ' && *s != '/' && *s != '\n' && *s != '\t' && k < 15) name[k++] = (char)tolower((unsigned char)*s++);
            if (!name[0]) continue;
            int selfclose = (s[0] && s[strlen(s) - 1] == '/') || css_is_void_tag(name);
            if (!strcmp(name, "style") || !strcmp(name, "script")) {
                char pat[24]; snprintf(pat, sizeof pat, "</%s", name);
                const char *e = strstr(p, pat);
                if (!e) { p += strlen(p); break; }
                const char *e2 = strchr(e, '>');
                p = e2 ? e2 + 1 : e + strlen(e);
                continue;
            }
            CssNode *n = css_alloc(name);
            /* attributes: style, bgcolor */
            const char *st = strstr(s, "style=");
            if (st) {
                const char *q = strchr(st, '"'); if (!q) q = strchr(st, '\'');
                if (q) {
                    char qc = *q; const char *e = strchr(q + 1, qc);
                    if (e) {
                        size_t sl = (size_t)(e - q - 1);
                        if (sl >= sizeof n->style) sl = sizeof n->style - 1;
                        memcpy(n->style, q + 1, sl); n->style[sl] = 0;
                    }
                }
            }
            const char *bg = strstr(s, "bgcolor=");
            if (bg) {
                const char *q = strchr(bg, '"'); if (!q) q = strchr(bg, '\'');
                if (q) {
                    unsigned long v = css_hex(q + 1) & 0xffffff;
                    if (!strstr(n->style, "background-color")) {
                        size_t cur_l = strlen(n->style);
                        char tmp[64];
                        snprintf(tmp, sizeof tmp, "background-color:#%06lx", v);
                        if (cur_l + strlen(tmp) + 2 < sizeof n->style) {
                            if (cur_l) strcat(n->style, ";");
                            strcat(n->style, tmp);
                        }
                    }
                }
            }
            css_push(cur, n);
            if (!selfclose) cur = n;
        } else {
            const char *lt = strchr(p, '<');
            const char *e = lt ? lt : p + strlen(p);
            size_t tl = (size_t)(e - p);
            if (tl > 0) {
                char *txt = (char *)malloc(tl + 1);
                memcpy(txt, p, tl); txt[tl] = 0;
                char *out = txt; const char *in = txt;
                while (*in) {
                    if (strncmp(in, "&amp;", 5) == 0) { *out++ = '&'; in += 5; }
                    else if (strncmp(in, "&lt;", 4) == 0) { *out++ = '<'; in += 4; }
                    else if (strncmp(in, "&gt;", 4) == 0) { *out++ = '>'; in += 4; }
                    else if (strncmp(in, "&nbsp;", 6) == 0) { *out++ = ' '; in += 6; }
                    else *out++ = *in++;
                }
                *out = 0;
                const char *q = txt;
                while (*q == ' ' || *q == '\n' || *q == '\r' || *q == '\t') q++;
                if (*q) {
                    CssNode *t = css_alloc("#text");
                    t->isText = 1;
                    t->text = txt;
                    css_push(cur, t);
                } else free(txt);
            }
            p = e;
        }
    }
    return root;
}

/* ---- layout/paint -------------------------------------------------------- */
typedef struct {
    unsigned char *px;   /* NULL in the measure pass */
    int W, H;
} CssCanvas;
typedef struct { int r, g, b, has; } CssColor;

static void css_fill(CssCanvas *c, int x0, int y0, int x1, int y1, int r, int g, int b) {
    if (!c->px) return;
    if (x0 < 0) x0 = 0;
    if (y0 < 0) y0 = 0;
    if (x1 > c->W) x1 = c->W;
    if (y1 > c->H) y1 = c->H;
    for (int y = y0; y < y1; y++)
        for (int x = x0; x < x1; x++) {
            unsigned char *q = c->px + ((size_t)y * c->W + x) * 4;
            q[0] = (unsigned char)r; q[1] = (unsigned char)g; q[2] = (unsigned char)b; q[3] = 255;
        }
}

static int css_is_flex(const char *style) {
    const char *v; size_t vl;
    if (!css_find_prop(style, "display", &v, &vl)) return 0;
    return vl >= 4 && strncmp(v, "flex", 4) == 0;
}
static int css_is_none(const char *style) {
    const char *v; size_t vl;
    if (!css_find_prop(style, "display", &v, &vl)) return 0;
    return vl >= 4 && strncmp(v, "none", 4) == 0;
}
static int css_border_w(const char *style) {
    const char *v; size_t vl;
    if (!css_find_prop(style, "border", &v, &vl)) return css_px_prop(style, "border-width", 0);
    int x = 0, any = 0;
    for (size_t i = 0; i < vl; i++) {
        if (v[i] >= '0' && v[i] <= '9') { x = x * 10 + (v[i] - '0'); any = 1; }
        else break;
    }
    return any ? x : 0;
}
static int css_border_color(const char *style, CssColor *out) {
    const char *v; size_t vl;
    if (!css_find_prop(style, "border", &v, &vl)) return 0;
    for (size_t i = 0; i < vl; i++) if (v[i] == '#') {
        unsigned long x = css_hex(v + i + 1);
        out->r = (int)((x >> 16) & 0xff); out->g = (int)((x >> 8) & 0xff); out->b = (int)(x & 0xff); out->has = 1;
        return 1;
    }
    if (css_color_prop(style, "border-color", &out->r, &out->g, &out->b)) { out->has = 1; return 1; }
    return 0;
}

static int css_text_advance(const char *s, const char *e) {
    int w = 0;
    for (const char *q = s; q < e; q++) {
        unsigned char ch = (unsigned char)*q;
        if (ch == ' ' || ch == '\n' || ch == '\t' || ch == '\r') w += 3;
        else if (ch < 0x80) w += 6;
        else if ((ch & 0xc0) == 0x80) { /* continuation byte */ }
        else w += 8;
    }
    return w;
}
static int css_text_width(const char *s) {
    if (!s) return 0;
    return css_text_advance(s, s + strlen(s));
}

static void css_emit_text(CssCanvas *cv, const char *txt, int x0, int *curx, int *cury, int right, int line_h, CssColor col) {
    const char *s = txt;
    while (*s) {
        while (*s == ' ') s++;
        if (!*s) break;
        const char *e = s;
        while (*e && *e != ' ' && *e != '\n') e++;
        int w = css_text_advance(s, e);
        if (*curx > x0 && *curx + w > right) { *curx = x0; *cury += line_h; }
        if (col.has) css_fill(cv, *curx, *cury + 2, *curx + w, *cury + 10, col.r, col.g, col.b);
        *curx += w + 3;
        s = e;
        if (*s == '\n') { *curx = x0; *cury += line_h; s++; }
    }
}

static int css_layout_block(CssNode *n, CssCanvas *cv, int x, int y, int avail_w, CssColor inherited, int depth);
static int css_layout_children(CssNode *n, CssCanvas *cv, int cx, int cy, int cw, CssColor inherited, int depth);

/* Flow the inline children (text + inline elements) starting at (cx, cy). */
static int css_layout_inline(CssNode *n, CssCanvas *cv, int cx, int cy, int cw, int first, CssColor inherited, int depth) {
    int line_h = 14;
    int curx = cx, cury = cy;
    int maxy = cy;
    int nk = n->nkids;
    for (int i = first; i < nk; i++) {
        CssNode *k = n->kids[i];
        if (k->isText) {
            css_emit_text(cv, k->text, cx, &curx, &cury, cx + cw, line_h, inherited);
            if (cury + line_h > maxy) maxy = cury + line_h;
            continue;
        }
        if (!css_is_inline_tag(k->tag)) continue;
        if (!strcmp(k->tag, "br")) { curx = cx; cury += line_h; if (cury + 1 > maxy) maxy = cury; continue; }
        CssColor col = inherited;
        int sr, sg, sb;
        int has_col = css_color_prop(k->style, "color", &sr, &sg, &sb);
        int has_bg = css_color_prop(k->style, "background-color", &sr, &sg, &sb);
        int bgr = 0, bgg = 0, bgb = 0;
        if (has_bg) { bgr = sr; bgg = sg; bgb = sb; if (!has_col && !col.has) { col.r = bgr; col.g = bgg; col.b = bgb; col.has = 1; } }
        if (has_col) { col.r = sr; col.g = sg; col.b = sb; col.has = 1; }
        /* measure the inline run: text + nested inline children */
        int w = 0;
        for (int j = 0; j < k->nkids; j++) {
            CssNode *t = k->kids[j];
            if (t->isText) w += css_text_width(t->text) + 3;
            else if (!t->isText && css_is_inline_tag(t->tag)) {
                for (int m = 0; m < t->nkids; m++) if (t->kids[m]->isText) w += css_text_width(t->kids[m]->text) + 3;
                if (!t->nkids) w += 12;
            } else if (!t->isText) w += 12;
        }
        if (w > cw) w = cw;
        if (curx > cx && curx + w > cx + cw) { curx = cx; cury += line_h; }
        int bx = curx, by = cury;
        if (has_bg) css_fill(cv, bx, by, bx + w, by + line_h, bgr, bgg, bgb);
        for (int j = 0; j < k->nkids; j++) {
            CssNode *t = k->kids[j];
            if (t->isText) css_emit_text(cv, t->text, cx, &curx, &cury, cx + cw, line_h, col);
            else if (css_is_inline_tag(t->tag)) {
                CssColor col2 = col;
                int cr, cg, cb;
                if (css_color_prop(t->style, "color", &cr, &cg, &cb)) { col2.r = cr; col2.g = cg; col2.b = cb; col2.has = 1; }
                for (int m = 0; m < t->nkids; m++) if (t->kids[m]->isText) css_emit_text(cv, t->kids[m]->text, cx, &curx, &cury, cx + cw, line_h, col2);
            }
        }
        (void)bx; (void)by;
        if (cury + line_h > maxy) maxy = cury + line_h;
    }
    return maxy - cy;
}

/* Lay out a node's children: inline runs flow; block/flex children stack. */
static int css_layout_children(CssNode *n, CssCanvas *cv, int cx, int cy, int cw, CssColor inherited, int depth) {
    int y = cy;
    int i = 0;
    int nk = n->nkids;
    while (i < nk) {
        CssNode *k = n->kids[i];
        if (k->isText || (css_is_inline_tag(k->tag) && !css_is_flex(k->style))) {
            /* collect the maximal inline run */
            int j = i;
            while (j < nk) {
                CssNode *c = n->kids[j];
                if (c->isText || (css_is_inline_tag(c->tag) && !css_is_flex(c->style))) j++;
                else break;
            }
            /* run = [i, j): lay out as a synthetic inline sequence */
            int run_h = 0;
            {
                int line_h = 14, curx = cx, cury = y, maxy = y;
                for (int m = i; m < j; m++) {
                    CssNode *c = n->kids[m];
                    if (c->isText) {
                        css_emit_text(cv, c->text, cx, &curx, &cury, cx + cw, line_h, inherited);
                        if (cury + line_h > maxy) maxy = cury + line_h;
                    } else {
                        if (!strcmp(c->tag, "br")) { curx = cx; cury += line_h; if (cury > maxy) maxy = cury; continue; }
                        CssColor col = inherited;
                        int sr, sg, sb;
                        int has_col = css_color_prop(c->style, "color", &sr, &sg, &sb);
                        int has_bg = css_color_prop(c->style, "background-color", &sr, &sg, &sb);
                        int bgr = 0, bgg = 0, bgb = 0;
                        if (has_bg) { bgr = sr; bgg = sg; bgb = sb; if (!has_col && !col.has) { col.r = bgr; col.g = bgg; col.b = bgb; col.has = 1; } }
                        if (has_col) { col.r = sr; col.g = sg; col.b = sb; col.has = 1; }
                        int w = 0;
                        for (int q = 0; q < c->nkids; q++) {
                            CssNode *t = c->kids[q];
                            if (t->isText) w += css_text_width(t->text) + 3;
                            else if (!t->isText && css_is_inline_tag(t->tag)) {
                                for (int mm = 0; mm < t->nkids; mm++) if (t->kids[mm]->isText) w += css_text_width(t->kids[mm]->text) + 3;
                                if (!t->nkids) w += 12;
                            } else if (!t->isText) w += 12;
                        }
                        if (w > cw) w = cw;
                        if (curx > cx && curx + w > cx + cw) { curx = cx; cury += line_h; }
                        int bx = curx, by = cury;
                        if (has_bg) css_fill(cv, bx, by, bx + w, by + line_h, bgr, bgg, bgb);
                        for (int q = 0; q < c->nkids; q++) {
                            CssNode *t = c->kids[q];
                            if (t->isText) css_emit_text(cv, t->text, cx, &curx, &cury, cx + cw, line_h, col);
                            else if (css_is_inline_tag(t->tag)) {
                                CssColor col2 = col;
                                int cr, cg, cb;
                                if (css_color_prop(t->style, "color", &cr, &cg, &cb)) { col2.r = cr; col2.g = cg; col2.b = cb; col2.has = 1; }
                                for (int mm = 0; mm < t->nkids; mm++) if (t->kids[mm]->isText) css_emit_text(cv, t->kids[mm]->text, cx, &curx, &cury, cx + cw, line_h, col2);
                            }
                        }
                        if (cury + line_h > maxy) maxy = cury + line_h;
                    }
                }
                run_h = maxy - y;
            }
            y += run_h;
            i = j;
            continue;
        }
        int oh = css_layout_block(k, cv, cx, y, cw, inherited, depth + 1);
        y += oh;
        i++;
    }
    return y - cy;
}

static int css_paint_children(CssNode *n, CssCanvas *cv, int cx, int cy, int cw, CssColor inherited, int depth) {
    return css_layout_children(n, cv, cx, cy, cw, inherited, depth);
}

static int css_layout_block(CssNode *n, CssCanvas *cv, int x, int y, int avail_w, CssColor inherited, int depth) {
    if (depth > 24) return 0;
    if (css_is_none(n->style)) return 0;
    int m[4], p[4];
    css_shorthand(n->style, "margin", m, 0);
    css_shorthand(n->style, "padding", p, 0);
    int v;
    if ((v = css_px_prop(n->style, "margin-top", -100000)) != -100000) m[0] = v;
    if ((v = css_px_prop(n->style, "margin-right", -100000)) != -100000) m[1] = v;
    if ((v = css_px_prop(n->style, "margin-bottom", -100000)) != -100000) m[2] = v;
    if ((v = css_px_prop(n->style, "margin-left", -100000)) != -100000) m[3] = v;
    if ((v = css_px_prop(n->style, "padding-top", -100000)) != -100000) p[0] = v;
    if ((v = css_px_prop(n->style, "padding-right", -100000)) != -100000) p[1] = v;
    if ((v = css_px_prop(n->style, "padding-bottom", -100000)) != -100000) p[2] = v;
    if ((v = css_px_prop(n->style, "padding-left", -100000)) != -100000) p[3] = v;

    int bw = css_border_w(n->style);
    int has_w = 0, w = 0;
    {
        const char *wv; size_t wl;
        if (css_find_prop(n->style, "width", &wv, &wl)) {
            int ok = 0; int x2 = css_len_val(wv, wl, avail_w, &ok);
            if (ok) { w = x2; has_w = 1; }
        }
    }
    int box_w = has_w ? w + p[1] + p[3] + bw * 2 : avail_w - m[3] - m[1];
    if (box_w > avail_w - m[3] - m[1]) box_w = avail_w - m[3] - m[1];
    if (box_w < 0) box_w = 0;
    int content_w = box_w - p[1] - p[3] - bw * 2;
    if (content_w < 0) content_w = 0;

    int has_h = 0, ch = 0;
    {
        const char *hv; size_t hl;
        if (css_find_prop(n->style, "height", &hv, &hl)) {
            int ok = 0; int x2 = css_len_val(hv, hl, 0, &ok);
            if (ok) { ch = x2; has_h = 1; }
        }
    }
    int box_x = x + m[3];
    int box_y = y + m[0];
    int content_x = box_x + bw + p[3];
    int content_y = box_y + bw + p[0];

    CssColor text = inherited;
    int cr = 0, cg = 0, cb = 0;
    int has_color = css_color_prop(n->style, "color", &cr, &cg, &cb);
    int bgr = 0, bgg = 0, bgb = 0;
    int has_bg = css_color_prop(n->style, "background-color", &bgr, &bgg, &bgb);
    if (has_bg && !has_color && !text.has) { text.r = bgr; text.g = bgg; text.b = bgb; text.has = 1; }
    if (has_color) { text.r = cr; text.g = cg; text.b = cb; text.has = 1; }

    int flex = css_is_flex(n->style);
    int flex_col = 0;
    if (flex) {
        const char *v2; size_t vl2;
        if (css_find_prop(n->style, "flex-direction", &v2, &vl2) && vl2 >= 6 && strncmp(v2, "column", 6) == 0) flex_col = 1;
    }

    /* --- measure children (scratch canvas, px == NULL) --- */
    CssCanvas scratch = { NULL, cv->W, cv->H };
    int measured_h = 0;
    if (has_h) {
        measured_h = ch;
    } else if (flex && !flex_col) {
        int maxh = 0;
        for (int i = 0; i < n->nkids; i++) {
            CssNode *k = n->kids[i];
            if (k->isText || css_is_inline_tag(k->tag)) continue;
            if (css_is_none(k->style)) continue;
            int cw_i = content_w;
            const char *wv; size_t wl;
            if (css_find_prop(k->style, "width", &wv, &wl)) { int ok = 0; int x2 = css_len_val(wv, wl, content_w, &ok); if (ok) cw_i = x2; }
            int h = css_layout_block(k, &scratch, 0, 0, cw_i, text, depth + 1);
            if (h > maxh) maxh = h;
        }
        measured_h = maxh;
    } else {
        measured_h = css_layout_children(n, &scratch, 0, 0, content_w, text, depth);
    }
    int content_h = measured_h;
    int box_h = has_h ? ch + p[0] + p[2] + bw * 2 : content_h + p[0] + p[2] + bw * 2;

    /* --- paint: background, border, then children --- */
    int is_rootish = !strcmp(n->tag, "#root") || !strcmp(n->tag, "html") || !strcmp(n->tag, "body");
    if (has_bg && !is_rootish) css_fill(cv, box_x, box_y, box_x + box_w, box_y + box_h, bgr, bgg, bgb);
    if (bw > 0 && !is_rootish) {
        CssColor bc; memset(&bc, 0, sizeof bc);
        if (!css_border_color(n->style, &bc)) { bc.r = 0; bc.g = 0; bc.b = 0; }
        css_fill(cv, box_x, box_y, box_x + box_w, box_y + bw, bc.r, bc.g, bc.b);
        css_fill(cv, box_x, box_y + box_h - bw, box_x + box_w, box_y + box_h, bc.r, bc.g, bc.b);
        css_fill(cv, box_x, box_y, box_x + bw, box_y + box_h, bc.r, bc.g, bc.b);
        css_fill(cv, box_x + box_w - bw, box_y, box_x + box_w, box_y + box_h, bc.r, bc.g, bc.b);
    }
    if (flex && !flex_col && !is_rootish) {
        int fx = content_x;
        for (int i = 0; i < n->nkids; i++) {
            CssNode *k = n->kids[i];
            if (k->isText) continue;
            int cw_i = content_w;
            const char *wv; size_t wl;
            if (css_find_prop(k->style, "width", &wv, &wl)) { int ok = 0; int x2 = css_len_val(wv, wl, content_w, &ok); if (ok) cw_i = x2; }
            int m2[4]; css_shorthand(k->style, "margin", m2, 0);
            int need = cw_i + m2[1] + m2[3];
            int avail = (content_x + content_w) - fx;
            if (avail <= 0) break;
            (void)css_layout_block(k, cv, fx, content_y, need > avail ? avail : need, text, depth + 1);
            fx += cw_i + m2[1] + m2[3];
        }
    } else if (is_rootish || !flex || flex_col) {
        css_paint_children(n, cv, content_x, content_y, content_w, text, depth);
    }
    return m[0] + box_h + m[2];
}

/* Entry point used by WKWebView snapshot. */
void dw_css40_render(const char *html, unsigned char *px, int W, int H) {
    if (!html || !px || W <= 0 || H <= 0) return;
    CssNode *root = css_parse(html);
    if (!root) return;
    CssCanvas cv = { px, W, H };
    CssColor def; memset(&def, 0, sizeof def);
    CssNode *body = NULL;
    for (int i = 0; i < root->nkids; i++) {
        CssNode *k = root->kids[i];
        if (!k->isText && !strcmp(k->tag, "body")) { body = k; break; }
        if (!k->isText && !strcmp(k->tag, "html")) {
            for (int j = 0; j < k->nkids; j++) {
                CssNode *h = k->kids[j];
                if (!h->isText && !strcmp(h->tag, "body")) { body = h; break; }
            }
            if (body) break;
        }
    }
    if (body) {
        /* body is treated as the viewport: no own background paint (the
           snapshot canvas already has the page background + title bar) */
        int m[4], p[4];
        css_shorthand(body->style, "margin", m, 0);
        css_shorthand(body->style, "padding", p, 0);
        int bw = css_border_w(body->style);
        CssColor text = def;
        int cr, cg, cb;
        if (css_color_prop(body->style, "color", &cr, &cg, &cb)) { text.r = cr; text.g = cg; text.b = cb; text.has = 1; }
        css_paint_children(body, &cv, m[3] + bw + p[3], m[0] + bw + p[0], W - m[3] - m[1] - bw * 2 - p[1] - p[3], text, 0);
    } else {
        css_paint_children(root, &cv, 0, 0, W, def, 0);
    }
    css_free(root);
}
