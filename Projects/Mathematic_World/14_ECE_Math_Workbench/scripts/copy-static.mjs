// After `next build`: standalone output needs .next/static (and public/, if any) next to server.js.
import { cpSync, existsSync } from "node:fs";

const out = ".next/standalone";
if (existsSync(out)) {
  cpSync(".next/static", `${out}/.next/static`, { recursive: true });
  if (existsSync("public")) cpSync("public", `${out}/public`, { recursive: true });
}
