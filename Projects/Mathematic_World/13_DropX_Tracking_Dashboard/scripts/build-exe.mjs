// npm run build:exe -> Next standalone build, copy static assets next to server.js, package with electron-builder.
import { spawnSync } from "node:child_process";
import { cpSync, existsSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const shell = process.platform === "win32";

function run(cmd, args) {
  const r = spawnSync(cmd, args, { cwd: root, stdio: "inherit", shell });
  if (r.status !== 0) {
    console.error(`\n${cmd} ${args.join(" ")} failed (exit ${r.status})`);
    process.exit(r.status ?? 1);
  }
}

run("npm", ["run", "build"]);

const standalone = path.join(root, ".next", "standalone");
if (!existsSync(path.join(standalone, "server.js"))) {
  console.error("Standalone server missing: is output: 'standalone' set in next.config.ts?");
  process.exit(1);
}
// standalone output intentionally omits static assets and public/
cpSync(path.join(root, ".next", "static"), path.join(standalone, ".next", "static"), { recursive: true });
if (existsSync(path.join(root, "public"))) {
  cpSync(path.join(root, "public"), path.join(standalone, "public"), { recursive: true });
}

run("npx", ["electron-builder", "--win", "--x64"]);
console.log("\nBuilt:", path.join(root, "release", "Dashboard-Setup.exe"), "and", path.join(root, "release", "Dashboard-Portable.exe"));
