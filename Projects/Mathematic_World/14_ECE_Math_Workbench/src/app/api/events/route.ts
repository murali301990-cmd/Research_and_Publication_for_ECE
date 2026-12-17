import type { NextRequest } from "next/server";
import { requireProject } from "@/lib/server/projects";
import { handle } from "@/lib/server/http";
import { invalidateCounts } from "@/lib/server/view-data";
import { subscribe } from "@/lib/server/watcher";
import type { WatchEvent } from "@/lib/types";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

/** GET /api/events?project= — Server-Sent Events for that project's view folders only. */
export function GET(request: NextRequest) {
  return handle(async () => {
    const project = await requireProject(request.nextUrl.searchParams.get("project"));
    const enc = new TextEncoder();
    let cleanup = () => {};
    const stream = new ReadableStream({
      start(controller) {
        const send = (e: WatchEvent) => {
          try {
            controller.enqueue(enc.encode(`data: ${JSON.stringify(e)}\n\n`));
          } catch {}
        };
        const unsubscribe = subscribe(project.name, (e) => {
          invalidateCounts(project.name);
          send(e);
        });
        const ping = setInterval(() => {
          try {
            controller.enqueue(enc.encode(`: ping\n\n`));
          } catch {}
        }, 20_000);
        let done = false;
        cleanup = () => {
          if (done) return;
          done = true;
          clearInterval(ping);
          unsubscribe();
          try {
            controller.close();
          } catch {}
        };
        request.signal.addEventListener("abort", cleanup);
        send({ kind: "ready", ts: Date.now() });
      },
      cancel() {
        cleanup();
      },
    });
    return new Response(stream, {
      headers: { "Content-Type": "text/event-stream", "Cache-Control": "no-cache, no-transform", Connection: "keep-alive" },
    });
  });
}
