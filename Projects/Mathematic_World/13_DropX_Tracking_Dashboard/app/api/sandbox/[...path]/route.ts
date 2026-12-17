import { promises as fs } from "node:fs";
import path from "node:path";
import { NextResponse, type NextRequest } from "next/server";
import { resolveSafe } from "@/lib/server/files";
import { SANDBOX_HOST } from "@/lib/sandbox-origin";
import { MIME, injectBridge, isSandboxPath, sandboxCsp } from "@/lib/server/sandbox";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const MAX_BYTES = 50 * 1024 * 1024;

// GET /api/sandbox/<workspace-relative path> — only files inside a NN_Interactive_Sandboxes folder.
export async function GET(request: NextRequest, ctx: { params: Promise<{ path: string[] }> }) {
  const segs = (await ctx.params).path ?? [];
  const rel = segs.map((s) => decodeURIComponent(s)).join("/");
  if (!isSandboxPath(rel)) return new NextResponse("Not a sandbox file", { status: 404 });
  const ext = path.extname(rel).toLowerCase();
  const type = MIME[ext];
  if (!type) return new NextResponse("Unsupported file type", { status: 415 });
  const abs = await resolveSafe(rel);
  if (!abs) return new NextResponse("Not found", { status: 404 });
  const st = await fs.stat(abs).catch(() => null);
  if (!st?.isFile()) return new NextResponse("Not found", { status: 404 });
  if (st.size > MAX_BYTES) return new NextResponse("Too large", { status: 413 });

  const headers: Record<string, string> = {
    "Content-Type": type,
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
  };
  const onSandboxHost = (request.headers.get("host") ?? "").replace(/:\d+$/, "").toLowerCase() === SANDBOX_HOST;
  if (ext === ".html" || ext === ".htm") {
    const html = injectBridge(await fs.readFile(abs, "utf8"));
    return new NextResponse(html, { headers: { ...headers, "Content-Security-Policy": sandboxCsp(onSandboxHost) } });
  }
  // The opaque-origin fallback sends Origin: null for fetch()/module loads of its own assets.
  if (!onSandboxHost) headers["Access-Control-Allow-Origin"] = "null";
  return new NextResponse(new Uint8Array(await fs.readFile(abs)), { headers });
}
