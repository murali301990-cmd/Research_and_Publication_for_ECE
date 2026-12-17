// Live Sandbox Runner, engine A: serve 08_/09_Interactive_Sandboxes files to an iframe.
// HTML gets a small bridge (error/console capture, play/pause/step/speed clock, telemetry helper)
// and an offline-only CSP. The runner loads sandboxes from their own origin (lib/sandbox-origin.ts).
import path from "node:path";
import type { SandboxInfo } from "@/types/sandbox";
import { lessonKey } from "./files";
import { getScan } from "./workspace";

export const SANDBOX_DIR_RE = /^\d{2}_Interactive_Sandboxes$/i;
const SKIP_SEG = new Set(["node_modules", "vendor", "build", "public", "dist"]);

export function isSandboxPath(rel: string): boolean {
  if (rel.includes("\\") || rel.includes("\0")) return false;
  const segs = rel.split("/");
  if (segs.some((s) => s === ".." || s === "." || s === "")) return false;
  return segs.slice(0, -1).some((s) => SANDBOX_DIR_RE.test(s));
}

export async function listSandboxes(): Promise<SandboxInfo[]> {
  const { files } = await getScan();
  return files
    .filter((f) => /\.html?$/i.test(f.path) && isSandboxPath(f.path) && !f.path.split("/").some((s) => SKIP_SEG.has(s)))
    .map((f) => {
      const name = path.posix.basename(f.path);
      const m = /^Projects\/([^/]+)\//.exec(f.path);
      return { path: f.path, name, project: m ? m[1] : "Shared", key: lessonKey(name), mtime: f.mtime, size: f.size };
    })
    .sort((a, b) => a.project.localeCompare(b.project) || a.name.localeCompare(b.name));
}

export const MIME: Record<string, string> = {
  ".html": "text/html; charset=utf-8",
  ".htm": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".map": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".gif": "image/gif",
  ".webp": "image/webp",
  ".ico": "image/x-icon",
  ".woff": "font/woff",
  ".woff2": "font/woff2",
  ".ttf": "font/ttf",
  ".otf": "font/otf",
  ".wasm": "application/wasm",
  ".mp4": "video/mp4",
  ".webm": "video/webm",
  ".mp3": "audio/mpeg",
  ".wav": "audio/wav",
  ".glb": "model/gltf-binary",
  ".gltf": "model/gltf+json",
  ".bin": "application/octet-stream",
  ".txt": "text/plain; charset=utf-8",
  ".csv": "text/csv; charset=utf-8",
  ".md": "text/markdown; charset=utf-8",
};

const OFFLINE = [
  "default-src 'self' 'unsafe-inline' 'unsafe-eval' data: blob:",
  "img-src 'self' data: blob:",
  "media-src 'self' data: blob:",
  "font-src 'self' data:",
  "connect-src 'self'",
];

/**
 * CSP for a sandbox page. On the sandbox origin it is offline-only and may be framed by the
 * dashboard. Requested on the dashboard's own origin (a pasted link), it is also forced into an
 * opaque origin so it can't act as the dashboard.
 */
export function sandboxCsp(onSandboxHost: boolean): string {
  return onSandboxHost
    ? [...OFFLINE, "frame-ancestors http://127.0.0.1:* http://localhost:* http://[::1]:*"].join("; ")
    : ["sandbox allow-scripts allow-forms allow-modals allow-popups allow-downloads allow-pointer-lock", ...OFFLINE, "frame-ancestors 'self'"].join("; ");
}

