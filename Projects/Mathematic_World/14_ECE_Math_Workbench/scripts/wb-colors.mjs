// npm run colors:sync  → write vendor/wb-colors.js (generated from src/lib/animation-colors.ts) into the
//                         09_Interactive_Sandboxes folder of every TOC project that has HTML sandboxes.
// npm run check:colors → fail on: WCAG AA contrast misses, colour-blind confusable role pairs, stale vendor
//                         copies, or colour literals (#hex / rgb() / hsl()) inside any sandbox <script>.
// Node runs the .ts module directly (type stripping, Node ≥ 22.18).
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { PRESETS, ROLE_META, buildSandboxRuntime, contrastRatio } from "../src/lib/animation-colors.ts";

const APP = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const WS = process.env.WORKBENCH_WORKSPACE ? path.resolve(process.env.WORKBENCH_WORKSPACE) : path.resolve(APP, "../../..");
const mode = process.argv[2];
const runtime = buildSandboxRuntime();

/** TOC projects with HTML sandboxes in 09_Interactive_Sandboxes (same rule as the app: TOC only). */
function sandboxDirs() {
  const toc = fs.readFileSync(path.join(WS, "00_Project_Management", "EE_Projects_TOC.json"), "utf8");
  const projects = path.join(WS, "Projects");
  return fs
    .readdirSync(projects, { withFileTypes: true })
    .filter((d) => d.isDirectory() && toc.includes(`"${d.name}`))
    .map((d) => path.join(projects, d.name, "09_Interactive_Sandboxes"))
    .filter((d) => fs.existsSync(d) && fs.readdirSync(d).some((f) => /\.html?$/i.test(f)));
}

if (mode === "sync") {
  for (const d of sandboxDirs()) {
    fs.mkdirSync(path.join(d, "vendor"), { recursive: true });
    fs.writeFileSync(path.join(d, "vendor", "wb-colors.js"), runtime);
    console.log("wrote", path.relative(WS, path.join(d, "vendor", "wb-colors.js")));
  }
  process.exit(0);
}

if (mode !== "check") {
  console.error("usage: node scripts/wb-colors.mjs sync|check");
  process.exit(2);
}

const fails = [];
const rows = [];
// 1) WCAG: every role is used for labels → text AA (4.5) on bg and panel; surfaces: text/muted AA, accent button AA.
for (const p of Object.values(PRESETS)) {
  const s = p.surface;
  const need = (fg, bg, min, what) => {
    const r = contrastRatio(fg, bg);
    rows.push(`${p.id.padEnd(9)} ${what.padEnd(26)} ${r.toFixed(2).padStart(5)}  ${r >= min ? "ok" : "FAIL"} (≥${min})`);
    if (r < min) fails.push(`${p.id}: ${what} contrast ${r.toFixed(2)} < ${min}`);
  };
  need(s.text, s.bg, 4.5, "text on bg");
  need(s.text, s.panel, 4.5, "text on panel");
  need(s.muted, s.bg, 4.5, "muted on bg");
  need(s.muted, s.panel, 4.5, "muted on panel");
  need(s.onAccent, s.accent, 4.5, "button text on accent");
  for (const [k, v] of Object.entries(p.roles)) {
    need(v, s.bg, 4.5, `${k} label on bg`);
    need(v, s.panel, 4.5, `${k} label on panel`);
  }
}
// 2) Colour-blind separation of the pairs that carry meaning (Machado 2009 simulation, severity 1.0).
const CVD = {
  protan: [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
  deutan: [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.01182, 0.04294, 0.968881]],
  tritan: [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.3039]],
};
const lin = (h) => [0, 2, 4].map((i) => { const v = parseInt(h.slice(1 + i, 3 + i), 16) / 255; return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; });
const lab = (rgb) => { // linear sRGB → OKLab
  const [r, g, b] = rgb.map((x) => Math.min(1, Math.max(0, x)));
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b), m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b), s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s, 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s, 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s];
};
const dE = (a, b, M) => { const t = (h) => { const v = lin(h); return M ? M.map((row) => row[0] * v[0] + row[1] * v[1] + row[2] * v[2]) : v; }; const A = lab(t(a)), B = lab(t(b)); return Math.hypot(A[0] - B[0], A[1] - B[1], A[2] - B[2]); };
const PAIRS = [["positive", "negative"], ["equality", "negative"], ["magnitude", "negative"], ["opAdd", "opScale"], ["opScale", "opFlip"], ["signalIn", "threshold"], ["signalRect", "threshold"]];
for (const p of Object.values(PRESETS))
  for (const [a, b] of PAIRS)
    for (const [kind, M] of Object.entries(CVD)) {
      const d = dE(p.roles[a], p.roles[b], M);
      // negative is also dashed (ROLE_META.dashed), so its pairs only need a smaller colour difference
      const min = ROLE_META[a].dashed || ROLE_META[b].dashed || a === "negative" || b === "negative" ? 0.06 : 0.08;
      if (d < min) fails.push(`${p.id}: ${a} vs ${b} hard to tell apart for ${kind} (ΔE_ok ${d.toFixed(3)} < ${min})`);
    }
// 3) vendor copies in sync, 4) no colour literals inside sandbox scripts.
const LIT = /#[0-9a-fA-F]{3,8}\b|\b(?:rgba?|hsla?)\(/g;
for (const d of sandboxDirs()) {
  const v = path.join(d, "vendor", "wb-colors.js");
  if (!fs.existsSync(v) || fs.readFileSync(v, "utf8") !== runtime) fails.push(`${path.relative(WS, v)} missing or stale — run npm run colors:sync`);
  for (const f of fs.readdirSync(d).filter((x) => /\.html?$/i.test(x))) {
    const html = fs.readFileSync(path.join(d, f), "utf8");
    const scripts = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]).join("\n");
    const hits = scripts.match(LIT) || [];
    if (!html.includes("vendor/wb-colors.js")) fails.push(`${f}: does not load vendor/wb-colors.js`);
    if (hits.length) fails.push(`${f}: ${hits.length} hard-coded colour(s) in script (${[...new Set(hits)].slice(0, 5).join(" ")})`);
  }
}
if (process.argv.includes("--table")) console.log(rows.join("\n"));
if (fails.length) {
  console.error(`check:colors — ${fails.length} problem(s):\n  ` + fails.join("\n  "));
  process.exit(1);
}
console.log(`check:colors — ok: ${rows.length} contrast pairs ≥ AA, ${PAIRS.length * 3 * 3} colour-blind pairs separated, sandboxes token-only`);
