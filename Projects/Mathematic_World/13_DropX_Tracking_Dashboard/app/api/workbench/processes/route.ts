import { NextResponse } from "next/server";
import { readProcesses } from "@/lib/server/telemetry";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json(await readProcesses());
}
