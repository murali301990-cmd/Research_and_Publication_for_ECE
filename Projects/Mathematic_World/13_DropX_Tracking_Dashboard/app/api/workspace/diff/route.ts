import { NextResponse, type NextRequest } from "next/server";
import { resolveSafe } from "@/lib/server/files";
import { gitRoot, readDiff } from "@/lib/server/git";
import path from "node:path";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// `git diff HEAD` for one file; degrades to { available: false } when the workspace is not a repo.
export async function GET(request: NextRequest) {
  const rel = request.nextUrl.searchParams.get("path") ?? "";
  const root = gitRoot();
  if (!root) return NextResponse.json({ available: false, diff: "" });
  const abs = await resolveSafe(rel);
  if (!abs) return NextResponse.json({ error: "not found" }, { status: 404 });
  const diff = await readDiff(path.relative(root, abs).split(path.sep).join("/"));
  return NextResponse.json({ available: diff !== null, diff: diff ?? "" });
}
