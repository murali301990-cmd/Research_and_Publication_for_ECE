// Creative Semantic Color System — the single source of every colour used by the math & ECE animation
// sandboxes and the Live Sandbox Runner. Each mathematical role (reference, valid/positive, excluded/
// negative, |·| magnitude, + / × / sign-flip operations, equality, ECE signal overlays) has one semantic
// token; the three presets share the same keys, so a sandbox never names a hex colour in its draw loop:
// it asks the runtime for WB.c("positive"), WB.c("negative"), ...
//
// Sandboxes get this file as the `window.WB` runtime (buildSandboxRuntime): the runner injects it next to
// the bridge, and `npm run colors:sync` writes the same code to <project>/09_Interactive_Sandboxes/vendor/
// wb-colors.js so a lesson opened on its own looks the same. `npm run check:colors` verifies WCAG contrast,
// colour-blind separation, the vendor copies and that no sandbox script hard-codes a colour.
//
// Colour-blind safety: hues follow the spec; lightness was tuned per preset so every meaningful pair stays
// apart under protan/deutan/tritan simulation (scripts/wb-colors.mjs), and "negative" is also drawn dashed.
//
// No imports on purpose: Node runs this file directly (type stripping) for the sync/check scripts, and the
// exported helpers are self-contained so their source can be embedded into the sandbox runtime.

export const ROLE_KEYS = [
  "anchor",
  "positive",
  "positiveHi",
  "negative",
  "magnitude",
  "magnitudeHi",
  "opAdd",
  "opScale",
  "opFlip",
  "equality",
  "signalIn",
  "signalRect",
  "threshold",
] as const;
export type RoleKey = (typeof ROLE_KEYS)[number];

export const SURFACE_KEYS = ["bg", "panel", "panel2", "line", "grid", "text", "muted", "accent", "onAccent"] as const;
export type SurfaceKey = (typeof SURFACE_KEYS)[number];

export type PresetId = "luminous" | "phosphor" | "swiss";

export interface Preset {
  id: PresetId;
  label: string;
  mode: "dark" | "light";
  /** Canvas/SVG glow strength in px (0 = flat publication style). */
  glow: number;
  surface: Record<SurfaceKey, string>;
  roles: Record<RoleKey, string>;
}

/** Legend metadata. Gradient roles (positive, magnitude) show their two-stop swatch; *Hi keys are gradient ends only. */
export const ROLE_META: Record<RoleKey, { label: string; symbol: string; legend: boolean; gradient?: RoleKey; dashed?: boolean }> = {
  anchor: { label: "Reference / origin", symbol: "0 · a", legend: true },
  positive: { label: "Valid / positive", symbol: "> ≥ TRUE", legend: true, gradient: "positiveHi" },
  positiveHi: { label: "Valid (gradient end)", symbol: "", legend: false },
  negative: { label: "Excluded / negative", symbol: "FALSE", legend: true, dashed: true },
  magnitude: { label: "Distance |·|", symbol: "|x|", legend: true, gradient: "magnitudeHi" },
  magnitudeHi: { label: "Distance (gradient end)", symbol: "", legend: false },
  opAdd: { label: "Add / subtract", symbol: "+c −c", legend: true },
  opScale: { label: "Multiply / divide", symbol: "×k ÷k", legend: true },
  opFlip: { label: "Sign flip", symbol: "×(−k)", legend: true },
  equality: { label: "Equality / exact point", symbol: "=", legend: true },
  signalIn: { label: "Input signal", symbol: "x(t)", legend: true },
  signalRect: { label: "Rectified signal", symbol: "|x(t)|", legend: true },
  threshold: { label: "Threshold limit", symbol: "limit", legend: true },
};

