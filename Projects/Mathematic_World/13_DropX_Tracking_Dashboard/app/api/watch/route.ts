import type { FeedEvent } from "@/types/workspace";
import { getHub } from "@/lib/server/watcher";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

// Server-Sent Events: file_added | file_modified | file_removed | git_update
export async function GET(request: Request) {
  const hub = getHub();
  const encoder = new TextEncoder();
  let cleanup = () => {};

  const stream = new ReadableStream<Uint8Array>({
    start(controller) {
      const send = (event: string, data: unknown, id?: string) => {
        try {
          controller.enqueue(
            encoder.encode(`${id ? `id: ${id}\n` : ""}event: ${event}\ndata: ${JSON.stringify(data)}\n\n`),
          );
        } catch {
          cleanup();
        }
      };
      const onEvent = (e: FeedEvent) => send(e.type, e, e.id);
      hub.emitter.on("event", onEvent);
      hub.clients++;
      let closed = false;
      const heartbeat = setInterval(() => {
        try {
          controller.enqueue(encoder.encode(": ping\n\n"));
        } catch {
          cleanup();
        }
      }, 20_000);
      cleanup = () => {
        if (!closed) {
          closed = true;
          hub.clients = Math.max(0, hub.clients - 1);
        }
        clearInterval(heartbeat);
        hub.emitter.off("event", onEvent);
        try {
          controller.close();
        } catch {
          /* already closed */
        }
      };
      request.signal.addEventListener("abort", () => cleanup());
      controller.enqueue(encoder.encode("retry: 2000\n\n"));
      send("hello", { ...hub.status, recent: hub.buffer.slice(-100) });
    },
    cancel() {
      cleanup();
    },
  });

  return new Response(stream, {
    headers: {
      "Content-Type": "text/event-stream; charset=utf-8",
      "Cache-Control": "no-cache, no-transform",
      Connection: "keep-alive",
      "X-Accel-Buffering": "no",
    },
  });
}
