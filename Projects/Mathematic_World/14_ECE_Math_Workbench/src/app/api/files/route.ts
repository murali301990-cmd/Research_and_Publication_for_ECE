import type { NextRequest } from "next/server";
import { HttpError, requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { isViewId, viewGroups } from "@/lib/server/view-data";
import type { FilesResponse } from "@/lib/types";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/** GET /api/files?project=&view=[&archive=1] — the folder groups one view shows for one project. */
export function GET(request: NextRequest) {
  return handle(async (): Promise<FilesResponse> => {
    const sp = request.nextUrl.searchParams;
    const project = await requireProject(sp.get("project"));
    const view = sp.get("view");
    if (!isViewId(view)) throw new HttpError(400, "unknown view");
    return { project: project.name, view, groups: await viewGroups(project.name, view, { archive: sp.get("archive") === "1" }) };
  });
}
