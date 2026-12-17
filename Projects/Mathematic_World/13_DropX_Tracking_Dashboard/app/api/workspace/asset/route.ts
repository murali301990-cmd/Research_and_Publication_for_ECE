import { promises as fs } from "node:fs";
import path from "node:path";
import { NextResponse, type NextRequest } from "next/server";
import { IMAGE_MIME, resolveSafe } from "@/lib/server/files";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Serves .jpg/.png (and other raster) thumbnails from the watched folders only.
export async function GET(request: NextRequest) {
  const rel = request.nextUrl.searchParams.get("path") ?? "";
  const mime = IMAGE_MIME[path.extname(rel).toLowerCase()];
  const abs = mime ? await resolveSafe(rel) : null;
  if (!mime || !abs) return NextResponse.json({ error: "not found" }, { status: 404 });
  try {
    const buf = await fs.readFile(abs);
    return new Response(new Uint8Array(buf), {
      headers: { "Content-Type": mime, "Cache-Control": "no-cache", "X-Content-Type-Options": "nosniff" },
    });
  } catch {
    return NextResponse.json({ error: "not found" }, { status: 404 });
  }
}
