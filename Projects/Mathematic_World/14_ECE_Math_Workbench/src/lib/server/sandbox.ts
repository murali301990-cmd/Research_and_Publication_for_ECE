// Serving helpers for the Live Sandbox Runner. HTML gets a one-line bridge (so error line numbers
// still match the source file) that reports errors and telemetry to the runner via postMessage and
// lets the runner pause the sandbox's animation clock. The postMessage contract is in docs/SANDBOX_API.md.
// The semantic colour runtime (window.WB, src/lib/animation-colors.ts) is injected on the same line.
import { buildSandboxRuntime } from "@/lib/animation-colors";

export const MIME: Record<string, string> = {
  ".html": "text/html; charset=utf-8",
  ".htm": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".gif": "image/gif",
  ".webp": "image/webp",
  ".woff": "font/woff",
  ".woff2": "font/woff2",
  ".ttf": "font/ttf",
  ".wasm": "application/wasm",
  ".mp3": "audio/mpeg",
  ".wav": "audio/wav",
  ".mp4": "video/mp4",
  ".txt": "text/plain; charset=utf-8",
  ".csv": "text/csv; charset=utf-8",
};

const OFFLINE = [
  "default-src 'self' 'unsafe-inline' 'unsafe-eval' data: blob:",
  "img-src 'self' data: blob:",
  "media-src 'self' data: blob:",
  "font-src 'self' data:",
  "connect-src 'self'",
];

/** Offline-only CSP. Off the sandbox origin (a pasted link) the page is also forced into an opaque origin. */
export function sandboxCsp(onSandboxHost: boolean): string {
  return onSandboxHost
    ? [...OFFLINE, "frame-ancestors http://127.0.0.1:* http://localhost:*"].join("; ")
    : ["sandbox allow-scripts allow-forms allow-modals allow-pointer-lock", ...OFFLINE, "frame-ancestors 'self'"].join("; ");
}

