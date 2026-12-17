// node scripts/package-sums.mjs <folder>
// Writes <folder>/SHA256SUMS.txt ("<HASH>  <relative\path>", CRLF) for every file and prints "<files> files, <MB> MB".
// Node handles paths past Windows' 260-character limit, which Windows PowerShell 5.1 cmdlets do not.
import { createHash } from "node:crypto";
import { readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import path from "node:path";

const root = path.resolve(process.argv[2] || ".");
const files = [];
const walk = (dir) => {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p);
    else if (e.isFile() && !(dir === root && e.name === "SHA256SUMS.txt")) files.push(p);
  }
};
walk(root);
files.sort((a, b) => a.localeCompare(b, "en"));

let bytes = 0;
const lines = files.map((f) => {
  bytes += statSync(f).size;
  const hash = createHash("sha256").update(readFileSync(f)).digest("hex").toUpperCase();
  return `${hash}  ${path.relative(root, f).split(path.sep).join("\\")}`;
});
writeFileSync(path.join(root, "SHA256SUMS.txt"), lines.join("\r\n") + "\r\n");
bytes += statSync(path.join(root, "SHA256SUMS.txt")).size;
console.log(`${files.length + 1} files, ${(bytes / 1048576).toFixed(1)} MB`);
