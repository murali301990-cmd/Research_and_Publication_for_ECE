import { NextResponse } from "next/server";
import { HttpError } from "./projects";

/** Run a route body; HttpError becomes its status, anything else a 500 with the message. */
export async function handle(fn: () => Promise<unknown>): Promise<Response> {
  try {
    const out = await fn();
    return out instanceof Response ? out : NextResponse.json(out);
  } catch (e) {
    if (e instanceof HttpError) return NextResponse.json({ error: e.message }, { status: e.status });
    return NextResponse.json({ error: e instanceof Error ? e.message : "Server error" }, { status: 500 });
  }
}

/**
 * Writes need the custom header (a plain cross-site form can't send it) and, when the browser
 * sends an Origin, it must be this server's own host.
 */
export function assertWrite(request: Request) {
  if (request.headers.get("x-workbench") !== "1") throw new HttpError(403, "Missing x-workbench header");
  const origin = request.headers.get("origin");
  if (origin) {
    let host = "";
    try {
      host = new URL(origin).host;
    } catch {}
    if (host !== request.headers.get("host")) throw new HttpError(403, "Cross-origin write refused");
  }
}

export async function jsonBody(request: Request): Promise<Record<string, unknown>> {
  const b = (await request.json().catch(() => null)) as unknown;
  if (!b || typeof b !== "object" || Array.isArray(b)) throw new HttpError(400, "JSON object body required");
  return b as Record<string, unknown>;
}

export const str = (v: unknown, max = 500) => (typeof v === "string" ? v.slice(0, max) : "");
