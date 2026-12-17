import { NextResponse } from "next/server";
import { buildEngineering } from "@/lib/server/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json(await buildEngineering());
}