export const PRESETS: Record<PresetId, Preset> = {
  luminous: {
    id: "luminous",
    label: "3B1B Luminous",
    mode: "dark",
    glow: 10,
    surface: {
      bg: "#0F1220",
      panel: "#161A2B",
      panel2: "#1F2539",
      line: "#323A57",
      grid: "#232A40",
      text: "#F8FAFC",
      muted: "#A9B3C8",
      accent: "#22D3EE",
      onAccent: "#0F1220",
    },
    roles: {
      anchor: "#F8FAFC",
      positive: "#22D3EE",
      positiveHi: "#10B981",
      negative: "#FB7185",
      magnitude: "#F59E0B",
      magnitudeHi: "#FBBF24",
      opAdd: "#3B82F6",
      opScale: "#C4B5FD",
      opFlip: "#D946EF",
      equality: "#6EE7B7",
      signalIn: "#4ADE80",
      signalRect: "#F59E0B",
      threshold: "#EF4444",
    },
  },
  phosphor: {
    id: "phosphor",
    label: "ECE Phosphor",
    mode: "dark",
    glow: 14,
    surface: {
      bg: "#050B08",
      panel: "#0B1510",
      panel2: "#122019",
      line: "#22392C",
      grid: "#13241B",
      text: "#E6FFEF",
      muted: "#9CC7AE",
      accent: "#39FF88",
      onAccent: "#050B08",
    },
    roles: {
      anchor: "#E6FFEF",
      positive: "#2DE2E6",
      positiveHi: "#39FF88",
      negative: "#FF5C8A",
      magnitude: "#FFB627",
      magnitudeHi: "#FFD166",
      opAdd: "#3A86FF",
      opScale: "#D4C4FF",
      opFlip: "#FF4FD8",
      equality: "#7CFFCB",
      signalIn: "#39FF14",
      signalRect: "#FFB627",
      threshold: "#FF4040",
    },
  },
  swiss: {
    id: "swiss",
    label: "Swiss High-Contrast",
    mode: "light",
    glow: 0,
    surface: {
      bg: "#FFFFFF",
      panel: "#F4F6FA",
      panel2: "#E7ECF3",
      line: "#C5CEDB",
      grid: "#E4E9F0",
      text: "#0F172A",
      muted: "#475569",
      accent: "#0E7490",
      onAccent: "#FFFFFF",
    },
    roles: {
      anchor: "#0F172A",
      positive: "#0E7490",
      positiveHi: "#047857",
      negative: "#9F1239",
      magnitude: "#B45309",
      magnitudeHi: "#A16207",
      opAdd: "#1E3A8A",
      opScale: "#7C3AED",
      opFlip: "#A21CAF",
      equality: "#0F766E",
      signalIn: "#15803D",
      signalRect: "#B45309",
      threshold: "#7F1D1D",
    },
  },
};

export const DEFAULT_PRESET: PresetId = "luminous";
export const PRESET_IDS = Object.keys(PRESETS) as PresetId[];
export const isPresetId = (v: unknown): v is PresetId => typeof v === "string" && v in PRESETS;

/** Smooth colour morph (e.g. coral → gold when |x| mirrors a negative value). mode "hsl" takes the short hue path. */
export function lerpColor(a: string, b: string, t: number, mode: "rgb" | "hsl" = "hsl"): string {
  const rgb = (c: string): number[] => {
    const s = String(c).trim();
    if (s[0] === "#") {
      const h = s.length === 4 ? s.slice(1).split("").map((x) => x + x).join("") : s.slice(1, 7);
      return [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16));
    }
    const m = s.match(/[\d.]+/g) || ["0", "0", "0"];
    return m.slice(0, 3).map(Number);
  };
  const k = Math.min(1, Math.max(0, t));
  const A = rgb(a), B = rgb(b);
  const hex = (v: number[]) => "#" + v.map((x) => Math.round(Math.min(255, Math.max(0, x))).toString(16).padStart(2, "0")).join("");
  if (mode === "rgb") return hex(A.map((x, i) => x + (B[i] - x) * k));
  const toHsl = (v: number[]) => {
    const [r, g, bl] = v.map((x) => x / 255), mx = Math.max(r, g, bl), mn = Math.min(r, g, bl), l = (mx + mn) / 2, d = mx - mn;
    if (!d) return [0, 0, l];
    const s = d / (1 - Math.abs(2 * l - 1));
    const h = mx === r ? ((g - bl) / d) % 6 : mx === g ? (bl - r) / d + 2 : (r - g) / d + 4;
    return [(h * 60 + 360) % 360, s, l];
  };
  const fromHsl = ([h, s, l]: number[]) => {
    const c = (1 - Math.abs(2 * l - 1)) * s, x = c * (1 - Math.abs(((h / 60) % 2) - 1)), m = l - c / 2;
    const [r, g, bl] = h < 60 ? [c, x, 0] : h < 120 ? [x, c, 0] : h < 180 ? [0, c, x] : h < 240 ? [0, x, c] : h < 300 ? [x, 0, c] : [c, 0, x];
    return [r, g, bl].map((v) => (v + m) * 255);
  };
  const H1 = toHsl(A), H2 = toHsl(B);
  if (H1[1] < 0.02) H1[0] = H2[0];
  if (H2[1] < 0.02) H2[0] = H1[0];
  let dh = H2[0] - H1[0];
  if (dh > 180) dh -= 360;
  if (dh < -180) dh += 360;
  return hex(fromHsl([(H1[0] + dh * k + 360) % 360, H1[1] + (H2[1] - H1[1]) * k, H1[2] + (H2[2] - H1[2]) * k]));
}

