/* Altar Text treatments (test build): 30 animated text treatments drawn on a 2D canvas, then passed through a WebGL shader
   that does the fluid on and off animations. The flow is curl-noise advection: it moves like smoke, ink and water, and it's
   exact math of (position, progress), so it can be scrubbed and rendered frame by frame. It is not a physics simulation. */
(function () {
  "use strict";
  var TAU = Math.PI * 2;
  function hash(n) { var x = Math.sin(n * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); }
  function clamp(v, a, b) { return v < a ? a : v > b ? b : v; }
  function smooth(a, b, x) { var t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); }

  // ---- text helpers: every glyph and repeated line is cached as an image, so thousands of words stay smooth
  function Kit(ctx, e) { this.c = ctx; this.e = e; this.g = {}; this.st = {}; this.gn = 0; this.sn = 0; }
  Kit.prototype.font = function (px) { var f = this.e.fontSpec; return (f[2] ? f[2] + " " : "") + f[1] + " " + px + 'px "' + f[0] + '", Georgia, serif'; };
  Kit.prototype.glyph = function (ch, px, color) {
    var k = ch + "|" + Math.round(px) + "|" + color + "|" + this.e.fontKey, o = this.g[k]; if (o) return o; if (++this.gn > 1200) { this.g = {}; this.gn = 0; }
    var cv = document.createElement("canvas"), x = cv.getContext("2d"), f = this.font(px); x.font = f; var w = Math.max(1, x.measureText(ch).width), pad = Math.ceil(px * 0.3);
    cv.width = Math.ceil(w + pad * 2); cv.height = Math.ceil(px * 1.7); x = cv.getContext("2d"); x.font = f; x.textBaseline = "alphabetic"; x.fillStyle = color; x.fillText(ch, pad, px * 1.2);
    o = this.g[k] = { cv: cv, w: w, pad: pad, base: px * 1.2, ch: ch, px: px, col: color }; return o;
  };
  Kit.prototype.strip = function (text, px, color, gap) {
    var tr = (this.tk || 0) * px, ch = Array.from(text), k = text + "|" + Math.round(px) + "|" + color + "|" + gap + "|" + this.e.fontKey + "|" + tr.toFixed(1), o = this.st[k]; if (o) return o; if (++this.sn > 300) { this.st = {}; this.sn = 0; }
    var x = document.createElement("canvas").getContext("2d"), f = this.font(px); x.font = f; var w = Math.ceil(x.measureText(text).width + gap + (tr ? tr * ch.length : 0)), cv = document.createElement("canvas");
    cv.width = Math.max(2, w); cv.height = Math.ceil(px * 1.6); x = cv.getContext("2d"); x.font = f; x.textBaseline = "alphabetic"; x.fillStyle = color;
    if (!tr) x.fillText(text, 0, px * 1.18); else for (var i = 0, xx = 0; i < ch.length; i++) { x.fillText(ch[i], xx, px * 1.18); xx += x.measureText(ch[i]).width + tr; }   // Spacing (see tracked())
    o = this.st[k] = { cv: cv, w: w, h: cv.height, base: px * 1.18 }; return o;
  };
  // When a repeated line's words change (a new lyric), its copies keep their place: the copy nearest the middle starts
  // exactly where it was, so the words change and the motion carries on (otherwise every row jumps by the new width).
  // Rows are told apart by draw order within a frame; each remembers its current and previous words.
  Kit.prototype.keep = function (kind, txt, L, off, X, mid) {
    if (this._pe !== this.e) { this._pe = this.e; this._pn = 0; }
    var R = this.ph || (this.ph = {}), key = kind + this._pn++, r = R[key] || (R[key] = { by: {}, last: null }), sh = r.by[txt];
    if (sh == null) {
      sh = 0; var l = r.last;
      if (l) { var o1 = (((off + l.sh) % l.L) + l.L) % l.L, s1 = X - o1 + Math.round((mid - (X - o1)) / l.L) * l.L; sh = X - s1 - off; }
      r.by = {}; if (l) r.by[l.txt] = l.sh; r.by[txt] = sh;
    }
    r.last = { txt: txt, sh: sh, L: L };
    return (((off + sh) % L) + L) % L;
  };
  // one cached glyph with its box's top-left at (x, y) in the current transform. Altar Live's canvas bridge draws it as type
  // (CoreText is far faster than resampling a rotated image there); browsers draw the cached image.
  Kit.prototype.put = function (G, x, y) {
    var c = this.c;
    if (c.__vectorText) { c.font = this.font(G.px); c.fillStyle = G.col; c.textBaseline = "alphabetic"; c.textAlign = "left"; c.fillText(G.ch, x + G.pad, y + G.base); }
    else c.drawImage(G.cv, x, y);
  };
  // a line repeated across a width, sliding by `off`; y is the text baseline
  Kit.prototype.row = function (text, y, px, off, alpha, color, W, x0) {
    var s = this.strip(text, px, color || this.e.fg, px * 0.45), c = this.c, W2 = W || this.e.W, X = x0 || 0, o = this.keep("r", text + "|" + Math.round(px), s.w, off, X, X + W2 / 2);
    c.globalAlpha = alpha == null ? 1 : alpha;
    for (var x = X - o; x < X + W2; x += s.w) c.drawImage(s.cv, x, y - s.base);
    c.globalAlpha = 1;
  };
  // letters along a path: pt(s) returns [x, y, angle]; s runs from a to b
  Kit.prototype.along = function (text, px, pt, a, b, alpha, color, off, track) {
    off = off || 0; var c = this.c, col = color || this.e.fg, adv = [], tot = 0, i, tr = ((track || 0) + (this.tk || 0)) * px, chars = text.split("");
    for (i = 0; i < chars.length; i++) { var g = this.glyph(chars[i], px, col); adv.push(g.w + tr); tot += g.w + tr; }
    if (!tot) return; var s = a - this.keep("a", text + "|" + Math.round(px), tot, off, a, (a + b) / 2), n = 0; c.globalAlpha = alpha == null ? 1 : alpha;
    while (s < b && n++ < 4000) { for (i = 0; i < chars.length && s < b; i++) { if (s >= a - px) { var q = pt(s + adv[i] / 2); if (q) { var G = this.glyph(chars[i], px, col); c.setTransform(q[3] || this.e.k, 0, 0, q[3] || this.e.k, q[0] * this.e.k, q[1] * this.e.k); c.rotate(q[2]); c.translate(-G.w / 2 - G.pad, -G.base + px * 0.34); if (q[4] != null) c.globalAlpha = q[4] * (alpha == null ? 1 : alpha); this.put(G, 0, 0); } } s += adv[i]; } }
    c.setTransform(this.e.k, 0, 0, this.e.k, 0, 0); c.globalAlpha = 1;
  };
  // the ink box of a word at 100px: lets big words center on their letters, not the line box
  Kit.prototype.ink = function (t) { var x = this.c; x.save(); x.font = this.font(100); var m = x.measureText(t); x.restore(); return { l: m.actualBoundingBoxLeft, r: m.actualBoundingBoxRight, a: m.actualBoundingBoxAscent, d: m.actualBoundingBoxDescent, w: m.width }; };
  Kit.prototype.fit = function (t, fw, fh) { var m = this.ink(t); return Math.min(fw * this.e.W / Math.max(1, m.l + m.r), fh * this.e.H / Math.max(1, m.a + m.d)) * this.e.size * 100; };
  Kit.prototype.big = function (t, px, x, y, color, alpha) { var c = this.c, m = this.ink(t), k = px / 100; c.font = this.font(px); c.textBaseline = "alphabetic"; c.fillStyle = color || this.e.fg; c.globalAlpha = alpha == null ? 1 : alpha; c.fillText(t, x + (m.l - m.r) / 2 * k, y + (m.a - m.d) / 2 * k); c.globalAlpha = 1; };
  Kit.prototype.chars = function (t, px, track) { var c = this.c, out = [], x = 0, a = t.split(""); c.save(); c.font = this.font(px); track = (track || 0) + (this.tk || 0); for (var i = 0; i < a.length; i++) { var w = c.measureText(a[i]).width; out.push({ ch: a[i], x: x, w: w }); x += w + track * px; } c.restore(); return { list: out, w: x - track * px }; };
  function word(e, hold) { var L = e.lines; return L[Math.floor(e.t / (hold || 2.4)) % L.length]; }
  function all(e) { return e.lines.join("  ·  "); }

  // ---- the 30 treatments. e: W, H, t (seconds, follows Speed), lines, size, dens, amt (0..1), space, fg, ac
  var T = [];
  // Spacing on every treatment (Matthew, 2026-11-12: "spacing slider inside of treatments in Live is broken": only a few
  // treatments read it). A treatment that doesn't use e.space gets letter spacing from it: 50 = as drawn, 0 = tighter,
  // 100 = wider (a third of an em either way). Text the treatment draws itself is spaced letter by letter (keeping its
  // alignment, and measureText counts the spacing so its centring stays right); Kit's strips, letters-along-a-path and
  // character layouts add it to their own advance.
  function tracked(draw) {
    return function (K, e) {
      var c = K.c, tk = (e.space - 0.5) * 0.66; K.tk = Math.abs(tk) < 0.004 ? 0 : tk; if (!K.tk) return draw(K, e);
      var F = c.fillText, S = c.strokeText, M = c.measureText, px = function () { var m = /([\d.]+)px/.exec(c.font); return m ? +m[1] : 16; };
      var spaced = function (D, t, x, y) { var a = Array.from(String(t)); if (a.length < 2) return D.call(c, t, x, y);
        var tr = tk * px(), al = c.textAlign, ws = [], tot = 0, i; for (i = 0; i < a.length; i++) { ws.push(M.call(c, a[i]).width); tot += ws[i]; } tot += tr * (a.length - 1);
        var x0 = al === "center" ? x - tot / 2 : (al === "right" || al === "end") ? x - tot : x; c.textAlign = "left";
        for (i = 0; i < a.length; i++) { D.call(c, a[i], x0, y); x0 += ws[i] + tr; } c.textAlign = al; };
      c.fillText = function (t, x, y) { spaced(F, t, x, y); }; c.strokeText = function (t, x, y) { spaced(S, t, x, y); };
      c.measureText = function (t) { var m = M.call(c, t), n = Array.from(String(t)).length; if (n < 2) return m; var ex = tk * px() * (n - 1);
        return { width: m.width + ex, actualBoundingBoxLeft: m.actualBoundingBoxLeft, actualBoundingBoxRight: m.actualBoundingBoxRight + ex, actualBoundingBoxAscent: m.actualBoundingBoxAscent, actualBoundingBoxDescent: m.actualBoundingBoxDescent }; };
      try { draw(K, e); } finally { delete c.fillText; delete c.strokeText; delete c.measureText; K.tk = 0; }
    };
  }
  function add(name, cat, amtLabel, draw) { T.push({ name: name, cat: cat, amt: amtLabel, draw: /\.space\b/.test(String(draw)) ? draw : tracked(draw) }); }

  add("Word Rows", "Word walls", "Light wave", function (K, e) { var R = Math.round(6 + e.dens * 34), rh = e.H / R, px = rh * (0.72 + e.space * 0.2) * e.size, i;
    for (i = 0; i < R; i++) { var dir = i % 2 ? 1 : -1, sp = 30 + 30 * hash(i), a = 1 - e.amt * 0.85 * (0.5 + 0.5 * Math.sin(i * 0.55 - e.t * 0.9)); K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * sp * dir + i * 90, a); } });
  add("Arch Wall", "Word walls", "Opening", function (K, e) { var R = Math.round(6 + e.dens * 22), px = (22 + 36 * (1 - e.dens)) * e.size, st = px * 1.12, R0 = 110 + e.amt * 260, base = e.H + 30, yc = e.H * 0.55, cx = e.W / 2;
    for (var i = 0; i < R; i++) { var rd = R0 + i * st, leg = base - yc, arc = Math.PI * rd, tot = leg * 2 + arc, a = 1 - i / R * 0.55; var pt = function (s) { if (s < leg) return [cx - rd, base - s, -Math.PI / 2]; if (s < leg + arc) { var f = (s - leg) / rd; return [cx - Math.cos(f) * rd, yc - Math.sin(f) * rd, f - Math.PI / 2]; } return [cx + rd, yc + (s - leg - arc), Math.PI / 2]; }; K.along(e.lines[i % e.lines.length] + "   ", px, pt, 0, tot, a, null, e.t * (i % 2 ? 26 : -26), 0.04); } });
  add("Twin Pillars", "Word walls", "Pillar gap", function (K, e) { var C = Math.round(2 + e.dens * 6), px = (28 + 26 * (1 - e.dens)) * e.size, st = px * 1.18, gap = e.W * (0.14 + e.amt * 0.42), x, i;
    [-1, 1].forEach(function (s) { for (i = 0; i < C; i++) { x = e.W / 2 + s * (gap / 2 + i * st + st / 2); var lx = x, a = 1 - i / C * 0.5, up = (s > 0) === (i % 2 === 0) ? 1 : -1; K.along(e.lines[(i + (s > 0 ? 3 : 0)) % e.lines.length] + "   ", px, function (q) { return [lx, e.H - q, -Math.PI / 2]; }, -20, e.H + 20, a, null, e.t * 34 * up, 0.04); } }); });
  add("Column Field", "Word walls", "Stagger", function (K, e) { var C = Math.round(5 + e.dens * 22), st = e.W / C, px = st * 0.72 * e.size, i; for (i = 0; i < C; i++) { var x = (i + 0.5) * st, up = i % 2 ? 1 : -1, a = 0.35 + 0.65 * (0.5 + 0.5 * Math.sin(i * 0.8 + e.t)); K.along(e.lines[i % e.lines.length] + "   ", px, (function (lx) { return function (q) { return [lx, e.H - q, -Math.PI / 2]; }; })(x), -20, e.H + 20, a, null, e.t * 40 * up + i * e.amt * 200, 0.03); } });
  add("Sweep Wall", "Word walls", "Beam width", function (K, e) { var R = Math.round(6 + e.dens * 24), rh = e.H / R, px = rh * 0.76 * e.size, cx = (0.5 + 0.48 * Math.sin(e.t * 0.5)) * e.W, cy = (0.5 + 0.35 * Math.cos(e.t * 0.37)) * e.H, c = K.c, i; for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * 10 * (i % 2 ? 1 : -1) + i * 70, 0.12);
    var rad = e.W * (0.14 + e.amt * 0.42); c.save(); c.beginPath(); for (var y = 0; y < 2; y++) { } c.arc(cx, cy, rad, 0, TAU); c.clip(); for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * 10 * (i % 2 ? 1 : -1) + i * 70, 1); c.restore(); });
  add("Flicker Wall", "Word walls", "Flicker", function (K, e) { var R = Math.round(6 + e.dens * 24), rh = e.H / R, px = rh * 0.74 * e.size, i, j; var tick = Math.floor(e.t * 9); for (i = 0; i < R; i++) { var txt = e.lines[i % e.lines.length], s = K.strip(txt, px, e.fg, px * 0.45), n = Math.ceil(e.W / s.w) + 1, off = (i * 83) % s.w; for (j = 0; j < n; j++) { var hv = hash(i * 31 + j * 7 + Math.floor((tick + hash(i + j) * 40) / 7) * 3.3), a = 1 - e.amt * (hv > 0.6 ? 0.88 : hv > 0.25 ? 0.42 : 0); K.c.globalAlpha = a; K.c.drawImage(s.cv, j * s.w - off, (i + 0.74) * rh - s.base); } } K.c.globalAlpha = 1; });
  add("Halo Rings", "Rings and depth", "Inner size", function (K, e) { var R = Math.round(3 + e.dens * 11), px = (24 + 26 * (1 - e.dens)) * e.size, st = px * 1.24, R0 = 70 + e.amt * 300, cx = e.W / 2, cy = e.H / 2, i; for (i = 0; i < R; i++) { var rd = R0 + i * st, circ = TAU * rd, a = 1 - i / R * 0.6; K.along(e.lines[i % e.lines.length] + "   ", px, (function (q) { return function (s) { var f = s / q; return [cx + Math.cos(f) * q, cy + Math.sin(f) * q, f + Math.PI / 2]; }; })(rd), 0, circ, a, null, e.t * (i % 2 ? 22 : -22), 0.04); } });
  add("Echo Stack", "Big type", "Echo spread", function (K, e) { var w = word(e, 3), px = K.fit(w, 0.82, 0.34), N = Math.round(3 + e.dens * 9), i, c = K.c; c.lineWidth = Math.max(1, px * 0.008); for (i = N; i >= 1; i--) { var y = e.H / 2 + Math.sin(e.t * 0.55 - i * 0.28) * i * px * 0.032 * (0.4 + e.amt * 1.8), m = K.ink(w), k = px / 100; c.font = K.font(px); c.textBaseline = "alphabetic"; c.strokeStyle = e.fg; c.globalAlpha = (1 - i / (N + 1)) * 0.7; c.strokeText(w, e.W / 2 + (m.l - m.r) / 2 * k, y + (m.a - m.d) / 2 * k); } c.globalAlpha = 1; K.big(w, px, e.W / 2, e.H / 2); });
  add("Filled Line Chase", "Big type", "Outline weight", function (K, e) { var R = Math.round(3 + e.dens * 8), rh = e.H / R, c = K.c, w = word(e, 5), i, act = Math.floor(e.t * 1.6) % R; for (i = 0; i < R; i++) { var px = rh * 0.86 * e.size, s = K.strip(w, px, e.fg, px * 0.5), off = (e.t * 34 * (i % 2 ? 1 : -1) + i * 80), o = ((off % s.w) + s.w) % s.w, x, y = (i + 0.76) * rh; c.font = K.font(px); c.textBaseline = "alphabetic"; c.lineWidth = 0.6 + e.amt * 3.5; c.strokeStyle = e.fg; if (i === act) { for (x = -o; x < e.W; x += s.w) c.drawImage(s.cv, x, y - s.base); } else { c.globalAlpha = 0.55; for (x = -o; x < e.W; x += s.w) c.strokeText(w, x, y); c.globalAlpha = 1; } } });
  add("Liquid Word", "Big type", "Flow", function (K, e) { var w = word(e, 3.6), px = K.fit(w, 0.82, 0.62); K.big(w, px, e.W / 2, e.H / 2); e.warp = 0.15 + e.amt * 0.85; });
  add("Light Through", "Big type", "Beam width", function (K, e) { var w = word(e, 4), px = K.fit(w, 0.84, 0.62), c = K.c; K.big(w, px, e.W / 2, e.H / 2, null, 0.16); var bx = (0.5 + 0.62 * Math.sin(e.t * 0.7)) * e.W, bw = e.W * (0.08 + e.amt * 0.4), g = c.createLinearGradient(bx - bw, 0, bx + bw, 0); g.addColorStop(0, "rgba(0,0,0,0)"); g.addColorStop(0.5, "#fff"); g.addColorStop(1, "rgba(0,0,0,0)"); var tmp = K.tmp || (K.tmp = document.createElement("canvas")); tmp.width = c.canvas.width; tmp.height = c.canvas.height; var x = tmp.getContext("2d"); x.setTransform(e.k, 0, 0, e.k, 0, 0); var keep = K.c; K.c = x; K.big(w, px, e.W / 2, e.H / 2, e.ac); K.c = keep; x.globalCompositeOperation = "destination-in"; x.fillStyle = g; x.fillRect(0, 0, e.W, e.H); c.save(); c.setTransform(1, 0, 0, 1, 0, 0); c.drawImage(tmp, 0, 0); c.restore(); });
  add("Neon Tube", "Big type", "Buzz", function (K, e) { var w = word(e, 4.5), px = K.fit(w, 0.82, 0.58), c = K.c, m = K.ink(w), k = px / 100, x = e.W / 2 + (m.l - m.r) / 2 * k, y = e.H / 2 + (m.a - m.d) / 2 * k, buzz = 1 - e.amt * (hash(Math.floor(e.t * 22)) > 0.84 ? 0.7 : 0.06 * (0.5 + 0.5 * Math.sin(e.t * 19))); c.font = K.font(px); c.textBaseline = "alphabetic"; c.lineJoin = "round"; c.globalAlpha = 0.28 * buzz; c.strokeStyle = e.ac; c.lineWidth = px * 0.05; c.strokeText(w, x, y); c.globalAlpha = buzz; c.lineWidth = Math.max(1.5, px * 0.012); c.strokeStyle = e.fg; c.strokeText(w, x, y); c.globalAlpha = 1; e.glowAdd = 0.5; });
  add("Letter Rain", "Particles", "Trail", function (K, e) { var C = Math.round(8 + e.dens * 62), st = e.W / C, px = st * 0.92 * e.size, txt = all(e).replace(/\s+/g, ""), i, j; for (i = 0; i < C; i++) { var sp = 90 + hash(i) * 180, head = ((e.t * sp + hash(i + 7) * 3000) % (e.H * 1.8)), tl = Math.round(4 + e.amt * 20); for (j = 0; j < tl; j++) { var y = head - j * px * (1.02 + (K.tk || 0)); if (y < -px || y > e.H + px) continue; var chi = txt[Math.floor(hash(i * 13 + Math.floor((y + 4000) / (px * (1.02 + (K.tk || 0))))) * txt.length)], G = K.glyph(chi, px, j === 0 ? e.ac : e.fg); K.c.globalAlpha = j === 0 ? 1 : (1 - j / tl) * 0.8; K.put(G, i * st + st / 2 - G.w / 2 - G.pad, y - G.base); } } K.c.globalAlpha = 1; });
  add("Tile Flip", "Particles", "Wave speed", function (K, e) { var L = all(e).replace(/\s*·\s*/g, " ").toUpperCase(), Cl = Math.round(6 + e.dens * 22), rows = Math.round(Cl * e.H / e.W), cw = e.W / Cl, ch = e.H / rows, px = Math.min(cw, ch) * (0.72 - (K.tk || 0) * 0.5) * e.size, c = K.c, i, j, n = 0; for (j = 0; j < rows; j++) for (i = 0; i < Cl; i++, n++) { var q = L[n % L.length]; if (q === " ") continue; var ph = Math.sin((i + j) * 0.4 - e.t * (0.8 + e.amt * 3)), fl = Math.abs(ph); var G = K.glyph(q, px, ph > 0 ? e.fg : e.ac); c.save(); c.translate(i * cw + cw / 2, j * ch + ch / 2); c.scale(Math.max(0.03, fl), 1); K.put(G, -G.w / 2 - G.pad, -G.base + px * 0.36); c.restore(); } });
  add("Crossed Ribbons", "Word walls", "Angle", function (K, e) { var c = K.c, N = Math.round(1 + e.dens * 5), px = (46 + 50 * (1 - e.dens)) * e.size, hh = px * 1.5, ang = (0.12 + e.amt * 0.5), D = Math.hypot(e.W, e.H); [1, -1].forEach(function (sg, q) { for (var i = 0; i < N; i++) { c.save(); c.translate(e.W / 2, e.H / 2); c.rotate(ang * sg); c.translate(-D / 2, (i - (N - 1) / 2) * hh * 1.5); c.fillStyle = q ? e.ac : e.fg; c.globalAlpha = 0.14; c.fillRect(0, -hh / 2, D, hh); c.globalAlpha = 1; var off = e.t * 60 * (i % 2 ? sg : -sg); K.row(e.lines[(i + q * 2) % e.lines.length], px * 0.36, px, off, 1, null, D, 0); c.restore(); } }); });


  // ---- word walls, round two (2026-11-04): more of the first four. rows() draws R rows of the lines, sliding; cuts and clips shape them.
  function rows(K, e, R, f) { var rh = e.H / R, px = rh * 0.72 * e.size; for (var i = 0; i < R; i++) { var o = f ? f(i, rh, px) : {}; if (o === false) continue; K.row(e.lines[((o.line != null ? o.line : i) % e.lines.length + e.lines.length) % e.lines.length], (i + 0.74) * rh, o.px || px, o.off != null ? o.off : e.t * 22 * (i % 2 ? 1 : -1) + i * 90, o.alpha == null ? 1 : o.alpha, o.color); } }
  function col(K, e, x, text, px, alpha, off, color) { K.along(text + "   ", px, function (q) { return [x, e.H - q, -Math.PI / 2]; }, -20, e.H + 20, alpha, color, off, 0.04); }
  add("Brick Wall", "Word walls", "Light wave", function (K, e) { var R = Math.round(6 + e.dens * 30); rows(K, e, R, function (i, rh, px) { var s = K.strip(e.lines[i % e.lines.length], px, e.fg, px * 0.45); return { off: e.t * 14 * (i % 2 ? 1 : -1) + (i % 2) * s.w / 2, alpha: 1 - e.amt * 0.6 * (0.5 + 0.5 * Math.sin(i * 0.7 - e.t * 0.8)) }; }); });
  add("Cross Wall", "Word walls", "Arm width", function (K, e) { var R = Math.round(8 + e.dens * 28), c = K.c; rows(K, e, R, function () { return { alpha: 0.14 }; }); var aw = e.W * (0.06 + e.amt * 0.16), ah = e.H * (0.06 + e.amt * 0.16); c.save(); c.beginPath(); c.rect(e.W / 2 - aw / 2, 0, aw, e.H); c.rect(0, e.H * 0.42 - ah / 2, e.W, ah); c.clip(); rows(K, e, R); c.restore(); });
  add("Circle Void", "Word walls", "Opening", function (K, e) { var R = Math.round(8 + e.dens * 28); rows(K, e, R); var c = K.c, r = e.H * (0.12 + e.amt * 0.35); c.save(); c.globalCompositeOperation = "destination-out"; var g = c.createRadialGradient(e.W / 2, e.H / 2, r * 0.86, e.W / 2, e.H / 2, r); g.addColorStop(0, "rgba(0,0,0,1)"); g.addColorStop(1, "rgba(0,0,0,0)"); c.fillStyle = g; c.fillRect(0, 0, e.W, e.H); c.restore(); });
  add("Diamond Void", "Word walls", "Opening", function (K, e) { var R = Math.round(8 + e.dens * 28); rows(K, e, R); var c = K.c, r = e.H * (0.15 + e.amt * 0.4); c.save(); c.globalCompositeOperation = "destination-out"; c.beginPath(); c.moveTo(e.W / 2, e.H / 2 - r); c.lineTo(e.W / 2 + r * 1.1, e.H / 2); c.lineTo(e.W / 2, e.H / 2 + r); c.lineTo(e.W / 2 - r * 1.1, e.H / 2); c.closePath(); c.fillStyle = "#000"; c.fill(); c.restore(); });
  add("Window Wall", "Word walls", "Window", function (K, e) { var R = Math.round(8 + e.dens * 28); rows(K, e, R); var c = K.c, w = e.W * (0.2 + e.amt * 0.45), h = w * 9 / 16; c.save(); c.globalCompositeOperation = "destination-out"; c.fillStyle = "#000"; c.fillRect(e.W / 2 - w / 2, e.H / 2 - h / 2, w, h); c.restore(); });
  add("Checker Wall", "Word walls", "Contrast", function (K, e) { var R = Math.round(6 + e.dens * 24), rh = e.H / R, px = rh * 0.72 * e.size, c = K.c, ph = Math.floor(e.t * 0.8) % 2, i, j; for (i = 0; i < R; i++) { var s = K.strip(e.lines[i % e.lines.length], px, e.fg, px * 0.45), n = Math.ceil(e.W / s.w) + 2, o = (i * 70) % s.w; for (j = 0; j < n; j++) { c.globalAlpha = ((i + j + ph) % 2) ? 1 : 1 - e.amt * 0.85; c.drawImage(s.cv, j * s.w - o, (i + 0.74) * rh - s.base); } } c.globalAlpha = 1; });
  add("Stacked Blocks", "Word walls", "Outline weight", function (K, e) { var R = Math.round(3 + e.dens * 7), rh = e.H / R, c = K.c, i, x; for (i = 0; i < R; i++) { var L = e.lines[i % e.lines.length], px = rh * 0.84 * e.size, s = K.strip(L, px, e.fg, px * 0.5), off = e.t * 26 * (i % 2 ? 1 : -1) + i * 120, o = ((off % s.w) + s.w) % s.w, y = (i + 0.76) * rh; if (i % 2 === 0) { for (x = -o; x < e.W; x += s.w) c.drawImage(s.cv, x, y - s.base); } else { c.font = K.font(px); c.textBaseline = "alphabetic"; c.lineWidth = 0.5 + e.amt * 4; c.strokeStyle = e.fg; for (x = -o; x < e.W; x += s.w) c.strokeText(L, x, y); } } });
  add("Tilted Wall", "Word walls", "Angle", function (K, e) { var c = K.c, ang = -(0.1 + e.amt * 0.5), D = Math.hypot(e.W, e.H), R = Math.round(8 + e.dens * 30), rh = D / R, px = rh * 0.72 * e.size, i; c.save(); c.translate(e.W / 2, e.H / 2); c.rotate(ang); for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh - D / 2, px, e.t * 22 * (i % 2 ? 1 : -1) + i * 90, 1, null, D, -D / 2); c.restore(); });
  add("Horizon Wall", "Word walls", "Horizon", function (K, e) { var hz = e.H * (0.1 + e.amt * 0.35), R = Math.round(6 + e.dens * 18), y = e.H, i = 0; while (y > hz + 8 && i < 60) { var d = (y - hz) / (e.H - hz), px = Math.max(6, Math.round((e.H / R) * 0.72 * e.size * (0.15 + 0.85 * d * d))); y -= px * 1.35; K.row(e.lines[i % e.lines.length], y + px * 0.9, px, e.t * (10 + 30 * d) * (i % 2 ? 1 : -1) + i * 60, 0.25 + 0.75 * d); i++; } });
  add("Mirror Wall", "Word walls", "Reflection", function (K, e) { var R = Math.round(4 + e.dens * 14), hz = e.H * 0.52, rh = hz / R, px = rh * 0.72 * e.size, c = K.c, i; for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * 20 * (i % 2 ? 1 : -1) + i * 90, 1); c.save(); c.translate(0, hz * 2); c.scale(1, -1); for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * 20 * (i % 2 ? 1 : -1) + i * 90, (0.15 + e.amt * 0.6) * (1 - i / R * 0.5)); c.restore(); });
  add("Twin Arches", "Word walls", "Opening", function (K, e) { var R = Math.round(4 + e.dens * 12), px = (18 + 28 * (1 - e.dens)) * e.size, st = px * 1.12, R0 = 60 + e.amt * 160, base = e.H + 30, yc = e.H * 0.55, i, k; for (k = 0; k < 2; k++) { var cx = e.W * (k ? 0.74 : 0.26); for (i = 0; i < R; i++) { var rd = R0 + i * st, leg = base - yc, arc = Math.PI * rd, tot = leg * 2 + arc; K.along(e.lines[(i + k * 2) % e.lines.length] + "   ", px, (function (cx, rd, leg, arc) { return function (s) { if (s < leg) return [cx - rd, base - s, -Math.PI / 2]; if (s < leg + arc) { var f = (s - leg) / rd; return [cx - Math.cos(f) * rd, yc - Math.sin(f) * rd, f - Math.PI / 2]; } return [cx + rd, yc + (s - leg - arc), Math.PI / 2]; }; })(cx, rd, leg, arc), 0, tot, 1 - i / R * 0.55, null, e.t * (i % 2 ? 26 : -26) + k * 300, 0.04); } } });
  add("Three Pillars", "Word walls", "Pillar width", function (K, e) { var C = Math.round(2 + e.dens * 5), px = (24 + 24 * (1 - e.dens)) * e.size, st = px * 1.18, i, k; for (k = 0; k < 3; k++) { var cx = e.W * (0.2 + k * 0.3); for (i = 0; i < C; i++) col(K, e, cx + (i - (C - 1) / 2) * st * (0.8 + e.amt * 0.8), e.lines[(i + k * 3) % e.lines.length], px, 1 - Math.abs(i - (C - 1) / 2) / C * 0.6, e.t * 34 * (i % 2 ? 1 : -1) + k * 200); } });
  add("Frame Wall", "Word walls", "Inset", function (K, e) { var N = Math.round(2 + e.dens * 8), px = (16 + 24 * (1 - e.dens)) * e.size, st = px * (1.2 + e.amt * 1.6), i; for (i = 0; i < N; i++) { var m = 20 + i * st, x0 = m, y0 = m, x1 = e.W - m, y1 = e.H - m; if (x1 - x0 < px * 4 || y1 - y0 < px * 4) break; var w = x1 - x0, h = y1 - y0; K.along(e.lines[i % e.lines.length] + "   ", px, (function (x0, y0, x1, y1, w, h) { return function (s) { if (s < w) return [x0 + s, y0 + px * 0.5, 0]; s -= w; if (s < h) return [x1 - px * 0.5, y0 + s, Math.PI / 2]; s -= h; if (s < w) return [x1 - s, y1 - px * 0.5, Math.PI]; s -= w; return [x0 + px * 0.5, y1 - s, -Math.PI / 2]; }; })(x0, y0, x1, y1, w, h), 0, 2 * (w + h), 1 - i / N * 0.5, null, e.t * 24 * (i % 2 ? 1 : -1), 0.04); } });
  add("Letter Columns", "Word walls", "Spacing", function (K, e) { var C = Math.round(8 + e.dens * 30), st = e.W / C, px = st * 0.8 * e.size, c = K.c, gap = px * (1 + e.amt * 0.5 + (K.tk || 0)), i, j; for (i = 0; i < C; i++) { var txt = e.lines[i % e.lines.length].replace(/\s+/g, ""), n = txt.length; if (!n) continue; var off = e.t * (14 + hash(i) * 20) * (i % 2 ? 1 : -1), o = ((off % gap) + gap) % gap, base = Math.floor(off / gap); for (j = -1; j < Math.ceil(e.H / gap) + 1; j++) { var G = K.glyph(txt[(((j + base) % n) + n) % n], px, e.fg); K.put(G, (i + 0.5) * st - G.w / 2 - G.pad, j * gap - o + gap * 0.8 - G.base); } } });
  add("Outline Rows", "Word walls", "Line weight", function (K, e) { var R = Math.round(6 + e.dens * 24), rh = e.H / R, px = rh * 0.74 * e.size, c = K.c, i, x; for (i = 0; i < R; i++) { var L = e.lines[i % e.lines.length], s = K.strip(L, px, e.fg, px * 0.45), off = e.t * 20 * (i % 2 ? 1 : -1) + i * 90, o = ((off % s.w) + s.w) % s.w, y = (i + 0.74) * rh; if (i % 2 === 0) { for (x = -o; x < e.W; x += s.w) c.drawImage(s.cv, x, y - s.base); } else { c.font = K.font(px); c.textBaseline = "alphabetic"; c.lineWidth = Math.max(0.6, 0.4 + e.amt * 3); c.strokeStyle = e.fg; c.globalAlpha = 0.9; for (x = -o; x < e.W; x += s.w) c.strokeText(L, x, y); c.globalAlpha = 1; } } });
  add("Pulse Wall", "Word walls", "Pulse", function (K, e) { var R = Math.round(6 + e.dens * 24), rh = e.H / R, px = rh * 0.74 * e.size, c = K.c, i, j; for (i = 0; i < R; i++) { var s = K.strip(e.lines[i % e.lines.length], px, e.fg, px * 0.45), n = Math.ceil(e.W / s.w) + 1, off = e.t * 8 * (i % 2 ? 1 : -1) + i * 83, o = ((off % s.w) + s.w) % s.w; for (j = 0; j < n; j++) { var ph = e.t * 0.7 + hash(i * 17 + j * 5) * 20, p = Math.max(0, Math.sin(ph)) * Math.max(0, Math.sin(ph * 0.37 + hash(i + j) * 6)); c.globalAlpha = 0.3 + 0.7 * (1 - e.amt) + e.amt * 0.7 * p * p; c.drawImage(s.cv, j * s.w - o, (i + 0.74) * rh - s.base); } } c.globalAlpha = 1; });
  add("Center Glow Wall", "Word walls", "Reach", function (K, e) { var R = Math.round(8 + e.dens * 28); rows(K, e, R, function (i) { return { off: e.t * 12 * (i % 2 ? 1 : -1) + i * 90 }; }); var c = K.c, r = e.W * (0.25 + e.amt * 0.45); c.save(); c.globalCompositeOperation = "destination-in"; var g = c.createRadialGradient(e.W / 2, e.H / 2, 0, e.W / 2, e.H / 2, r); g.addColorStop(0, "rgba(0,0,0,1)"); g.addColorStop(0.5, "rgba(0,0,0,0.8)"); g.addColorStop(1, "rgba(0,0,0,0.05)"); c.fillStyle = g; c.fillRect(0, 0, e.W, e.H); c.restore(); });
  add("Split Wall", "Word walls", "Seam", function (K, e) { var R = Math.round(6 + e.dens * 26), rh = e.H / R, px = rh * 0.72 * e.size, gap = e.W * (0.02 + e.amt * 0.18), c = K.c, i, k; for (k = 0; k < 2; k++) { c.save(); c.beginPath(); if (k === 0) c.rect(0, 0, e.W / 2 - gap / 2, e.H); else c.rect(e.W / 2 + gap / 2, 0, e.W / 2, e.H); c.clip(); for (i = 0; i < R; i++) K.row(e.lines[i % e.lines.length], (i + 0.74) * rh, px, e.t * 22 * (k ? -1 : 1) + i * 90, 1); c.restore(); } });
  // ---- the fluid on and off animations (progress pr: 0 gone, 1 fully on; sgn: -1 coming in, +1 going out)
  var FLOWS = ["Fade", "Smoke Rise", "Ink Bleed", "Liquid Melt", "Water Ripple", "Curl Swirl", "Wind Streak", "Vapor", "Pour", "Surface Tension", "Vortex", "Flood", "Droplets", "Fold Wave", "Current"];
  var FRAG = [
    "precision highp float;uniform sampler2D tx;uniform vec2 rs;uniform float pr,sgn,turb,scl,tm,glow,warp,bias;uniform int kind;uniform vec3 ac;",
    "float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}",
    "float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}",
    "float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<5;i++){v+=a*n(p);p=mat2(.8,.6,-.6,.8)*p*2.03;a*=.5;}return v;}",
    "vec2 curl(vec2 p){float e=.04;return vec2(fbm(p+vec2(0.,e))-fbm(p-vec2(0.,e)),fbm(p-vec2(e,0.))-fbm(p+vec2(e,0.)))/(2.*e);}",
    "vec2 advect(vec2 q,float amt,vec2 bias0,float s){for(int i=0;i<9;i++){q+=(curl(q*s+vec2(tm*.03,0.)+bias0*amt*.4)*.11+bias0*.12)*amt;}return q;}",
    "vec4 S(vec2 q){return texture2D(tx,q);}",
    "vec4 B(vec2 q,float d){vec4 a=S(q)*.2;for(int i=0;i<10;i++){float f=float(i);float t=f*2.4;float rr=sqrt((f+.5)/10.)*d;a+=S(q+vec2(cos(t),sin(t))*rr*vec2(rs.y/rs.x,1.))*.08;}return a;}",
    "void main(){vec2 uv=gl_FragCoord.xy/rs;float a0=rs.x/rs.y;vec2 q=vec2(uv.x*a0,uv.y);float P=clamp(pr,0.,1.),A=1.-P,E=A*A*(3.-2.*A),s=scl;float T=.25+turb*1.7;vec4 c=vec4(0.);float edge=0.;",
    " if(warp>.001){vec2 w=curl(q*1.6+vec2(tm*.06,tm*.04))*.018*warp;uv+=w;q=vec2(uv.x*a0,uv.y);}",
    " if(pr>=.999){c=S(uv);}",
    " else if(kind==0){c=S(uv)*P;}",
    " else if(kind==1){vec2 d=advect(q,E*T,vec2(.06,-.55)*(sgn>0.?1.:-1.)*(-1.),s*2.);vec2 u2=vec2(d.x/a0,d.y);float nn=fbm(q*s*4.+vec2(0.,tm*.2));float m=smoothstep(A*1.15-.18,A*1.15+.1,nn+.1);c=B(u2,.002+E*.03)*m;edge=(1.-smoothstep(.0,.16,abs(nn+.1-A*1.15)))*step(.002,A);}",
    " else if(kind==2){float nn=fbm(q*s*2.6+7.);float d=length(vec2((uv.x-.5)*a0,uv.y-.5))*.55;float f=nn*.65+d*.55;float th=A*1.15-.05;float m=smoothstep(th-.015,th+.1,f);vec2 d2=advect(q,E*T*.45,vec2(0.),s*3.);c=B(vec2(d2.x/a0,d2.y),.001+E*.012)*m;edge=(1.-smoothstep(0.,.05,abs(f-th)))*step(.002,A);}",
    " else if(kind==3){float cl=fbm(vec2(q.x*s*6.,1.3));float cl2=n(vec2(q.x*s*16.,4.));float L=E*(.5+cl*1.6+cl2*.45)*T;float yy=uv.y+L*(sgn>0.?1.:-1.)*(sgn>0.?1.:1.);vec2 u2=vec2(uv.x+sin(uv.y*14.+tm)*E*.006,uv.y+(sgn>0.?L:-L)*-1.*(-1.));c=S(u2)+S(u2+vec2(0.,E*.03))*.6+S(u2+vec2(0.,E*.08))*.35;c=min(c,vec4(1.));float m=1.-smoothstep(.6,1.,A);c*=m;}",
    " else if(kind==4){vec2 cc=vec2(a0*.5,.5);vec2 dq=q-cc;float d=length(dq)+1e-4;float rp=sin(d*(30.+s*16.)-A*22.-tm*2.)*E*.05*T*exp(-d*.5)/(1.+d*.2);vec2 d2=q+dq/d*rp*1.8;c=B(vec2(d2.x/a0,d2.y),E*.018)*(1.-smoothstep(.45,1.,A));edge=abs(rp)*12.*(1.-A);}",
    " else if(kind==5){vec2 d=advect(q,E*T*1.8,vec2(0.),s*1.2);float m=1.-smoothstep(.55,1.,A);c=B(vec2(d.x/a0,d.y),E*.015)*m;edge=E*(1.-E)*1.2*c.a;}",
    " else if(kind==6){float rw=fbm(vec2(uv.y*s*9.,seedW()));float ln=(.2+rw*1.4)*E*T*(sgn>0.?1.:-1.);vec4 a=vec4(0.);for(int i=0;i<12;i++){float f=float(i)/11.;a+=S(vec2(uv.x-ln*f*.9,uv.y));}c=a/12.*(1.+E*.9);c=min(c,vec4(1.))*(1.-smoothstep(.72,1.,A));}",
    " else if(kind==7){float nn=fbm(q*s*12.);float nb=fbm(q*s*2.5+tm*.1);float th=A*1.2-.1;float m=smoothstep(th-.1,th+.02,nn*.55+nb*.45);vec2 u2=vec2(uv.x,uv.y-E*.14*T*(sgn>0.?-1.:1.));vec2 d=advect(vec2(u2.x*a0,u2.y),E*T*.4,vec2(0.),s*5.);c=B(vec2(d.x/a0,d.y),E*.024)*m;}",
    " else if(kind==8){float wave=(fbm(vec2(q.x*s*2.5,tm*.25))-.5)*.2*T+sin(q.x*s*5.+tm*2.)*.018;float fr=(sgn>0.?(1.-P)*1.5-.25:P*1.5-.25);float yv=1.-uv.y+wave;float m=sgn>0.?smoothstep(fr-.012,fr+.012,yv):smoothstep(fr+.012,fr-.012,yv);float dF=abs(yv-fr);vec2 u2=uv+vec2(0.,exp(-dF*16.)*.05*step(.002,A));c=S(u2)*m;edge=exp(-dF*70.)*step(.002,A);}",
    " else if(kind==9){vec2 d=advect(q,E*T*.32,vec2(0.),s*2.4);vec4 b=B(vec2(d.x/a0,d.y),.002+E*.05);float th=.08+A*.7;float m=smoothstep(th-.05,th+.05,b.a);vec4 sh=S(vec2(d.x/a0,d.y));c=mix(b/max(b.a,.001)*m,sh,P*P*step(.6,P)*0.)*1.;c=vec4(c.rgb,m)*step(0.,1.);c.rgb=(b.rgb/max(b.a,.001))*m;c=mix(c,sh,smoothstep(.72,1.,P));}",
    " else if(kind==10){vec2 cc=vec2(a0*.5,.5);vec2 dq=q-cc;float d=length(dq);float ang=E*T*4.*(sgn>0.?1.:-1.)*exp(-d*1.1);float zm=1.+E*.9*(sgn>0.?1.:-.3);vec2 rq=mat2(cos(ang),-sin(ang),sin(ang),cos(ang))*dq*zm+cc;c=B(vec2(rq.x/a0,rq.y),E*.022)*(1.-smoothstep(.45,1.,A));}",
    " else if(kind==11){float w0=(fbm(vec2(uv.y*s*3.,tm*.25))-.5)*.2*T;float fr=sgn>0.?A*1.5-.25:P*1.5-.25;float xv=uv.x+w0;float m=sgn>0.?smoothstep(fr-.02,fr+.02,xv):smoothstep(fr+.02,fr-.02,xv);float dF=abs(xv-fr);vec2 u2=uv+curl(q*s*3.)*exp(-dF*14.)*.025*T*step(.002,A);c=S(u2)*m;edge=exp(-dF*38.)*step(.002,A);}",
    " else if(kind==12){float k=8.+s*14.;vec2 cl=floor(q*k),f=fract(q*k)-.5;float o=h(cl);float t=clamp((P*1.7-o*.7),0.,1.);float R=t*.78;float m=smoothstep(R,R-.1,length(f));vec2 u2=uv+f/k*(1.-t)*vec2(1./a0,1.);c=S(u2)*m;c=mix(c,S(uv),smoothstep(.9,1.,P));}",
    " else if(kind==13){float w0=sin(uv.x*(5.+s*5.)-A*7.+tm)*E*.18*T+sin(uv.x*(13.+s*6.)+A*5.)*E*.05*T;float sc0=1.-E*.45;c=S(vec2(uv.x,(uv.y-.5+w0)/max(sc0,.05)+.5))*(1.-smoothstep(.6,1.,A));}",
    " else{float pf=fbm(vec2(uv.y*s*2.+tm*.05,1.));float ln=E*(.3+pf)*1.3*T*(sgn>0.?1.:-1.);vec2 d=advect(vec2((uv.x-ln)*a0,uv.y),E*T*.6,vec2(.5,0.)*(sgn>0.?1.:-1.),s*1.7);c=B(vec2(d.x/a0,d.y),E*.024)*(1.-smoothstep(.62,1.,A));edge=E*(1.-E)*c.a*.7;}",
    " if(glow>.001&&P>.7){float gk=glow*.9*smoothstep(.7,1.,P);vec4 g=B(uv,.012+glow*.03);c.rgb=c.rgb+g.rgb*gk*(1.-c.a*.45);c.a=clamp(max(c.a,g.a*gk),0.,1.);}",
    " if(edge>.001){float e=clamp(edge,0.,1.);float al=max(c.a,e*.65*bias);c.rgb=c.rgb*(1.-e*.35)+ac*e*.75*bias;c.a=al;}",
    " gl_FragColor=c;}"
  ].join("\n").replace("seedW()", "2.7");
  var FRAG_LINES = FRAG.split("\n");
  function fragFor(kind) {   // only the animation in use; kind < 0 is text on screen with nothing animating
    return FRAG_LINES.filter(function (l) { var m = /^ else if\(kind==(\d+)\)/.exec(l); if (m) return +m[1] === kind; if (/^ else\{float pf/.test(l)) return kind === 14; return true; }).join("\n");
  }
  function glSetup(cv) {
    var gl = cv.getContext("webgl", { premultipliedAlpha: true, alpha: true, antialias: false }); if (!gl) return null;
    function sh(t, src) { var o = gl.createShader(t); gl.shaderSource(o, src); gl.compileShader(o); if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) throw new Error("text fx: " + gl.getShaderInfoLog(o)); return o; }
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
    var tex = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, tex); [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T].forEach(function (k) { gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE); }); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
    var vs = sh(gl.VERTEX_SHADER, "attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}"), progs = {};
    function prog(kind) { if (progs[kind]) return progs[kind]; var p = gl.createProgram(); gl.attachShader(p, vs); gl.attachShader(p, sh(gl.FRAGMENT_SHADER, fragFor(kind))); gl.bindAttribLocation(p, 0, "a"); gl.linkProgram(p); var u = {}; ["tx", "rs", "pr", "sgn", "turb", "scl", "tm", "glow", "warp", "bias", "kind", "ac"].forEach(function (k) { u[k] = gl.getUniformLocation(p, k); }); return (progs[kind] = { p: p, u: u }); }
    return { gl: gl, prog: prog };
  }
  function hexRGB(h) { var v = parseInt(h.replace("#", ""), 16); return [(v >> 16 & 255) / 255, (v >> 8 & 255) / 255, (v & 255) / 255]; }
  function fontSpec(fonts, key) { return fonts[key] || fonts.anton; }
  function ease(x) { return x; }

  // One instance per Stage: `state` is the Text tab's settings
  function Fx(wrap, fonts) {
    this.fonts = fonts; this.cv = document.createElement("canvas"); this.cv.style.cssText = "position:absolute;inset:0;width:100%;height:100%;pointer-events:none;display:none;transition:none;filter:none;animation:none";   // the preview's own fade-in CSS (.studio-screen canvas: opacity 0, blur, 1.4 s transition) must never reach the text layer
    wrap.appendChild(this.cv); this.wrap = wrap; this.tc = document.createElement("canvas"); this.ctx = this.tc.getContext("2d", { willReadFrequently: false });
    this.g = null; this.s = null; this.t = 0; this.rt = 0; this.pr = 0; this.sgn = -1; this.phase = "off"; this.last = 0; this.kit = null; this.sig = ""; var self = this;
    this.raf = function (now) { try { self.frame(now); } catch (er) { self.fallBack("frame: " + (er && er.message)); } requestAnimationFrame(self.raf); }; requestAnimationFrame(this.raf);
    this.cv.addEventListener("webglcontextlost", function (e) { e.preventDefault(); self.fallBack("context lost"); });
    if (document.fonts && document.fonts.addEventListener) document.fonts.addEventListener("loadingdone", function () { self.kit = null; self.sig = ""; });
  }
  Fx.prototype.size = function (W) {
    var h = Math.round(Math.min(2160, Math.max(360, Math.round(this.cv.clientHeight * (window.devicePixelRatio || 1)))) * (this.q || 1)), w = Math.round(h * W / 1080);
    if (this.tc.width !== w || this.tc.height !== h) { this.tc.width = w; this.tc.height = h; this.cv.width = w; this.cv.height = h; if (this.g) this.g.gl.viewport(0, 0, w, h); this.kit = null; this.sig = ""; }
    return { w: w, h: h, k: h / 1080 };
  };
  Fx.prototype.update = function (s, W) {
    var was = this.shown; this.s = s; this.W = W; var on = !!(s.on && s.mode === "fx"); if (on && !this.g && !this.fb) { try { this.g = glSetup(this.cv); } catch (er) { this.g = null; } if (!this.g) this.fallBack("no webgl"); } this.shown = on; this.out().style.display = on ? "block" : "none";
    this.out().style.mixBlendMode = on && s.fxBlend ? s.fxBlend : "";
    // the glyph cache is built with whatever font the browser has at that moment: ask for the real one and rebuild once it lands (Safari loads it late)
    if (on && document.fonts) { var fs = fontSpec(this.fonts, s.fxFont), fq = (fs[2] ? fs[2] + " " : "") + fs[1] + ' 40px "' + fs[0] + '"', self = this; if (fq !== this.fq || !document.fonts.check(fq)) { this.fq = fq; document.fonts.load(fq).then(function () { self.kit = null; self.sig = ""; }, function () {}); } }   // check() is false once the stylesheet has arrived and the face is still unloaded
    if (on && !was) this.take();
    if (!on) { this.phase = "off"; this.pr = 0; }
  };
  // The canvas on screen: the WebGL one, or the plain 2D one when this browser's WebGL can't draw it (Safari black-screen guard)
  Fx.prototype.out = function () { return this.fb ? this.tc : this.cv; };
  Fx.prototype.fallBack = function (why) {
    if (this.fb) return; this.fb = 1; var on = this.cv.style.display !== "none";
    this.tc.style.cssText = this.cv.style.cssText; this.tc.style.display = on ? "block" : "none"; this.cv.style.display = "none"; this.wrap.appendChild(this.tc);
    try { console.warn("text fx: plain drawing (" + why + ")"); } catch (e) {}
    try { var gl = this.g && this.g.gl, ext = gl && gl.getExtension("WEBGL_debug_renderer_info"), rn = ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : "";
      fetch("/api/client-error", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ message: "text fx fallback: " + why, source: "text-fx.js", stack: navigator.userAgent + " | " + rn, page: location.pathname }) }).catch(function () {}); } catch (e) {}
  };
  Fx.prototype.take = function () { this.phase = "hold"; this.pr = 1; this.sgn = -1; this.done = null; this.holdAt = 0; };
  Fx.prototype.off = function (done) { this.phase = "gone"; this.pr = 0; this.sgn = 1; this.done = null; if (done) done(); };
  Fx.prototype.frame = function (now) {
    var s = this.s; if (!s || !s.on || s.mode !== "fx" || (!this.g && !this.fb)) { this.last = now; return; }
    var raw = now - (this.last || now), dt = Math.min(0.1, raw / 1000); this.last = now; if (this.frozen) dt = 0;
    if (raw > 50 && raw < 1000) { this.slow = (this.slow || 0) + 1; if (this.slow > 12 && (this.q || 1) > 0.5) { this.q = Math.max(0.5, (this.q || 1) * 0.75); this.slow = 0; } } else if (this.slow) this.slow -= 0.25;
    if (s.playing !== false) { this.t += dt * s.fxSpeed / 100; this.rt += dt * s.fxSpeed / 100; }
    if (this.phase === "in") { this.pr += dt / Math.max(0.05, s.fxInDur); if (this.pr >= 1) { this.pr = 1; this.phase = "hold"; this.holdAt = 0; var gg = this.g, ko = s.fxOut; setTimeout(function () { try { gg.prog(ko); } catch (er) {} }, 400); } }
    else if (this.phase === "out") { this.pr -= dt / Math.max(0.05, s.fxOutDur); if (this.pr <= 0) { this.pr = 0; if (this.done) { var d = this.done; this.done = null; d(); return; } if (s.fxLoop) { this.phase = "wait"; this.holdAt = 0; } else this.phase = "gone"; } }
    else if (this.phase === "hold" && s.fxLoop) { this.holdAt += dt; if (this.holdAt > s.fxHold) this.off(); }
    else if (this.phase === "wait") { this.holdAt += dt; if (this.holdAt > 0.5) this.take(); }
    this.paint(this.frozen ? this.frozenT : this.t, this.frozen ? this.frozenP : this.pr);
  };
  Fx.prototype.env = function (s, t) {
    var lines = (s.fxLines || "").split(/\n+/).map(function (l) { return l.trim(); }).filter(Boolean); if (!lines.length) lines = ["Your words here"];
    if (s.fxCaps) lines = lines.map(function (l) { return l.toUpperCase(); });
    return { lines: lines, t: t, rt: t, speed: s.fxSpeed / 100, size: s.fxSize / 100, dens: s.fxDens / 100, amt: s.fxAmt / 100, space: s.fxSpace / 100, fg: s.fg, ac: s.ac, fontSpec: fontSpec(this.fonts, s.fxFont), fontKey: s.fxFont };
  };
  Fx.prototype.paint = function (t, pr) {
    var s = this.s, D = this.size(this.W || 1920), c = this.ctx, g = this.g, gl = g && g.gl, e = this.env(s, t), sig = [s.fxFont, s.fg, s.ac, D.w, D.h, s.fxSize].join("|");
    e.W = this.W || 1920; e.H = 1080; e.k = D.k;
    if (!this.kit || this.sig !== sig) { this.kit = new Kit(c, e); this.sig = sig; }
    this.kit.e = e; this.kit.c = c;
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalAlpha = 1; c.clearRect(0, 0, D.w, D.h); c.setTransform(D.k, 0, 0, D.k, 0, 0); c.textAlign = "left";
    var TR = T[clamp(s.fxId | 0, 0, T.length - 1)]; try { TR.draw(this.kit, e); } catch (er) { if (!this.warned) { this.warned = 1; console.error(TR.name, er); } }
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalAlpha = 1;
    if (this.fb) { var a = clamp(pr, 0, 1); this.tc.style.opacity = (s.fxOpac / 100) * a * a * (3 - 2 * a); return; }
    gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, this.tc);
    var k = this.sgn < 0 ? s.fxIn : s.fxOut, ac = hexRGB(s.ac), PG = g.prog(pr >= 0.999 ? -1 : k), u = PG.u; gl.useProgram(PG.p); gl.uniform1i(u.tx, 0); gl.uniform2f(u.rs, D.w, D.h); gl.uniform1f(u.pr, pr); gl.uniform1f(u.sgn, this.sgn); gl.uniform1f(u.turb, s.fxTurb / 100); gl.uniform1f(u.scl, 0.35 + s.fxScale / 100 * 1.6); gl.uniform1f(u.tm, t); gl.uniform1f(u.glow, Math.min(1, s.fxGlow / 100 + (e.glowAdd || 0))); gl.uniform1f(u.warp, e.warp || 0); gl.uniform1f(u.bias, s.fxEdge / 100); gl.uniform1i(u.kind, k); gl.uniform3f(u.ac, ac[0], ac[1], ac[2]);
    gl.drawArrays(gl.TRIANGLES, 0, 3); this.cv.style.opacity = s.fxOpac / 100;
    if (!this.checked && pr >= 0.999) this.check(gl, D.w, D.h);
  };
  // Once, on the first full frame: the WebGL output should carry the text the 2D canvas drew. Nothing there, or solid
  // black everywhere, means this browser's WebGL path is broken (seen in Safari), so draw the 2D canvas instead.
  Fx.prototype.check = function (gl, w, h) {
    this.checked = 1;
    try {
      var src = this.ctx.getImageData(0, 0, w, h).data, px = new Uint8Array(w * h * 4); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, px);
      var n = 0, ink = 0, got = 0, solid = 0, bright = 0;
      for (var k = 3; k < px.length; k += 4 * 7) { n++; if (src[k] > 24) ink++; if (px[k] > 24) got++; if (px[k] > 250) solid++; if (px[k - 3] + px[k - 2] + px[k - 1] > 60) bright++; }
      ink /= n; got /= n; solid /= n; bright /= n;
      if (gl.isContextLost()) this.fallBack("context lost");
      else if (ink > 0.003 && (got < ink * 0.15 || (solid > 0.9 && ink < 0.7 && bright < ink * 0.3))) this.fallBack("webgl output " + JSON.stringify({ ink: +ink.toFixed(3), got: +got.toFixed(3), solid: +solid.toFixed(3), bright: +bright.toFixed(3) }));
    } catch (er) { this.fallBack("check: " + (er && er.message)); }
  };
  // A still of treatment i, for the picker tiles
  function thumb(i, fonts, s, W, H, t) {
    var cv = document.createElement("canvas"); cv.width = W; cv.height = H; var c = cv.getContext("2d"); c.fillStyle = "#0a090c"; c.fillRect(0, 0, W, H);
    var lines = (s.fxLines || "").split(/\n+/).map(function (l) { return l.trim(); }).filter(Boolean); if (!lines.length) lines = ["Your words here"]; if (s.fxCaps) lines = lines.map(function (l) { return l.toUpperCase(); });
    var k = H / 1080, e = { lines: lines, t: t, rt: t, speed: 1, size: 1, dens: 0.5, amt: 0.55, space: 0.5, fg: s.fg, ac: s.ac, fontSpec: fontSpec(fonts, s.fxFont), fontKey: s.fxFont, W: W / k, H: 1080, k: k }, K = new Kit(c, e);
    c.setTransform(k, 0, 0, k, 0, 0); try { T[i].draw(K, e); } catch (er) {} c.setTransform(1, 0, 0, 1, 0, 0); return cv.toDataURL("image/jpeg", 0.8);
  }

  // ---- Grain & glow (released 2026-11-12: CRT Glow, Candlelight, Breathing Glow; the rest are on the test page, build.py --glowtype; Matthew 2026-11-12: "a good number more text effects that have
  // grain and glow and flicker and other elements"). Each one is drawn on the 2D text canvas: film grain from a cached
  // noise tile (moved every frame at 24 fps), glow from canvas shadows, flicker from a hash of time, so it scrubs and renders
  // frame by frame like the rest. Lines cycle on each treatment's own beat.
  var GG = {};
  function ggNoise(kind) {   // 256 px tile: "d" black specks, "l" white specks, "s" soft cloud (for haze)
    if (GG[kind]) return GG[kind];
    var cv = document.createElement("canvas"), N = kind === "s" ? 64 : 256; cv.width = cv.height = N; var x = cv.getContext("2d");
    if (x.__noise) { x.__noise(kind); GG[kind] = cv; return cv; }   // Altar Live / Render for Mac: the tile is made in Swift (TextFx.swift)
    var im = x.createImageData(N, N), d = im.data;
    for (var i = 0; i < N * N; i++) { var v = hash(i * 1.371 + (kind === "d" ? 91.3 : kind === "l" ? 7.7 : 33.1)); if (kind !== "s") v = v * v * v; var c = kind === "d" ? 0 : 255; d[i * 4] = d[i * 4 + 1] = d[i * 4 + 2] = c; d[i * 4 + 3] = Math.round(v * 255); }
    x.putImageData(im, 0, 0); GG[kind] = cv; return cv;
  }
  // grain: "dark" specks on the letters, "light" specks on the letters, "erode" eats holes in the ink, "over" fine grain over the whole frame
  function ggGrain(K, e, amt, mode, fps, scale) {
    if (!(amt > 0)) return; var c = K.c, n = ggNoise(mode === "dark" || mode === "erode" ? "d" : "l"), f = Math.floor(e.t * (fps == null ? 24 : fps)), sc = scale || 1, ox = -hash(f + 0.13) * 256 * sc, oy = -hash(f + 0.71) * 256 * sc;
    c.save(); c.globalCompositeOperation = mode === "erode" ? "destination-out" : mode === "over" ? "source-over" : "source-atop"; c.globalAlpha = Math.min(1, amt);
    c.translate(ox, oy); c.scale(sc, sc); c.fillStyle = c.createPattern(n, "repeat"); c.fillRect(-ox / sc, -oy / sc, (e.W + 512) / sc, (e.H + 512) / sc); c.restore();
  }
  function ggFlick(t, seed, amt) {   // mostly steady; now and then a dip or a drop-out, like a tired tube or lamp
    var f = Math.floor(t * 14 + seed * 7.3), r = hash(f * 1.7 + seed * 3.1), dip = r > 0.95 ? 0.08 + 0.3 * hash(f + 3.1) : r > 0.88 ? 0.7 : 1, slow = 0.95 + 0.05 * Math.sin(t * 2.3 + seed * 5) * Math.sin(t * 1.13 + seed);
    return 1 - amt * (1 - dip * slow);
  }
  // One line of text stays up: a beat's fade-out and fade-in belong to the hand-off between lines, and with a single line
  // they read as the word blinking off every few seconds (Lucas, 2026-11-19: LED Matrix "glitchy in and out"). It still fades in once.
  var ggOne = false, ggFirst = true;
  function ggBeat(e, hold) { var i = Math.floor(e.t / hold), L = e.lines; ggOne = L.length === 1; ggFirst = i === 0; return { w: L[((i % L.length) + L.length) % L.length], ph: (e.t % hold) / hold, i: i }; }
  function ggIO(ph, a, b) { if (ggOne) return ggFirst ? smooth(0, a, ph) : 1; return smooth(0, a, ph) * (1 - smooth(1 - b, 1, ph)); }
  function ggAt(K, w, px) { var m = K.ink(w), k = px / 100, e = K.e; return { x: e.W / 2 + (m.l - m.r) / 2 * k, y: e.H / 2 + (m.a - m.d) / 2 * k, w: (m.l + m.r) * k, h: (m.a + m.d) * k, x0: e.W / 2 - (m.l + m.r) * k / 2, top: e.H / 2 - (m.a + m.d) * k / 2 }; }
  function ggSet(K, px) { var c = K.c; c.font = K.font(px); c.textBaseline = "alphabetic"; c.lineJoin = "round"; return c; }
  function ggShadow(c, e, color, blur) { c.shadowColor = color; c.shadowBlur = blur * e.k; c.shadowOffsetX = 0; c.shadowOffsetY = 0; }
  function ggNoShadow(c) { c.shadowBlur = 0; c.shadowColor = "transparent"; }
  function ggRGBA(hex, a) { var r = hexRGB(hex); return "rgba(" + Math.round(r[0] * 255) + "," + Math.round(r[1] * 255) + "," + Math.round(r[2] * 255) + "," + a + ")"; }
  function ggLine(K, e, hold, fw, fh) { var b = ggBeat(e, hold), px = K.fit(b.w, fw || 0.82, fh || 0.5); b.px = px; b.o = ggAt(K, b.w, px); return b; }

  add("CRT Glow", "Grain & glow", "Color split", function (K, e) { var b = ggLine(K, e, 4.2, 0.8, 0.46), c = ggSet(K, b.px), a = ggIO(b.ph, 0.06, 0.06) * ggFlick(e.t, 2, 0.25), d = 2 + 9 * e.amt;
    c.globalCompositeOperation = "lighter"; c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.fg, 0.6), 22);
    c.fillStyle = "rgb(255,40,40)"; c.fillText(b.w, b.o.x - d, b.o.y); c.fillStyle = "rgb(40,255,80)"; c.fillText(b.w, b.o.x, b.o.y); c.fillStyle = "rgb(60,90,255)"; c.fillText(b.w, b.o.x + d, b.o.y);
    ggNoShadow(c); c.globalCompositeOperation = "destination-out"; c.globalAlpha = 0.55; c.fillStyle = "#000"; for (var y = 0; y < e.H; y += 5) c.fillRect(0, y, e.W, 2);
    var ry = ((e.t * 0.22) % 1) * (e.H + 300) - 150; c.globalCompositeOperation = "source-atop"; c.globalAlpha = 0.35; var g = c.createLinearGradient(0, ry - 120, 0, ry + 120); g.addColorStop(0, "rgba(255,255,255,0)"); g.addColorStop(0.5, "rgba(255,255,255,1)"); g.addColorStop(1, "rgba(255,255,255,0)"); c.fillStyle = g; c.fillRect(0, ry - 120, e.W, 240);
    c.globalCompositeOperation = "source-over"; c.globalAlpha = 1; ggGrain(K, e, 0.2, "light"); e.glowAdd = 0.25; });

  add("Candlelight", "Grain & glow", "Flicker", function (K, e) { var b = ggLine(K, e, 5.2, 0.78, 0.44), ch = K.chars(b.w, b.px, e.space * 0.05), c = ggSet(K, b.px), x0 = e.W / 2 - ch.w / 2, on = ggIO(b.ph, 0.16, 0.14);
    for (var i = 0; i < ch.list.length; i++) { var L = ch.list[i], s = i * 1.7 + b.i, f = 0.72 + 0.28 * (0.5 + 0.5 * Math.sin(e.t * (2.1 + hash(s) * 1.4) + s) * Math.sin(e.t * (3.7 + hash(s + 1) * 2) + s * 2)), fl = 1 - e.amt * (1 - f), dy = Math.sin(e.t * 0.9 + s) * 2;
      c.globalAlpha = on * fl; ggShadow(c, e, e.ac, 26 + 30 * fl); c.fillStyle = e.fg; c.fillText(L.ch, x0 + L.x, b.o.y + dy); }
    ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.3, "dark"); });

  add("Breathing Glow", "Grain & glow", "Depth", function (K, e) { var b = ggLine(K, e, 5.6, 0.8, 0.46), c = ggSet(K, b.px), a = ggIO(b.ph, 0.16, 0.14), br = 0.5 - 0.5 * Math.cos(e.t * 2 * Math.PI / 4.8), r = 5 + (8 + 34 * e.amt) * br;   // gentler than the test version (Matthew: "less glow")
    c.globalAlpha = a * (0.3 + 0.25 * br); ggShadow(c, e, e.ac, r * 1.3); c.fillStyle = e.ac; c.fillText(b.w, b.o.x, b.o.y);
    c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.fg, 0.6), r * 0.3); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.25, "dark"); });



  // ---- Tour type (Matthew, 2026-11-14: premium tour-style treatments to go with the Tour looks). Test page only (build.py --tour).
  // Chrome extrusion, rim light, laser outlines, volumetric rays, LED matrix, glass, a floor reflection and spectral edges. Plain
  // canvas drawing only (text, gradients, patterns, shadows, composite modes, dashes), no canvas filters.
  var TT = {};
  function ttDots(r, cell) { var k = Math.round(r * 10) + "|" + cell; if (TT[k]) return TT[k]; var cv = document.createElement("canvas"); cv.width = cv.height = cell; var x = cv.getContext("2d"); x.fillStyle = "#fff"; x.beginPath(); x.arc(cell / 2, cell / 2, r, 0, Math.PI * 2); x.fill(); TT[k] = cv; return cv; }
  function ttChrome(c, top, h, sh) {   // a chrome ramp with a highlight band at sh (0..1)
    var g = c.createLinearGradient(0, top, 0, top + h); g.addColorStop(0, "#f4f6fa"); g.addColorStop(0.42, "#b4bac5"); g.addColorStop(0.56, "#4a4f5a"); g.addColorStop(1, "#1d2027"); return g;   // one reflection: bright above, falling to dark (Matthew 2026-11-26: the second rise at the bottom read as a double reflection)
  }

  add("Chrome Extrude", "Tour type", "Depth", function (K, e) { var b = ggLine(K, e, 4.6, 0.78, 0.44), c = ggSet(K, b.px), a = ggIO(b.ph, 0.08, 0.08), n = 6 + Math.round(e.amt * 16), dx = b.px * 0.006, dy = b.px * 0.008;
    for (var i = n; i >= 1; i--) { var k = i / n; c.globalAlpha = a; c.fillStyle = "rgb(" + Math.round(18 + 30 * (1 - k)) + "," + Math.round(19 + 30 * (1 - k)) + "," + Math.round(26 + 38 * (1 - k)) + ")"; c.fillText(b.w, b.o.x + i * dx, b.o.y + i * dy); }   // the extruded sides
    c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.ac, 0.35), 30); c.fillStyle = ttChrome(c, b.o.top, b.o.h); c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c);
    var sx = b.o.x0 - 200 + (b.o.w + 400) * ((e.t * 0.22) % 1); var g = c.createLinearGradient(sx - 120, 0, sx + 120, 0); g.addColorStop(0, "rgba(255,255,255,0)"); g.addColorStop(0.5, "rgba(255,255,255,0.35)"); g.addColorStop(1, "rgba(255,255,255,0)"); c.fillStyle = g; c.fillText(b.w, b.o.x, b.o.y);   // the shine only inside the letters (it was a rect over the glow too: a lit box behind the word, Matthew 2026-11-25)
    c.globalCompositeOperation = "source-over"; c.globalAlpha = 1; ggGrain(K, e, 0.08, "dark"); });

  add("Rim Light", "Tour type", "Backlight", function (K, e) { var b = ggLine(K, e, 4.8, 0.8, 0.46), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1), cx = e.W / 2, cy = e.H / 2;
    var bg = c.createRadialGradient(cx, cy, 0, cx, cy, Math.max(b.o.w, 400) * 0.75); bg.addColorStop(0, ggRGBA(e.ac, 0.55 * e.amt * a)); bg.addColorStop(0.5, ggRGBA(e.ac, 0.18 * e.amt * a)); bg.addColorStop(1, ggRGBA(e.ac, 0)); c.fillStyle = bg; c.fillRect(0, 0, e.W, e.H);
    c.globalAlpha = a; c.lineWidth = Math.max(2, b.px * 0.025); var rg = c.createLinearGradient(b.o.x0, b.o.top, b.o.x0 + b.o.w, b.o.top + b.o.h); rg.addColorStop(0, "#ffffff"); rg.addColorStop(0.5, ggRGBA(e.ac, 0.9)); rg.addColorStop(1, "rgba(255,255,255,0.25)");
    ggShadow(c, e, e.ac, 22); c.strokeStyle = rg; c.strokeText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.fillStyle = "#07070a"; c.fillText(b.w, b.o.x, b.o.y); c.globalAlpha = 1; ggGrain(K, e, 0.1, "dark"); e.glowAdd = 0.2; });

  add("Laser Outline", "Tour type", "Dash speed", function (K, e) { var b = ggLine(K, e, 4.6, 0.82, 0.48), c = ggSet(K, b.px), a = ggIO(b.ph, 0.06, 0.06), dl = b.px * 0.35;
    c.globalAlpha = a * 0.25; c.lineWidth = Math.max(1, b.px * 0.008); c.strokeStyle = e.fg; c.strokeText(b.w, b.o.x, b.o.y);
    c.globalAlpha = a; c.setLineDash([dl, dl * 0.6]); c.lineDashOffset = -e.t * b.px * (0.3 + 2.2 * e.amt); c.lineWidth = Math.max(1.5, b.px * 0.014); ggShadow(c, e, e.ac, 20); c.strokeStyle = e.ac; c.strokeText(b.w, b.o.x, b.o.y);
    ggShadow(c, e, "#fff", 5); c.lineWidth = Math.max(1, b.px * 0.006); c.strokeStyle = "#ffffff"; c.strokeText(b.w, b.o.x, b.o.y); c.setLineDash([]); c.lineDashOffset = 0; ggNoShadow(c); c.globalAlpha = 1; e.glowAdd = 0.3; });

  add("Volumetric Title", "Tour type", "Rays", function (K, e) { var b = ggLine(K, e, 4.8, 0.74, 0.42), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1), cx = e.W / 2, cy = b.o.top + b.o.h * 0.5, n = 14;
    c.globalCompositeOperation = "lighter"; for (var i = n; i >= 1; i--) { var s = 1 + i * (0.0052 + 0.0135 * e.amt) * (0.85 + 0.15 * Math.sin(e.t * 1.3)); c.save(); c.translate(cx, cy); c.scale(s, s); c.translate(-cx, -cy); c.globalAlpha = a * 0.09 * (1 - i / (n + 1)); c.fillStyle = e.ac; c.fillText(b.w, b.o.x, b.o.y); c.restore(); }
    c.globalCompositeOperation = "source-over"; c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.ac, 0.8), 18); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.12, "dark"); e.glowAdd = 0.25; });

  add("LED Matrix", "Tour type", "Pixel size", function (K, e) { var b = ggLine(K, e, 4.4, 0.86, 0.56), c = ggSet(K, b.px), a = ggIO(b.ph, 0.05, 0.05), cell = Math.round(7 + e.amt * 9);
    c.globalAlpha = a; var g = c.createLinearGradient(b.o.x0, 0, b.o.x0 + b.o.w, 0), sh = (e.t * 0.3) % 1; g.addColorStop(0, e.fg); g.addColorStop(Math.max(0, sh - 0.15), e.fg); g.addColorStop(sh, "#ffffff"); g.addColorStop(Math.min(1, sh + 0.15), e.ac); g.addColorStop(1, e.ac);
    c.fillStyle = g; c.fillText(b.w, b.o.x, b.o.y); c.globalAlpha = 1;
    c.save(); c.globalCompositeOperation = "destination-in"; c.fillStyle = c.createPattern(ttDots(cell * 0.36, cell), "repeat"); c.fillRect(0, 0, e.W, e.H); c.restore();
    c.save(); c.globalCompositeOperation = "destination-over"; c.globalAlpha = a * 0.35; ggShadow(c, e, e.ac, 26); c.fillStyle = ggRGBA(e.ac, 0.25); c.fillText(b.w, b.o.x, b.o.y); c.restore(); ggNoShadow(c); e.glowAdd = 0.35; });

  add("Glass Plate", "Tour type", "Glass", function (K, e) { var b = ggLine(K, e, 4.8, 0.66, 0.36), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1), pw = b.o.w + b.px * 0.9, ph = b.o.h + b.px * 0.8, px0 = e.W / 2 - pw / 2, py0 = e.H / 2 - ph / 2, rr = b.px * 0.18;
    c.globalAlpha = a; c.beginPath(); c.moveTo(px0 + rr, py0); c.arcTo(px0 + pw, py0, px0 + pw, py0 + ph, rr); c.arcTo(px0 + pw, py0 + ph, px0, py0 + ph, rr); c.arcTo(px0, py0 + ph, px0, py0, rr); c.arcTo(px0, py0, px0 + pw, py0, rr); c.closePath();
    var pg = c.createLinearGradient(0, py0, 0, py0 + ph); pg.addColorStop(0, "rgba(255,255,255," + (0.1 + 0.12 * e.amt) + ")"); pg.addColorStop(1, "rgba(255,255,255," + (0.02 + 0.04 * e.amt) + ")"); c.fillStyle = pg; ggShadow(c, e, "rgba(0,0,0,0.5)", 30); c.fill(); ggNoShadow(c);
    c.lineWidth = 1.5; c.strokeStyle = "rgba(255,255,255,0.35)"; c.stroke(); c.save(); c.clip(); var sx = px0 - 300 + (pw + 600) * ((e.t * 0.12) % 1); var sg = c.createLinearGradient(sx - 160, 0, sx + 160, 0); sg.addColorStop(0, "rgba(255,255,255,0)"); sg.addColorStop(0.5, "rgba(255,255,255,0.16)"); sg.addColorStop(1, "rgba(255,255,255,0)"); c.fillStyle = sg; c.fillRect(px0, py0, pw, ph); c.restore();
    var tg = c.createLinearGradient(0, b.o.top, 0, b.o.top + b.o.h); tg.addColorStop(0, "#ffffff"); tg.addColorStop(1, ggRGBA(e.fg, 0.75)); c.fillStyle = tg; c.fillText(b.w, b.o.x, b.o.y); c.globalAlpha = 1; });

  add("Floor Reflection", "Tour type", "Reflection", function (K, e) { var b = ggLine(K, e, 4.6, 0.74, 0.3), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1), lift = b.o.h * 0.62, fy = b.o.top + b.o.h - lift + b.o.h * 0.08;
    c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.ac, 0.5), 20); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y - lift); ggNoShadow(c);
    c.save(); c.beginPath(); c.rect(0, fy, e.W, e.H - fy); c.clip(); c.translate(0, fy * 2); c.scale(1, -1); c.globalAlpha = a * 0.35 * e.amt; c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y - lift); c.restore();
    c.save(); c.globalCompositeOperation = "destination-out"; var fg2 = c.createLinearGradient(0, fy, 0, fy + b.o.h * 0.9); fg2.addColorStop(0, "rgba(0,0,0,0.2)"); fg2.addColorStop(1, "rgba(0,0,0,1)"); c.fillStyle = fg2; c.fillRect(0, fy, e.W, e.H - fy); c.restore();
    var lg = c.createLinearGradient(b.o.x0 - 200, 0, b.o.x0 + b.o.w + 200, 0); lg.addColorStop(0, ggRGBA(e.ac, 0)); lg.addColorStop(0.5, ggRGBA(e.ac, 0.95 * a)); lg.addColorStop(1, ggRGBA(e.ac, 0)); ggShadow(c, e, e.ac, 18); c.fillStyle = lg; c.fillRect(b.o.x0 - 200, fy - 1, b.o.w + 400, 2.5); ggNoShadow(c); c.globalAlpha = 1; e.glowAdd = 0.15; });

  add("Spectrum Edge", "Tour type", "Split", function (K, e) { var b = ggLine(K, e, 4.4, 0.8, 0.46), c = ggSet(K, b.px), a = ggIO(b.ph, 0.06, 0.06), d = 1.5 + 6 * e.amt * (0.7 + 0.3 * Math.sin(e.t * 1.7));
    c.globalCompositeOperation = "lighter"; c.globalAlpha = a * 0.9; c.fillStyle = "rgb(255,60,40)"; c.fillText(b.w, b.o.x - d, b.o.y); c.fillStyle = "rgb(40,255,140)"; c.fillText(b.w, b.o.x, b.o.y - d * 0.3); c.fillStyle = "rgb(60,90,255)"; c.fillText(b.w, b.o.x + d, b.o.y);
    c.globalCompositeOperation = "source-over"; c.globalAlpha = a; c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y);
    var y = b.o.top + b.o.h * 0.5, fl = c.createLinearGradient(0, 0, e.W, 0); fl.addColorStop(0, "rgba(80,120,255,0)"); fl.addColorStop(0.5, "rgba(200,220,255," + (0.7 * a) + ")"); fl.addColorStop(1, "rgba(255,140,60,0)");
    c.globalCompositeOperation = "lighter"; c.fillStyle = fl; c.fillRect(0, y - 1, e.W, 2); c.globalCompositeOperation = "source-over"; c.globalAlpha = 1; e.glowAdd = 0.2; });

  function ttRays(K, e, b, c, a, ox, oy, tint, n, reach) { c.globalCompositeOperation = "lighter"; for (var i = n; i >= 1; i--) { var s = 1 + i * reach; c.save(); c.translate(ox, oy); c.scale(s, s); c.translate(-ox, -oy); c.globalAlpha = a * 0.09 * (1 - i / (n + 1)); c.fillStyle = typeof tint === "function" ? tint(i / n) : tint; c.fillText(b.w, b.o.x, b.o.y); c.restore(); } c.globalCompositeOperation = "source-over"; }
  add("Volumetric Down", "Tour type", "Rays", function (K, e) { var b = ggLine(K, e, 4.8, 0.74, 0.4), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1);   // light from above: the rays fall below the word
    ttRays(K, e, b, c, a, e.W / 2, b.o.top - e.H * 0.6, e.ac, 16, 0.007 + 0.016 * e.amt);
    c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.ac, 0.7), 16); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.1, "dark"); e.glowAdd = 0.25; });
  add("Volumetric Sweep", "Tour type", "Rays", function (K, e) { var b = ggLine(K, e, 4.8, 0.74, 0.42), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1), ox = e.W / 2 + Math.sin(e.t * 0.7) * b.o.w * 0.6;   // the light source glides behind the word
    ttRays(K, e, b, c, a, ox, b.o.top + b.o.h * 0.5, e.ac, 16, 0.005 + 0.013 * e.amt);
    c.globalAlpha = a; ggShadow(c, e, ggRGBA(e.ac, 0.7), 16); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.1, "dark"); e.glowAdd = 0.25; });
  add("Volumetric Spectrum", "Tour type", "Rays", function (K, e) { var b = ggLine(K, e, 4.8, 0.74, 0.42), c = ggSet(K, b.px), a = ggIO(b.ph, 0.1, 0.1);   // rays that shift through the spectrum as they spread
    ttRays(K, e, b, c, a, e.W / 2, b.o.top + b.o.h * 0.5, function (k) { var h0 = k + e.t * 0.05; return "rgb(" + Math.round(127 + 127 * Math.cos(6.283 * h0)) + "," + Math.round(127 + 127 * Math.cos(6.283 * (h0 + 0.33))) + "," + Math.round(127 + 127 * Math.cos(6.283 * (h0 + 0.67))) + ")"; }, 16, 0.005 + 0.016 * e.amt);
    c.globalAlpha = a; ggShadow(c, e, "rgba(255,255,255,0.6)", 14); c.fillStyle = e.fg; c.fillText(b.w, b.o.x, b.o.y); ggNoShadow(c); c.globalAlpha = 1; ggGrain(K, e, 0.1, "dark"); e.glowAdd = 0.25; });

  // Vellum Sweep: a soft accent sheen crossing clean type, with a faint accent halo behind it (2026-11-19)
  add("Vellum Sweep", "Tour type", "Sheen width", function (K, e) { var b = ggLine(K, e, 4.6, 0.84, 0.5), c = ggSet(K, b.px), a = ggIO(b.ph, 0.08, 0.08), sh = (e.t * 0.23 + 0.17) % 1, w = 0.07 + e.amt * 0.22;
    c.globalAlpha = a; var g = c.createLinearGradient(b.o.x0 - b.o.w * 0.2, 0, b.o.x0 + b.o.w * 1.2, 0); g.addColorStop(0, e.fg); g.addColorStop(Math.max(0, sh - w), e.fg); g.addColorStop(sh, e.ac); g.addColorStop(Math.min(1, sh + w), e.fg); g.addColorStop(1, e.fg);
    c.fillStyle = g; c.fillText(b.w, b.o.x, b.o.y);
    c.save(); c.globalCompositeOperation = "destination-over"; c.globalAlpha = a * 0.22; ggShadow(c, e, e.ac, 18); c.fillStyle = ggRGBA(e.ac, 0.2); c.fillText(b.w, b.o.x, b.o.y); c.restore(); ggNoShadow(c); c.globalAlpha = 1; e.glowAdd = 0.2; });

  window.AltarTextFX = { TREATMENTS: T, FLOWS: FLOWS, Fx: Fx, thumb: thumb };
})();
