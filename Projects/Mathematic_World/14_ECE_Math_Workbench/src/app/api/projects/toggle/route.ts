import { HttpError, toggleSub } from "@/lib/server/projects";
import { assertWrite, handle, jsonBody, str } from "@/lib/server/http";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export function POST(request: Request) {
  return handle(async () => {
    assertWrite(request);
    const b = await jsonBody(request);
    const chIdx = Number(b.chIdx);
    if (!Number.isInteger(chIdx) || chIdx < 0) throw new HttpError(400, "bad chapter index");
    return { project: await toggleSub(str(b.project, 80), chIdx, str(b.subId, 40)) };
  });
}
