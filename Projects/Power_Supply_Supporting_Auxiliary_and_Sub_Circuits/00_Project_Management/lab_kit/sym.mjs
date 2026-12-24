/* Schematic helper used at build time. It draws SVG and records pins and wires, so the drawing's own netlist can be checked against the simulated one. */
export function Sch() {
  const wires = [], parts = [], texts = [], segs = [], bodies = [], pins = {}, nets = [], esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');
  const f1 = v => +v.toFixed(1), P = s => s.trim().split(/\s+/).map(q => q.split(',').map(Number));
  const seg = (a, b, own) => { if (a[0] !== b[0] || a[1] !== b[1]) segs.push({ a, b, own }); };
  const lead = (a, b, own) => { seg(a, b, own); wires.push(`M${f1(a[0])},${f1(a[1])} L${f1(b[0])},${f1(b[1])}`); };
  const W = (s, fs) => [...s].length * fs * 0.6;
  const text = (x, y, s, o = {}) => {
    const cls = o.c || 'vl', fs = o.fs || (cls === 'nm' ? 12 : 11), a = o.a || 'start', w = W(o.w || (o.k ? s + '0' : s), fs), x0 = a === 'end' ? x - w : a === 'middle' ? x - w / 2 : x;
    texts.push({ s: o.w || s, x0, x1: x0 + w, y0: y - fs * 0.72, y1: y + fs * 0.18, in: !!o.in });
    parts.push(`<text class="${cls}" x="${f1(x)}" y="${f1(y)}"${a !== 'start' ? ` text-anchor="${a}"` : ''}${o.id ? ` id="${o.id}"` : ''}${o.k ? ` data-k="${o.k}"` : ''}${o.col ? ` style="fill:var(--${o.col})"` : ''}>${esc(s)}</text>`);
  };
  const label = (x, y, w, h, nm, v, o) => {                                     // name and value beside a body whose half sizes are w, h
    const lp = o.lp || (h > w ? 'r' : 't'), vis = nm !== '' && o.nm !== '', n = o.nm ?? nm, two = v !== undefined && v !== '', id = o.id, dx = o.dx || 0, dy = o.dy || 0;
    const put = (X, Y, a) => { if (vis) text(X + dx, Y + dy, n, { c: 'nm', a }); if (two) text(X + dx, Y + dy + (vis ? 13 : 0), v, { a, id, w: o.w, k: o.k }); };
    if (lp === 'r') put(x + w + 7, y - (two && vis ? 2 : -4), 'start'); else if (lp === 'l') put(x - w - 7, y - (two && vis ? 2 : -4), 'end'); else if (lp === 't') put(x, y - h - (two && vis ? 18 : 5), 'middle'); else if (lp === 'b') put(x, y + h + 13, 'middle');
  };
  const wrap = (name, inner, tip) => parts.push(`<g id="el-${name}"${tip ? ` data-tip="${esc(tip).replace(/"/g, '&quot;')}"` : ''}>${inner}</g>`);
  const SYM = {                                                                   // drawn along +x, [half length, half height, path, extra]
    R: [16, 7, 'M-16,0 L-13.3,-7 L-8,7 L-2.7,-7 L2.7,7 L8,-7 L13.3,7 L16,0'], C: [3.5, 12, 'M-3.5,-12 V12 M3.5,-12 V12'], CP: [3.5, 12, 'M-3.5,-12 V12 M6,-11 Q1,0 6,11', '+'],
    L: [20, 6, 'M-20,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0'], D: [8.5, 9, 'M-8.5,-9 V9 L8.5,0 Z M8.5,-9 V9'], Z: [8.5, 10, 'M-8.5,-9 V9 L8.5,0 Z M5.5,-11 L8.5,-9 V9 L11.5,11'],
    SK: [8.5, 9, 'M-8.5,-9 V9 L8.5,0 Z M8.5,-9 V9 M8.5,-9 H12.5 V-6 M8.5,9 H4.5 V6'], LED: [8.5, 9, 'M-8.5,-9 V9 L8.5,0 Z M8.5,-9 V9 M-1,-12 L5,-18 M2,-18 H5 V-15 M5,-10 L11,-16 M8,-16 H11 V-13'],
    V: [14, 14, 'M-14,0 a14,14 0 1 0 28,0 a14,14 0 1 0 -28,0 M-9,0 H-3 M-6,-3 V3 M7,-3 V3'], AC: [14, 14, 'M-14,0 a14,14 0 1 0 28,0 a14,14 0 1 0 -28,0', '~'], I: [14, 14, 'M-14,0 a14,14 0 1 0 28,0 a14,14 0 1 0 -28,0 M-8,0 H8 M3,-5 L8,0 L3,5'],
    F: [15, 6, 'M-15,-6 H15 V6 H-15 Z M-15,0 H15'], NTC: [16, 10, 'M-16,-6 H16 V6 H-16 Z M-14,11 L10,-11 H16'], BAT: [6, 13, 'M-6,-13 V13 M-1,-7 V7 M4,-13 V13 M9,-7 V7'], SP: [1, 1, ''], CT: [20, 6, 'M-20,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0 a5,5 0 0 1 10,0']
  };
  const h = {
    w: (...ss) => ss.forEach(s => { const p = P(s); for (let i = 1; i < p.length; i++) seg(p[i - 1], p[i], 'w'); wires.push('M' + p.map(q => q.join(',')).join(' L')); }),
    two: (k, name, x1, y1, x2, y2, v, o = {}) => {
      const [hl, hh, d, ex] = SYM[k], len = Math.hypot(x2 - x1, y2 - y1), ux = (x2 - x1) / len, uy = (y2 - y1) / len, m = o.at != null ? o.at : len / 2, cx = x1 + ux * m, cy = y1 + uy * m, ang = Math.atan2(uy, ux) * 180 / Math.PI, vert = Math.abs(uy) > 0.5;
      if (len < 2 * hl) throw new Error(name + ' too short'); lead([x1, y1], [cx - ux * hl, cy - uy * hl], name); lead([cx + ux * hl, cy + uy * hl], [x2, y2], name); const bw = vert ? hh : hl, bh = vert ? hl : hh; bodies.push({ n: name, x0: cx - bw, x1: cx + bw, y0: cy - bh, y1: cy + bh });
      let inner = `<path class="p" transform="translate(${f1(cx)},${f1(cy)}) rotate(${f1(ang)})${o.fl ? ' scale(1,-1)' : ''}" d="${d}"/>`; if (ex === '~') inner += `<path class="p" d="M${f1(cx - 8)},${f1(cy)} q4,-9 8,0 q4,9 8,0"/>`; if (ex === '+') inner += `<path class="p" style="stroke-width:1.4" d="M${f1(cx - ux * 11 + uy * 9 - 3)},${f1(cy - uy * 11 - ux * 9)} h6 m-3,-3 v6"/>`;
      wrap(name, inner + `<rect x="${f1(cx - bw - 3)}" y="${f1(cy - bh - 3)}" width="${f1(2 * bw + 6)}" height="${f1(2 * bh + 6)}" fill="transparent"/>`, o.tip); pins[name] = { k: k === 'CP' ? 'C' : k, p: [[x1, y1], [x2, y2]] }; label(cx, cy, bw, bh, name, v, { lp: vert ? 'r' : 't', ...o });
    },
    /* switch with a moving blade: two paths, the engine shows one of them */
    S: (name, x1, y1, x2, y2, v, o = {}) => {
      const len = Math.hypot(x2 - x1, y2 - y1), ux = (x2 - x1) / len, uy = (y2 - y1) / len, cx = (x1 + x2) / 2, cy = (y1 + y2) / 2, ang = Math.atan2(uy, ux) * 180 / Math.PI, vert = Math.abs(uy) > 0.5; lead([x1, y1], [cx - ux * 13, cy - uy * 13], name); lead([cx + ux * 13, cy + uy * 13], [x2, y2], name);
      const bw = vert ? 11 : 13, bh = vert ? 13 : 11; bodies.push({ n: name, x0: cx - bw, x1: cx + bw, y0: cy - bh, y1: cy + bh });
      wrap(name, `<g transform="translate(${f1(cx)},${f1(cy)}) rotate(${f1(ang)})${o.fl ? ' scale(1,-1)' : ''}"><circle class="body" cx="-13" cy="0" r="2.6"/><circle class="body" cx="13" cy="0" r="2.6"/><path class="p sw0" d="M-11,-1.5 L9,-11"/><path class="p sw1" d="M-10.4,0 H10.4"/></g><rect x="${f1(cx - bw - 3)}" y="${f1(cy - bh - 3)}" width="${f1(2 * bw + 6)}" height="${f1(2 * bh + 6)}" fill="transparent"/>`, o.tip); pins[name] = { k: 'S', p: [[x1, y1], [x2, y2]] }; label(cx, cy, bw, bh, name, v, { lp: vert ? 'r' : 't', ...o });
    },
    /* three-pin devices: gate/base on the left, drain/collector up; r rotates, fx/fy mirror */
    three: (k, name, x, y, v, o = {}) => {
      const fx = o.fx ? -1 : 1, fy = o.fy ? -1 : 1, r = (o.r || 0) * Math.PI / 180, tr = ([a, b]) => { a *= fx; b *= fy; return [Math.round((x + a * Math.cos(r) - b * Math.sin(r)) * 10) / 10, Math.round((y + a * Math.sin(r) + b * Math.cos(r)) * 10) / 10]; };
      const pd = [[0, -22], [-26, 0], [0, 22]].map(tr), T = `translate(${x},${y}) rotate(${o.r || 0}) scale(${fx},${fy})`; let d, lp = [[0, -14], [-15, 0], [0, 14]];
      if (k === 'NM' || k === 'PM') d = `M-14,-9 V9 M-9,-12 V-5 M-9,-3.5 V3.5 M-9,5 V12 M-9,-8.5 H0 V-14 M-9,8.5 H0 V14 M-9,0 H0 V8.5 ${k === 'NM' ? 'M-4,-3 L-8,0 L-4,3' : 'M-6,-3 L-2,0 L-6,3'}`;
      else if (k === 'IG') d = 'M-14,-9 V9 M-9,-11 V11 M-9,-5 L0,-12 V-14 M-9,5 L0,12 V14 M-5,12 L0,12 L-1.5,7'; else { d = 'M-9,-11 V11 M-9,-5 L0,-13 V-14 M-9,5 L0,13 V14 ' + (k === 'NPN' ? 'M-5.6,11.6 L-0.6,12.4 L-2.4,7.6' : 'M-3.6,5.4 L-8.4,4.6 L-6.6,9.4'); lp = [[0, -14], [-9, 0], [0, 14]]; }
      const own = name; pd.forEach((p, i) => lead(tr(lp[i]), p, own)); const cs = [[-16, -15], [6, 15], [-16, 15], [6, -15]].map(tr), x0 = Math.min(...cs.map(c => c[0])), x1 = Math.max(...cs.map(c => c[0])), y0 = Math.min(...cs.map(c => c[1])), y1 = Math.max(...cs.map(c => c[1])); bodies.push({ n: name, x0, x1, y0, y1 });
      wrap(name, `<path class="p" transform="${T}" d="${d}"/><rect x="${f1(x0 - 2)}" y="${f1(y0 - 2)}" width="${f1(x1 - x0 + 4)}" height="${f1(y1 - y0 + 4)}" fill="transparent"/>`, o.tip);
      pins[name] = { k, p: pd }; label((x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, name, v, { lp: o.fx ? 'l' : 'r', ...o });
    },
    /* op amp or comparator: + on top unless inv; pins out, plus, minus */
    op: (name, x, y, v, o = {}) => {
      const m = o.fx ? -1 : 1, up = o.inv ? 1 : -1, pin = [[x + 30 * m, y], [x - 30 * m, y + 10 * up], [x - 30 * m, y - 10 * up]]; lead([x + 20 * m, y], pin[0], name); lead([x - 18 * m, y + 10 * up], pin[1], name); lead([x - 18 * m, y - 10 * up], pin[2], name); bodies.push({ n: name, x0: x - 20, x1: x + 20, y0: y - 20, y1: y + 20 });
      wrap(name, `<path class="body" d="M${x - 18 * m},${y - 20} V${y + 20} L${x + 20 * m},${y} Z"/><path class="p" style="stroke-width:1.5" d="M${x - 13 * m - 3},${y + 10 * up} h6 m-3,-3 v6 M${x - 13 * m - 3},${y - 10 * up} h6"/>`, o.tip); pins[name] = { k: 'OP', p: pin }; label(x, y, 20, 20, name, v, { lp: 't', ...o });
    },
    /* block with named pins {NAME: [side, offset]}; side l r t b */
    box: (name, x, y, w, hh, lines, o = {}) => {
      bodies.push({ n: name, x0: x, x1: x + w, y0: y, y1: y + hh, box: 1 }); wrap(name, `<rect class="body" x="${x}" y="${y}" width="${w}" height="${hh}" rx="4"/>`, o.tip); const ps = {};
      for (const [pn, [s, d, show]] of Object.entries(o.pins || {})) { const p = s === 'l' ? [x, y + d] : s === 'r' ? [x + w, y + d] : s === 't' ? [x + d, y] : [x + d, y + hh]; ps[pn] = p; if (show !== 0) text(s === 'l' ? p[0] + 5 : s === 'r' ? p[0] - 5 : p[0], s === 't' ? p[1] + 13 : s === 'b' ? p[1] - 5 : p[1] + 4, typeof show === 'string' ? show : pn, { a: s === 'l' ? 'start' : s === 'r' ? 'end' : 'middle', in: 1 }); }
      const n = lines.length, cy = o.ty ?? y + hh / 2; lines.forEach((l, i) => { const [s, c, id, wd] = Array.isArray(l) ? l : [l, i ? 'vl' : 'nm']; text(o.tx ?? x + w / 2, cy + (i - (n - 1) / 2) * 13 + 4, s, { c: c || 'vl', a: 'middle', ...(id && id[0] === '$' ? { k: id.slice(1) } : { id }), in: 1, w: wd }); }); pins[name] = { k: 'BOX', q: ps };
    },
    gate: (name, x, y, sym, o = {}) => { const m = o.n || 2, ins = Array.from({ length: m }, (_, i) => [x - 24, y + (i - (m - 1) / 2) * 14]); bodies.push({ n: name, x0: x - 14, x1: x + 14, y0: y - 15, y1: y + 15 }); ins.forEach(p => lead(p, [x - 14, p[1]], name)); lead([x + (o.inv ? 20 : 14), y], [x + 28, y], name); wrap(name, `<rect class="body" x="${x - 14}" y="${y - 15}" width="28" height="30" rx="2"/>${o.inv ? `<circle class="body" cx="${x + 17}" cy="${y}" r="3"/>` : ''}`, o.tip); text(x, y + 5, sym, { c: 'nm', a: 'middle', in: 1 }); pins[name] = { k: 'GATE', p: [[x + 28, y], ...ins] }; if (o.lab !== 0) label(x, y, 14, 15, name, o.v, { lp: 't', ...o }); },
    /* transformer: vertical windings, pins p1 p2 s1 s2 */
    T: (name, x, y, v, o = {}) => {
      const t = o.t || 4, H = t * 10, arc = (X, s) => `M${X},${y} ` + `a5,5 0 0 ${s} 0,10 `.repeat(t), dp = o.dot ? o.dot : ['t', 't']; bodies.push({ n: name, x0: x - 14, x1: x + 14, y0: y, y1: y + H });
      wrap(name, `<path class="p" d="${arc(x - 14, 1)} ${arc(x + 14, 0)} M${x - 3},${y - 2} V${y + H + 2} M${x + 3},${y - 2} V${y + H + 2}"/><circle class="dot" cx="${x - 20}" cy="${dp[0] === 't' ? y + 4 : y + H - 4}" r="2.4"/><circle class="dot" cx="${x + 20}" cy="${dp[1] === 't' ? y + 4 : y + H - 4}" r="2.4"/><rect x="${x - 16}" y="${y}" width="32" height="${H}" fill="transparent"/>`, o.tip);
      pins[name] = { k: 'T', p: [[x - 14, y], [x - 14, y + H], [x + 14, y], [x + 14, y + H]] }; nets.push(...pins[name].p.map(p => ({ p }))); label(x, y + H / 2, 14, H / 2, name, v, { lp: 't', ...o });
    },
    g: (x, y, net = 'GND', o = {}) => { nets.push({ p: [x, y], net: 'g:' + net }); bodies.push({ n: 'gnd', x0: x - 11, x1: x + 11, y0: y, y1: y + 10 }); parts.push(`<path class="p" d="M${x - 11},${y} H${x + 11} M${x - 7},${y + 5} H${x + 7} M${x - 3},${y + 10} H${x + 3}"/>`); if (o.t) text(x + 15, y + 9, o.t === 1 ? net : o.t); },
    v: (x, y, net, o = {}) => { nets.push({ p: [x, y], net: 'v:' + net }); const s = o.s || 'r', c = 'sup'; parts.push(`<path class="p" d="M${x - 10},${y} H${x + 10}"/>`); s === 't' ? text(x, y - 5, o.t || net, { c, a: 'middle', id: o.id, k: o.k }) : text(s === 'r' ? x + 14 : x - 14, y + 4, o.t || net, { c, a: s === 'r' ? 'start' : 'end', id: o.id, k: o.k }); },
    port: (x, y, net, o = {}) => { nets.push({ p: [x, y], net: 'n:' + net }); parts.push(`<circle class="body" cx="${x}" cy="${y}" r="3.4"/>`); if (o.s !== 0) text(o.s === 'l' ? x - 8 : o.s === 't' ? x : x + 8, o.s === 't' ? y - 8 : y + 4, o.t || net, { c: 'sup', a: o.s === 'l' ? 'end' : o.s === 't' ? 'middle' : 'start' }); },
    t: text, raw: s => parts.push(s), body: (n, x0, y0, x1, y1) => bodies.push({ n, x0, x1, y0, y1 })
  };
  for (const k of Object.keys(SYM)) h[k] = (...a) => h.two(k, ...a); for (const k of ['NM', 'PM', 'NPN', 'PNP', 'IG']) h[k] = (...a) => h.three(k, ...a);
  const on = (p, s) => { const [x, y] = p, { a, b } = s, l = Math.hypot(b[0] - a[0], b[1] - a[1]), d = Math.abs((b[0] - a[0]) * (a[1] - y) - (a[0] - x) * (b[1] - a[1])) / l, u = ((x - a[0]) * (b[0] - a[0]) + (y - a[1]) * (b[1] - a[1])) / (l * l); return d < 0.6 && u > -0.6 / l && u < 1 + 0.6 / l; };
  h.done = () => {
    const par = segs.map((_, i) => i), find = i => par[i] === i ? i : par[i] = find(par[i]), join = (i, j) => { par[find(i)] = find(j); }, same = (p, q) => Math.abs(p[0] - q[0]) < 0.6 && Math.abs(p[1] - q[1]) < 0.6, cnt = {}, dots = [];
    segs.forEach((s, i) => segs.forEach((r, j) => { if (i !== j && (on(s.a, r) || on(s.b, r))) join(i, j); }));
    const ends = segs.flatMap(s => [s.a, s.b]); for (const p of ends) { const key = p.map(v => Math.round(v)).join(); if (cnt[key]) continue; cnt[key] = 1; const e = ends.filter(q => same(p, q)).length + segs.filter(s => on(p, s) && !same(p, s.a) && !same(p, s.b)).length * 2; if (e >= 3) dots.push(p); }
    const netAt = p => { const i = segs.findIndex(s => on(p, s)); return i < 0 ? null : find(i); }, lab = {}; for (const n of nets) if (n.net) { const i = netAt(n.p); if (i == null) continue; if (lab[n.net] != null) join(lab[n.net], i); lab[n.net] = i; }
    return { svg: `<g class="w"><path d="${wires.join(' ')}"/></g>@@LANES@@${parts.join('')}<g>${dots.map(([x, y]) => `<circle class="dot" cx="${x}" cy="${y}" r="3.1"/>`).join('')}</g>`, texts, segs, bodies, pins, nets, netAt, on, dots };
  };
  return h;
}
