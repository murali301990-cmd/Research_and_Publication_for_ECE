import { NextResponse, type NextRequest } from "next/server";
import { readSecurity } from "@/lib/server/telemetry";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  return NextResponse.json(await readSecurity(request.nextUrl.searchParams.get("project") ?? ""));
}
