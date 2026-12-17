import type { NextRequest } from "next/server";
import { requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { viewGroups } from "@/lib/server/view-data";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/** GET /api/sandboxes?project= — .html/.js/.svg in Projects/<project>/09_Interactive_Sandboxes only. */
export function GET(request: NextRequest) {
  return handle(async () => {
    const project = await requireProject(request.nextUrl.searchParams.get("project"));
    const [group] = await viewGroups(project.name, "sandbox");
    const sandboxes = group.files.map((f) => ({ path: f.path, name: f.name, sub: f.sub, ext: f.ext, mtime: f.mtime })).sort((a, b) => a.path.localeCompare(b.path));
    return { project: project.name, exists: group.exists, sandboxes };
  });
}
