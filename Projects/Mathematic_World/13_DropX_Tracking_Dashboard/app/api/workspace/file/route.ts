import { promises as fs } from "node:fs";
import path from "node:path";
import { NextResponse, type NextRequest } from "next/server";
import { resolveSafe, TEXT_EXT } from "@/lib/server/files";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const MAX_BYTES = 120_000;

// Text preview for the Live Changes drawer (text-like files in watched folders only).
export async function GET(request: NextRequest) {
  const rel = request.nextUrl.searchParams.get("path") ?? "";
  if (!TEXT_EXT.has(path.extname(rel).toLowerCase())) {
    return NextResponse.json({ error: "no preview for this file type" }, { status: 415 });
  }
  const abs = await resolveSafe(rel);
  if (!abs) return NextResponse.json({ error: "not found" }, { status: 404 });
  try {
    const st = await fs.stat(abs);
    const fh = await fs.open(abs, "r");
    try {
      const buf = Buffer.alloc(Math.min(st.size, MAX_BYTES));
      await fh.read(buf, 0, buf.length, 0);
      return NextResponse.json({
        path: rel,
        size: st.size,
        mtime: st.mtimeMs,
        truncated: st.size > MAX_BYTES,
        text: buf.toString("utf8"),
      });
    } finally {
      await fh.close();
    }
  } catch {
    return NextResponse.json({ error: "not found" }, { status: 404 });
  }
}
