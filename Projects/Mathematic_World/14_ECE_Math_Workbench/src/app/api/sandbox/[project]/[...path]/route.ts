import { promises as fs } from "node:fs";
import path from "node:path";
import { NextResponse, type NextRequest } from "next/server";
import { resolveInProject } from "@/lib/server/files";
import { HttpError, requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { injectBridge, MIME, sandboxCsp, wrapperPage } from "@/lib/server/sandbox";
import { hostOf, SANDBOX_HOST } from "@/lib/sandbox-origin";
import { SANDBOX_FOLDER } from "@/lib/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const MAX_BYTES = 50 * 1024 * 1024;

/**
 * GET /api/sandbox/<project>/<path inside 09_Interactive_Sandboxes>[?wrap=1]
 * Serves only that project's sandbox folder. ?wrap=1 runs a bare .js or shows an .svg in a page.
 */
export function GET(request: NextRequest, ctx: { params: Promise<{ project: string; path: string[] }> }) {
  return handle(async () => {
    const { project: name, path: segs } = await ctx.params;
    const project = await requireProject(decodeURIComponent(name));
    const rel = (segs ?? []).map((s) => decodeURIComponent(s)).join("/");
    const abs = await resolveInProject(project.name, `${SANDBOX_FOLDER}/${rel}`, [SANDBOX_FOLDER]);
    const st = await fs.stat(abs);
    if (!st.isFile()) throw new HttpError(404, "Not found");
    if (st.size > MAX_BYTES) throw new HttpError(413, "Too large");

    const ext = path.extname(abs).toLowerCase();
    const onSandboxHost = hostOf(request.headers.get("host")) === SANDBOX_HOST;
    const base = { "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" };
    const page = (html: string) =>
      new NextResponse(html, { headers: { ...base, "Content-Type": MIME[".html"], "Content-Security-Policy": sandboxCsp(onSandboxHost) } });

    const wrap = request.nextUrl.searchParams.get("wrap") === "1";
    if (wrap && (ext === ".js" || ext === ".svg")) return page(wrapperPage(path.basename(abs), ext === ".js" ? "js" : "svg"));
    if (ext === ".html" || ext === ".htm") return page(injectBridge(await fs.readFile(abs, "utf8")));

    const type = MIME[ext];
    if (!type) throw new HttpError(415, "Unsupported file type");
    const headers: Record<string, string> = { ...base, "Content-Type": type };
    if (!onSandboxHost) headers["Access-Control-Allow-Origin"] = "null"; // opaque-origin fallback
    return new NextResponse(new Uint8Array(await fs.readFile(abs)), { headers });
  });
}
