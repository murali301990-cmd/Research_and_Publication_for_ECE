import { NextResponse } from "next/server";
import { buildAgents } from "@/lib/server/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json(await buildAgents());
}
