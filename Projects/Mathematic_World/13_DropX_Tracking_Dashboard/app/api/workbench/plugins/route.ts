import { NextResponse, type NextRequest } from "next/server";
import { readPlugins } from "@/lib/server/telemetry";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  return NextResponse.json(await readPlugins(request.nextUrl.searchParams.get("project") ?? ""));
}
