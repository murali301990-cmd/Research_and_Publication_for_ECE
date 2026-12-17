import { addProject, listProjects } from "@/lib/server/projects";
import { assertWrite, handle, jsonBody, str } from "@/lib/server/http";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/** The project registry (the entries of EE_Projects_TOC.json). */
export function GET() {
  return handle(async () => ({ projects: await listProjects() }));
}

/** + New: register in the TOC and create the project's folders. */
export function POST(request: Request) {
  return handle(async () => {
    assertWrite(request);
    const b = await jsonBody(request);
    return { project: await addProject(str(b.name, 80)) };
  });
}
