import type { NextRequest } from "next/server";
import { requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { viewCounts } from "@/lib/server/view-data";
import type { SummaryResponse } from "@/lib/types";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export function GET(request: NextRequest) {
  return handle(async (): Promise<SummaryResponse> => {
    const project = await requireProject(request.nextUrl.searchParams.get("project"));
    return { project: project.name, counts: await viewCounts(project.name) };
  });
}
