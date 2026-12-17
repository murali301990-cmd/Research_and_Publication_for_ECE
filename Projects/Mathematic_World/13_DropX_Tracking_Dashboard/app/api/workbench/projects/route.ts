import { NextResponse } from "next/server";
import { body, guard, str } from "@/lib/server/guard";
import { addProject, listProjects } from "@/lib/server/workbench";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json(await listProjects());
}

// + New: scaffold Projects/<name>/01–99 and register it in EE_Projects_TOC.json
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const b = await body(request);
  try {
    const r = await addProject(str(b.name, 80));
    return NextResponse.json(r, { status: r.ok ? 200 : 400 });
  } catch (err) {
    return NextResponse.json({ ok: false, error: err instanceof Error ? err.message : "Could not add the project" }, { status: 500 });
  }
}
