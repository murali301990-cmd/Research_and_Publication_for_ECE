import { NextResponse, type NextRequest } from "next/server";
import { listFolderFiles } from "@/lib/server/workbench";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  const q = request.nextUrl.searchParams;
  const r = await listFolderFiles(q.get("project") ?? "", q.get("folder") ?? "");
  if (!r) return NextResponse.json({ error: "unknown folder" }, { status: 400 });
  return NextResponse.json(r);
}
