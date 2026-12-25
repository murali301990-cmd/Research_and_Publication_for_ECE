// npm run build:exe -> Next standalone build (+ static copy), package with electron-builder.
import { spawnSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const run = (cmd, args) => {
  const r = spawnSync(cmd, args, { cwd: root, stdio: "inherit", shell: process.platform === "win32" });
  if (r.status !== 0) process.exit(r.status ?? 1);
};

run("npm", ["run", "build"]);
if (!existsSync(path.join(root, ".next", "standalone", "server.js"))) {
  console.error("Standalone server missing: is output: 'standalone' set in next.config.ts?");
  process.exit(1);
}

// Next writes this computer's folder path into its config files. The app never needs it, and the installer may be shared.
const standalone = path.join(root, ".next", "standalone");
const home = path.resolve(root, "../../..");
const spellings = [JSON.stringify(home).slice(1, -1), home, home.replaceAll("\\", "/")];
for (const e of readdirSync(standalone, { recursive: true, withFileTypes: true })) {
  if (!e.isFile() || !/\.(js|json|cjs|mjs|html|rsc|meta|map)$/.test(e.name)) continue;
  const file = path.join(e.parentPath, e.name);
  const text = readFileSync(file, "utf8");
  const clean = spellings.reduce((t, p) => t.replaceAll(p, "."), text);
  if (clean !== text) {
    writeFileSync(file, clean);
    console.log("Removed the build folder path from", path.relative(standalone, file));
  }
}

// No workspace path is baked into the app: on first launch it uses its saved config.json,
// a bundled Workspace_Seed folder, or asks (see resolveWorkspace in src/electron/main.cjs).

run("npx", ["electron-builder", "--win", "--x64"]);
console.log("\nBuilt:", path.join(root, "release", "ECE-Math-Workbench-Setup.exe"));