const BRIDGE = `(function(){
if (window.wb && window.wb.__bridge) return;
var post = function(m){ try { m.__wb = 1; parent.postMessage(m, "*"); } catch (e) {} };
window.addEventListener("error", function(e){
  var t = e.target;
  if (t && t !== window && (t.src || t.href)) { post({ type:"error", message:"Failed to load " + (t.src || t.href) }); return; }
  post({ type:"error", message:String(e.message || "Script error"), file:String(e.filename || "").split("/").pop(), line:e.lineno || 0, col:e.colno || 0 });
}, true);
window.addEventListener("unhandledrejection", function(e){ var r = e.reason; post({ type:"error", message:"Unhandled rejection: " + String(r && r.message || r) }); });
window.addEventListener("keydown", function(e){ if (e.key === "Escape") post({ type:"escape" });
  /* Ctrl+K and "/" open the runner's sandbox finder, unless the sandbox uses the key or a text field has it. */
  if (e.defaultPrevented || e.isComposing) return; var t = e.target, ctl = (e.ctrlKey || e.metaKey) && !e.altKey && !e.shiftKey && String(e.key).toLowerCase() === "k";
  var typing = t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName || "") && !/^(range|checkbox|radio|button)$/.test(t.type || ""));
  if (ctl || (e.key === "/" && !e.ctrlKey && !e.metaKey && !e.altKey && !typing)) { e.preventDefault(); post({ type:"find" }); } });
document.addEventListener("securitypolicyviolation", function(e){ post({ type:"error", message:"Blocked (offline mode): " + e.blockedURI }); });
/* Pause clock: requestAnimationFrame and performance.now run on a virtual time base the runner can stop. */
var realNow = performance.now.bind(performance), realRaf = window.requestAnimationFrame.bind(window);
var vt = realNow(), last = vt, paused = false, seq = 0, pend = [], scheduled = false;
function tick(){ var n = realNow(); if (!paused) vt += n - last; last = n; }
performance.now = function(){ tick(); return vt; };
function frame(){ scheduled = false; tick(); if (paused) return; var q = pend; pend = []; for (var i = 0; i < q.length; i++) { try { q[i].cb(vt); } catch (err) { setTimeout(function(){ throw err; }); } } if (pend.length) ensure(); }
function ensure(){ if (!scheduled && !paused) { scheduled = true; realRaf(frame); } }
window.requestAnimationFrame = function(cb){ var id = ++seq; pend.push({ id:id, cb:cb }); ensure(); return id; };
window.cancelAnimationFrame = function(id){ pend = pend.filter(function(p){ return p.id !== id; }); };
var realSetInterval = window.setInterval.bind(window);
window.setInterval = function(fn, ms){ var a = [].slice.call(arguments, 2); return realSetInterval(function(){ if (!paused && typeof fn === "function") fn.apply(window, a); }, ms); };
window.addEventListener("message", function(e){
  if (e.source !== parent || !e.data || !e.data.__wbCtl) return;
  var c = e.data.__wbCtl;
  if (c === "zoom") { var z = Math.min(3, Math.max(0.4, +e.data.z || 1)); document.documentElement.style.zoom = String(z); window.dispatchEvent(new Event("resize")); post({ type:"zoom", z:z }); return; }
  /* Leaving for about:blank from in here (not from the runner) keeps this origin's process alive for the next sandbox. */
  if (c === "unload") { paused = true; location.replace("about:blank"); return; }
  if (c !== "pause" && c !== "play") return;
  if (c === "pause") { tick(); paused = true; }
  if (c === "play") { paused = false; last = realNow(); ensure(); }
  post({ type:"clock", paused:paused });
});
/* Telemetry: wb.report({ title, params:{a:2}, equations:["a<r"], steps:["2 < 3"], derivation:["…"] }). Safe to call every frame: */
/* identical payloads are dropped and changes are sent at most ~15 times a second (the last one always arrives). */
var lastKey = "", lastSent = 0, pendMsg = null, pendTimer = 0, GAP = 66, docked = false;
/* Once telemetry flows, the runner's side panel shows the calculation, so panels marked data-wb-panel are hidden here. */
function dock(){ if (docked) return; docked = true; var st = document.createElement("style"); st.textContent = "html.wb-embedded [data-wb-panel]{display:none!important}"; document.head.appendChild(st); document.documentElement.classList.add("wb-embedded"); window.dispatchEvent(new Event("resize")); }
function flush(){ pendTimer = 0; if (!pendMsg) return; lastSent = realNow(); post(pendMsg); pendMsg = null; }
window.wb = { __bridge:true, report:function(t){ var o = t || {}, m = { type:"telemetry", title:o.title, params:o.params, equations:o.equations, steps:o.steps, derivation:o.derivation }, k; dock();
  try { k = JSON.stringify(m); } catch (e) { k = String(Math.random()); }
  if (k === lastKey) return; lastKey = k; pendMsg = m; var wait = GAP - (realNow() - lastSent);
  if (wait <= 0) { if (pendTimer) { clearTimeout(pendTimer); pendTimer = 0; } flush(); } else if (!pendTimer) pendTimer = setTimeout(flush, wait); } };
post({ type:"ready" });
})();`;

const BRIDGE_ONE_LINE = BRIDGE.replace(/\n/g, " ");
/* Same runtime as vendor/wb-colors.js; injected first so the runner's palette always matches the app. */
const COLORS_ONE_LINE = buildSandboxRuntime().replace(/\n/g, " ").replace(/<\/script/gi, "<\\/script");

export function injectBridge(html: string): string {
  const tag = `<script data-wb-bridge>${BRIDGE_ONE_LINE}</script><script data-wb-colors>${COLORS_ONE_LINE}</script>`;
  const head = /<head[^>]*>/i.exec(html);
  if (head) return html.slice(0, head.index + head[0].length) + tag + html.slice(head.index + head[0].length);
  const doctype = /<!doctype[^>]*>/i.exec(html);
  if (doctype) return html.slice(0, doctype.index + doctype[0].length) + tag + html.slice(doctype.index + doctype[0].length);
  return tag + html;
}

const esc = (s: string) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]!);

/** A page that runs a bare .js sandbox (with a full-size #stage canvas) or shows an .svg. */
export function wrapperPage(fileName: string, kind: "js" | "svg"): string {
  const src = encodeURIComponent(fileName);
  const body =
    kind === "js"
      ? `<canvas id="stage"></canvas><script src="${src}"></script>`
      : `<img src="${src}" alt="${esc(fileName)}" style="max-width:100%;max-height:100vh;display:block;margin:auto">`;
  return injectBridge(
    `<!DOCTYPE html><html><head><meta charset="utf-8"><title>${esc(fileName)}</title><style>html,body{margin:0;height:100%;background:#fff}#stage{display:block;width:100vw;height:100vh}</style></head><body>${body}</body></html>`,
  );
}
