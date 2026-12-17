// npm run check:telemetry → every HTML sandbox of every TOC project must stream live values to the Live Sandbox
// Runner: a guarded wb.report({ params, equations, steps }) call (see docs/SANDBOX_API.md).
// Scans <project>/*_Interactive_Sandboxes/*.html (vendor/ is skipped). TOC projects only, like the app.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const APP = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const WS = process.env.WORKBENCH_WORKSPACE ? path.resolve(process.env.WORKBENCH_WORKSPACE) : path.resolve(APP, "../../..");
const toc = fs.readFileSync(path.join(WS, "00_Project_Management", "EE_Projects_TOC.json"), "utf8");
const projects = path.join(WS, "Projects");

const files = [];
for (const p of fs.readdirSync(projects, { withFileTypes: true })) {
  if (!p.isDirectory() || !toc.includes(`"${p.name}`)) continue;
  for (const d of fs.readdirSync(path.join(projects, p.name), { withFileTypes: true })) {
    if (!d.isDirectory() || !/_Interactive_Sandboxes$/.test(d.name)) continue;
    const dir = path.join(projects, p.name, d.name);
    for (const f of fs.readdirSync(dir)) if (/\.html?$/i.test(f)) files.push(path.join(dir, f));
  }
}

const fails = [];
for (const file of files) {
  const html = fs.readFileSync(file, "utf8");
  const js = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]).join("\n");
  const rel = path.relative(WS, file);
  const call = js.search(/\bwb\??\.report\??\.?\(\s*\{/);
  if (call < 0) {
    fails.push(`${rel}: no wb.report({ … }) call`);
    continue;
  }
  const body = js.slice(call, call + 6000); // the object literal passed to wb.report
  for (const k of ["params", "equations", "steps"]) if (!new RegExp(`\\b${k}\\s*[:,}]`).test(body)) fails.push(`${rel}: wb.report is missing "${k}"`);
  // calc/derivation panels move into the runner's telemetry panel: they must be sent and marked data-wb-panel
  if (/id=["']der["']/.test(html) && !/\bderivation\s*:/.test(body)) fails.push(`${rel}: has a derivation panel (#der) but wb.report sends no "derivation"`);
  if (/id=["'](?:calc|der)["']/.test(html) && !/data-wb-panel/.test(html)) fails.push(`${rel}: mark the calc/derivation panel with data-wb-panel (hidden inside the runner)`);
  if (!/window\.wb\?\.report|window\.wb\s*&&|typeof\s+wb\s*!==?\s*["']undefined/.test(js)) fails.push(`${rel}: wb.report is not guarded (use if (!window.wb?.report) return;)`);
}
if (!files.length) fails.push("no HTML sandboxes found — wrong workspace?");
if (fails.length) {
  console.error(`check:telemetry — ${fails.length} problem(s):\n  ` + fails.join("\n  "));
  process.exit(1);
}
console.log(`check:telemetry — ok: ${files.length} sandbox(es) report params, equations and steps`);
