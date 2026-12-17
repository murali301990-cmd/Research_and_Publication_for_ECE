import { NextResponse, type NextRequest } from "next/server";
import { listFolders } from "@/lib/server/workbench";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  return NextResponse.json(await listFolders(request.nextUrl.searchParams.get("project") ?? ""));
}
