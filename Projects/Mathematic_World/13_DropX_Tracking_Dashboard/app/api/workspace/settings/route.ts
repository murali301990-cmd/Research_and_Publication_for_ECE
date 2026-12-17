import { guard } from "@/lib/server/guard";
import { NextResponse } from "next/server";
import { getConfig, setIncludeArchive } from "@/lib/server/config";
import { resetHub } from "@/lib/server/watcher";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json({ includeArchive: getConfig().includeArchive });
}

// Toggle whether 99_Archive is watched/scanned. Only changes the in-memory dashboard setting.
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const body = (await request.json().catch(() => ({}))) as { includeArchive?: unknown };
  if (typeof body.includeArchive !== "boolean") {
    return NextResponse.json({ error: "includeArchive must be a boolean" }, { status: 400 });
  }
  setIncludeArchive(body.includeArchive);
  await resetHub();
  return NextResponse.json({ includeArchive: body.includeArchive });
}
