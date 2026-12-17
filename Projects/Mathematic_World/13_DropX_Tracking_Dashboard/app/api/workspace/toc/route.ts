import { NextResponse } from "next/server";
import { buildToc } from "@/lib/server/views";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json(await buildToc());
}