/** "#RRGGBB" (+ alpha 0..1) → "rgba(r,g,b,a)". */
export function withAlpha(c: string, alpha: number): string {
  const s = String(c).trim();
  const h = s.length === 4 ? s.slice(1).split("").map((x) => x + x).join("") : s.slice(1, 7);
  const v = [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16));
  return `rgba(${v[0]},${v[1]},${v[2]},${Math.min(1, Math.max(0, alpha))})`;
}

/** WCAG 2.x relative luminance of "#RRGGBB". */
export function luminance(c: string): number {
  const h = c.length === 4 ? c.slice(1).split("").map((x) => x + x).join("") : c.slice(1, 7);
  const [r, g, b] = [0, 2, 4].map((i) => {
    const v = parseInt(h.slice(i, i + 2), 16) / 255;
    return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** WCAG contrast ratio (1..21). AA = 4.5 for text, 3 for large text and graphics. */
export function contrastRatio(a: string, b: string): number {
  const [x, y] = [luminance(a), luminance(b)].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
}

/** The `window.WB` runtime injected into every sandbox (and written to vendor/wb-colors.js). Plain ES5-ish JS. */
export function buildSandboxRuntime(): string {
  const data = JSON.stringify({ presets: PRESETS, meta: ROLE_META, def: DEFAULT_PRESET });
  return `/* wb-colors.js — generated from 14_ECE_Math_Workbench/src/lib/animation-colors.ts by "npm run colors:sync". Do not edit. */
(function(){
if (window.WB && window.WB.__v) return;
var D = ${data};
var lerpColor = (${lerpColor.toString()});
var withAlpha = (${withAlpha.toString()});
var KEY = "wb.palette", listeners = [], legends = [], used = null;
function pick(){
  var q = null; try { q = new URLSearchParams(location.search).get("palette"); } catch (e) {}
  if (q && D.presets[q]) return q;
  try { var s = localStorage.getItem(KEY); if (s && D.presets[s]) return s; } catch (e) {}
  return D.def;
}
var S = { id: pick(), hl: null, pin: null };
function P(){ return D.presets[S.id]; }
function raw(k){ var p = P(); return p.roles[k] || p.surface[k] || p.surface.text; }
function active(){ return S.pin || S.hl; }
/* c(role[, alpha]): the colour to draw with. While a legend pill is hovered, every other role fades back. */
function c(k, a){
  var base = raw(k), h = active();
  if (h && D.meta[k] && k !== h && k !== D.meta[h].gradient) return withAlpha(base, 0.16 * (a == null ? 1 : a));
  return a == null ? base : withAlpha(base, a);
}
function isHl(k){ var h = active(); return !!h && (k === h || k === (D.meta[h] && D.meta[h].gradient)); }
function mix(a, b, t, mode){ var h = active(), col = lerpColor(raw(a), raw(b), t, mode); return h && a !== h && b !== h ? withAlpha(col, 0.16) : col; }
function glowPx(k){ return isHl(k) ? Math.max(14, P().glow + 8) : P().glow; }
function glow(ctx, k){ ctx.shadowColor = raw(k); ctx.shadowBlur = glowPx(k); }
function noGlow(ctx){ ctx.shadowBlur = 0; ctx.shadowColor = "transparent"; }
function grad(ctx, x0, y0, x1, y1, k){ var g = ctx.createLinearGradient(x0, y0, x1, y1), m = D.meta[k]; g.addColorStop(0, c(k)); g.addColorStop(1, c(m && m.gradient ? m.gradient : k)); return g; }
/* SVG: put WB.svgDefs() first in the svg; then fill="url(#wb-g-positive)" or filter="url(#wb-glow-positive)". */
function svgDefs(){
  var o = "<defs>", ks = Object.keys(D.meta);
  for (var i = 0; i < ks.length; i++){ var k = ks[i], m = D.meta[k];
    if (m.gradient) o += '<linearGradient id="wb-g-' + k + '" x1="0" x2="1" y1="0" y2="0"><stop offset="0" stop-color="' + c(k) + '"/><stop offset="1" stop-color="' + c(m.gradient) + '"/></linearGradient>';
    var px = glowPx(k);
    o += '<filter id="wb-glow-' + k + '" x="-50%" y="-50%" width="200%" height="200%">' + (px ? '<feGaussianBlur in="SourceGraphic" stdDeviation="' + (px / 4) + '" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>' : '<feMerge><feMergeNode in="SourceGraphic"/></feMerge>') + '</filter>';
  }
  return o + "</defs>";
}
function pulse(t, hz){ return 0.5 + 0.5 * Math.sin((t || 0) * 2 * Math.PI * (hz || 1)); }
function dash(k){ return D.meta[k] && D.meta[k].dashed ? "6 5" : ""; }
function applyCss(){
  var p = P(), r = document.documentElement, ks = Object.keys(p.surface), i;
  for (i = 0; i < ks.length; i++) r.style.setProperty("--wb-" + ks[i], p.surface[ks[i]]);
  ks = Object.keys(p.roles); for (i = 0; i < ks.length; i++) r.style.setProperty("--wb-" + ks[i], p.roles[ks[i]]);
  r.style.colorScheme = p.mode; r.setAttribute("data-wb-palette", p.id);
}
function css(){
  if (document.getElementById("wb-colors-css")) return;
  var st = document.createElement("style"); st.id = "wb-colors-css";
  st.textContent = ".wb-stage{position:relative}.wb-legend{display:flex;flex-wrap:wrap;gap:4px;align-items:center;justify-content:flex-end;padding:5px 8px;background:var(--wb-bg);border-top:1px solid var(--wb-line);font:600 11px/1 system-ui,sans-serif}"
   + ".wb-legend>*{pointer-events:auto}.wb-pill{display:inline-flex;align-items:center;gap:5px;padding:4px 8px;border-radius:999px;border:1px solid var(--wb-line);background:var(--wb-panel);color:var(--wb-text);cursor:pointer;opacity:.94}"
   + ".wb-pill[aria-pressed=true],.wb-pill:hover{border-color:var(--wb-text);opacity:1}.wb-sw{width:18px;height:8px;border-radius:4px;display:inline-block}.wb-sym{color:var(--wb-muted);font-weight:500}"
   + ".wb-pal{padding:3px 6px;border-radius:999px;border:1px solid var(--wb-line);background:var(--wb-panel);color:var(--wb-text);font:600 11px system-ui,sans-serif}";
  (document.head || document.documentElement).appendChild(st);
}
function pillHtml(k){
  var m = D.meta[k], p = P(), sw = m.gradient ? "linear-gradient(90deg," + p.roles[k] + "," + p.roles[m.gradient] + ")" : m.dashed ? "repeating-linear-gradient(90deg," + p.roles[k] + " 0 5px,transparent 5px 8px)" : p.roles[k];
  return '<button type="button" class="wb-pill" data-wb-role="' + k + '" aria-pressed="' + (S.pin === k) + '" title="' + m.label + ' — hover to highlight, click to pin"><span class="wb-sw" style="background:' + sw + '"></span>' + m.label + (m.symbol ? ' <span class="wb-sym">' + m.symbol + "</span>" : "") + "</button>";
}
function renderLegends(){
  var roles = (used || []).filter(function(k){ return D.meta[k] && D.meta[k].legend; });
  for (var i = 0; i < legends.length; i++){
    var L = legends[i], sel = '<select class="wb-pal" aria-label="Colour palette">';
    for (var id in D.presets) sel += '<option value="' + id + '"' + (id === S.id ? " selected" : "") + ">" + D.presets[id].label + "</option>";
    L.innerHTML = roles.map(pillHtml).join("") + (L.getAttribute("data-wb-switch") === "0" ? "" : sel + "</select>");
  }
}
/* legend(el): wraps the canvas/svg in a box and adds a compact pill bar directly under it (never covers the drawing). */
function legend(el, opts){
  if (!el || el.__wbLegend) return el && el.__wbLegend;
  css();
  var wrap = document.createElement("div"); wrap.className = "wb-stage";
  el.parentNode.insertBefore(wrap, el); wrap.appendChild(el);
  var bar = document.createElement("div"); bar.className = "wb-legend"; bar.setAttribute("role", "group"); bar.setAttribute("aria-label", "Colour key");
  if (opts && opts.switcher === false) bar.setAttribute("data-wb-switch", "0");
  wrap.appendChild(bar); el.__wbLegend = bar; legends.push(bar);
  bar.addEventListener("mouseover", function(e){ var b = e.target.closest && e.target.closest("[data-wb-role]"); if (b) setHl(b.getAttribute("data-wb-role")); });
  bar.addEventListener("mouseout", function(e){ var b = e.target.closest && e.target.closest("[data-wb-role]"); if (b && !(e.relatedTarget && b.contains(e.relatedTarget))) setHl(null); });
  bar.addEventListener("click", function(e){ var b = e.target.closest && e.target.closest("[data-wb-role]"); if (!b) return; var k = b.getAttribute("data-wb-role"); S.pin = S.pin === k ? null : k; renderLegends(); notify(); });
  bar.addEventListener("change", function(e){ if (e.target && e.target.classList.contains("wb-pal")) setPreset(e.target.value); });
  renderLegends(); return bar;
}
function post(m){ try { if (parent !== window) { m.__wb = 1; parent.postMessage(m, "*"); } } catch (e) {} }
/* use([...roles]): declare which roles the current view draws; the legend shows only those. */
function use(roles){ var k = (roles || []).join(","); if (used && used.join(",") === k) return; used = (roles || []).slice(); renderLegends(); post({ type: "legend", roles: used }); }
function setHl(k){ if (S.hl === k) return; S.hl = k; notify(); }
function notify(){ for (var i = 0; i < listeners.length; i++) try { listeners[i](S.id); } catch (e) {} }
function setPreset(id, quiet){
  if (!D.presets[id] || id === S.id) return;
  S.id = id; try { localStorage.setItem(KEY, id); } catch (e) {}
  applyCss(); renderLegends(); notify(); if (!quiet) post({ type: "palette", id: id });
}
window.addEventListener("message", function(e){
  var d = e.data; if (e.source !== parent || !d || !d.__wbCtl) return;
  if (d.__wbCtl === "palette") setPreset(d.id, true);
  if (d.__wbCtl === "highlight") { S.pin = D.meta[d.role] ? d.role : null; renderLegends(); notify(); }
});
applyCss();
window.WB = { __v: 1, presets: D.presets, meta: D.meta, roles: Object.keys(D.meta),
  c: c, raw: raw, mix: mix, lerp: lerpColor, alpha: withAlpha, isHl: isHl, glow: glow, noGlow: noGlow, glowPx: glowPx, grad: grad,
  svgDefs: svgDefs, pulse: pulse, dash: dash, legend: legend, use: use, setPreset: setPreset,
  preset: function(){ return S.id; }, mode: function(){ return P().mode; }, onChange: function(fn){ listeners.push(fn); } };
post({ type: "palette", id: S.id, initial: true });
})();
`;
}
