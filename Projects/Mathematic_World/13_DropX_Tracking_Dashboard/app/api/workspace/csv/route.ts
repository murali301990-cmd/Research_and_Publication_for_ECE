import path from "node:path";
import { NextResponse, type NextRequest } from "next/server";
import { resolveSafe } from "@/lib/server/files";
import { readCsv } from "@/lib/server/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Read-only waveform preview of a raw CSV (never writes to 06_* / 04_*).
export async function GET(request: NextRequest) {
  const rel = request.nextUrl.searchParams.get("path") ?? "";
  if (path.extname(rel).toLowerCase() !== ".csv") return NextResponse.json({ error: "not a CSV" }, { status: 415 });
  const abs = await resolveSafe(rel);
  if (!abs) return NextResponse.json({ error: "not found" }, { status: 404 });
  try {
    return NextResponse.json(await readCsv(abs, rel));
  } catch {
    return NextResponse.json({ error: "could not read CSV" }, { status: 500 });
  }
}