// Runs first inside every sandbox page. Talks to the runner only via postMessage.
const BRIDGE = `(function(){
if (window.__wbBridge) return; window.__wbBridge = 1;
var post = function(m){ try { m.__wbSandbox = 1; parent.postMessage(m, "*"); } catch (e) {} };
["localStorage","sessionStorage"].forEach(function(k){
  try { window[k].getItem("x"); } catch (e) {
    var d = {}; var s = { getItem:function(x){return Object.prototype.hasOwnProperty.call(d,x)?d[x]:null;}, setItem:function(x,v){d[x]=String(v);}, removeItem:function(x){delete d[x];}, clear:function(){d={};}, key:function(i){return Object.keys(d)[i]||null;} };
    Object.defineProperty(s, "length", { get:function(){return Object.keys(d).length;} });
    try { Object.defineProperty(window, k, { value:s, configurable:true }); } catch (_) {}
  }
});
window.addEventListener("error", function(e){
  if (e.target && e.target !== window && (e.target.src || e.target.href)) { post({ type:"error", message:"Failed to load " + (e.target.src || e.target.href) }); return; }
  post({ type:"error", message:String(e.message || (e.error && e.error.message) || "Script error"), source:e.filename || "", line:e.lineno || 0, col:e.colno || 0, stack:e.error && e.error.stack ? String(e.error.stack).slice(0,1500) : "" });
}, true);
window.addEventListener("unhandledrejection", function(e){ var r = e.reason; post({ type:"error", message:"Unhandled promise rejection: " + String(r && r.message || r) }); });
document.addEventListener("securitypolicyviolation", function(e){ post({ type:"blocked", message:"Blocked external resource (offline mode): " + e.blockedURI }); });
["log","info","warn","error"].forEach(function(l){
  var o = console[l];
  console[l] = function(){
    try { post({ type:"console", level:l, text:[].slice.call(arguments).map(function(a){ try { return typeof a === "string" ? a : JSON.stringify(a); } catch(_) { return String(a); } }).join(" ").slice(0,2000) }); } catch (_) {}
    return o.apply(console, arguments);
  };
});
/* Runner clock: requestAnimationFrame + performance.now run on a virtual time base. */
var realNow = performance.now.bind(performance), realRaf = window.requestAnimationFrame.bind(window);
var vt = realNow(), lastReal = vt, paused = false, speed = 1, seq = 0, pend = [], scheduled = false;
function tick(){ var n = realNow(); if (!paused) vt += (n - lastReal) * speed; lastReal = n; }
performance.now = function(){ tick(); return vt; };
function run(){ var q = pend; pend = []; for (var i = 0; i < q.length; i++) { try { q[i].cb(vt); } catch (err) { setTimeout(function(){ throw err; }); } } }
function frame(){ scheduled = false; tick(); if (paused) return; run(); if (pend.length) ensure(); }
function ensure(){ if (!scheduled && !paused) { scheduled = true; realRaf(frame); } }
window.requestAnimationFrame = function(cb){ var id = ++seq; pend.push({ id:id, cb:cb }); ensure(); return id; };
window.cancelAnimationFrame = function(id){ pend = pend.filter(function(p){ return p.id !== id; }); };
var realSetInterval = window.setInterval.bind(window);
window.setInterval = function(fn, ms){ var args = [].slice.call(arguments, 2); return realSetInterval(function(){ if (!paused) (typeof fn === "function" ? fn.apply(window, args) : null); }, ms); };
window.addEventListener("message", function(e){
  if (e.source !== parent) return;
  var c = e.data && e.data.__wbCtl; if (!c) return;
  if (c === "pause") { tick(); paused = true; }
  else if (c === "play") { paused = false; lastReal = realNow(); ensure(); }
  else if (c === "step") { paused = true; vt += 1000 / 60; run(); }
  else if (c === "speed") { tick(); speed = Math.max(0.1, Math.min(8, Number(e.data.value) || 1)); }
  post({ type:"clock", paused:paused, speed:speed });
});
/* Sandboxes can report live values: wbTelemetry({ vout: 12.1 }, { label:"a < r", ok:true }) */
window.wbTelemetry = function(values, truth){ post({ type:"telemetry", values:values || {}, truth:truth }); };
post({ type:"ready" });
})();`;

// One line, so error line numbers reported from the page match the sandbox's own source file.
const BRIDGE_ONE_LINE = BRIDGE.replace(/\n/g, " ");

export function injectBridge(html: string): string {
  const tag = `<script data-wb-bridge>${BRIDGE_ONE_LINE}</script>`;
  const head = /<head[^>]*>/i.exec(html);
  if (head) return html.slice(0, head.index + head[0].length) + tag + html.slice(head.index + head[0].length);
  const doctype = /<!doctype[^>]*>/i.exec(html);
  if (doctype) return html.slice(0, doctype.index + doctype[0].length) + tag + html.slice(doctype.index + doctype[0].length);
  return tag + html;
}
