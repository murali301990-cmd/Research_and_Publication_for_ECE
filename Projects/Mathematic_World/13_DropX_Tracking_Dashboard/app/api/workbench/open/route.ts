import { NextResponse } from "next/server";
import { body, guard, str } from "@/lib/server/guard";
import { launch } from "@/lib/server/launch";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Browser fallback for "Open in Desktop App" / "Folder" (Electron uses its native shell bridge).
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const b = await body(request);
  const r = await launch(str(b.path, 1000), b.mode === "reveal" ? "reveal" : "open");
  return NextResponse.json({ ok: r.ok, error: r.error }, { status: r.status });
}
