import { NextResponse } from "next/server";
import { body, guard, str } from "@/lib/server/guard";
import { toggleSubchapter } from "@/lib/server/workbench";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const b = await body(request);
  const chIdx = Number(b.chIdx);
  if (!Number.isInteger(chIdx) || chIdx < 0) return NextResponse.json({ error: "bad chapter index" }, { status: 400 });
  try {
    const project = await toggleSubchapter(str(b.projectId, 120), chIdx, str(b.subId, 40));
    if (!project) return NextResponse.json({ error: "sub-chapter not found" }, { status: 404 });
    return NextResponse.json({ project });
  } catch (err) {
    return NextResponse.json({ error: err instanceof Error ? err.message : "Could not update the TOC" }, { status: 500 });
  }
}
