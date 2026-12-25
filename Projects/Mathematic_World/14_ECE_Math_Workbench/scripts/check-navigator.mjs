// npm run check:navigator → the sandbox finder must keep finding the right labs (src/lib/sandbox-search.ts).
// Runs against the real 180-lab index, so renamed labs that a person could no longer find fail here.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { searchSandboxes, TOPICS } from "../src/lib/sandbox-search.ts";

const APP = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const WS = process.env.WORKBENCH_WORKSPACE ? path.resolve(process.env.WORKBENCH_WORKSPACE) : path.resolve(APP, "../../..");
const INDEX = path.join(WS, "Projects/Power_Supply_Supporting_Auxiliary_and_Sub_Circuits/00_Project_Management/sandboxes_index.json");
if (!fs.existsSync(INDEX)) {
  console.log("check:navigator — skipped, no sandboxes_index.json in this workspace");
  process.exit(0);
}
const list = JSON.parse(fs.readFileSync(INDEX, "utf8")).sandboxes.map((s) => ({
  path: s.rel_path, name: s.filename, title: s.display_title, serial: s.serial, origCh: s.orig_ch, category: s.category, sub: "", ext: ".html", mtime: 0,
}));

// [query, serial that must come first (or null), serials that must be among the results, most results allowed]
const CASES = [
  ["077", "077", [], 5],
  ["77", "077", [], 5],
  ["#79", "077", [], 1], // source chapter number
  ["snubber", null, ["001", "002", "013"], 30],
  ["snuber", null, ["001", "002"], 30], // typo
  ["clamp", null, ["005", "008", "009"], 40],
  ["compensator", null, ["075", "076", "077"], 15], // titles say "Compensation Network"
  ["type 3 comp", "077", [], 3],
  ["TYPE III", "077", [], 3],
  ["emi filter", null, ["044", "048"], 10],
  ["rogowsky", "151", [], 1],
  ["xyzzy", null, [], 0],
];
const problems = [];
for (const [q, first, among, max] of CASES) {
  const got = searchSandboxes(list, q).map((s) => s.serial);
  if (first && got[0] !== first) problems.push(`"${q}": expected ${first} first, got ${got[0] ?? "nothing"}`);
  for (const s of among) if (!got.includes(s)) problems.push(`"${q}": ${s} is missing`);
  if (got.length > max) problems.push(`"${q}": ${got.length} results, expected at most ${max}`);
}
for (const s of list) if (searchSandboxes(list, s.serial)[0] !== s) problems.push(`"${s.serial}" does not open lab ${s.serial}`);
for (const t of TOPICS) if (!list.some(t.test)) problems.push(`filter "${t.label}" is empty`);

if (problems.length) {
  console.error(`check:navigator — ${problems.length} problem(s):\n  ${problems.join("\n  ")}`);
  process.exit(1);
}
console.log(`check:navigator — OK (${list.length} labs, ${CASES.length} searches, ${TOPICS.length} filters)`);
