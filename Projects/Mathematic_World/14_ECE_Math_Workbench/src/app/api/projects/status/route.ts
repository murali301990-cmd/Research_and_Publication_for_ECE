import { HttpError, setStatus } from "@/lib/server/projects";
import { assertWrite, handle, jsonBody, str } from "@/lib/server/http";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export function POST(request: Request) {
  return handle(async () => {
    assertWrite(request);
    const b = await jsonBody(request);
    const status = str(b.status, 20);
    if (status !== "active" && status !== "completed") throw new HttpError(400, "status must be active or completed");
    return { project: await setStatus(str(b.project, 80), status) };
  });
}
