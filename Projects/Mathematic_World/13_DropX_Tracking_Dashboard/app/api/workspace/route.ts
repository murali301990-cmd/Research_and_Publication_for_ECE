import { NextResponse } from "next/server";
import { getHub } from "@/lib/server/watcher";
import { buildIndex } from "@/lib/server/workspace";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Topic folders, prompts, ideas, activity and git status/log in one payload.
export async function GET() {
  getHub(); // make sure the watcher is running
  return NextResponse.json(await buildIndex(), { headers: { "Cache-Control": "no-store" } });
}
