import { NextResponse } from "next/server";
import { guard } from "@/lib/server/guard";
import { getScan, invalidateScan } from "@/lib/server/workspace";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Sync Disk: drop the cached index and walk the workspace again.
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const t0 = Date.now();
  invalidateScan();
  const scan = await getScan();
  return NextResponse.json({ files: scan.files.length, truncated: scan.truncated, ms: Date.now() - t0 });
}
