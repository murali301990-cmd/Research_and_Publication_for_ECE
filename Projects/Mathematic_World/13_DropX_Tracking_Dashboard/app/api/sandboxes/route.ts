import { NextResponse } from "next/server";
import { listSandboxes } from "@/lib/server/sandbox";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json({ sandboxes: await listSandboxes() });
}
