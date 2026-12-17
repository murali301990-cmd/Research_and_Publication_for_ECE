import { NextResponse } from "next/server";

/**
 * Mutating requests must come from the dashboard itself: same Origin as the server and the
 * x-workbench header (a cross-site page cannot add it without a CORS preflight we never grant).
 */
export function guard(request: Request): NextResponse | null {
  const origin = request.headers.get("origin");
  const host = request.headers.get("host");
  if (request.headers.get("x-workbench") !== "1") {
    return NextResponse.json({ error: "missing x-workbench header" }, { status: 403 });
  }
  if (origin && host) {
    try {
      if (new URL(origin).host !== host) return NextResponse.json({ error: "cross-origin request refused" }, { status: 403 });
    } catch {
      return NextResponse.json({ error: "bad origin" }, { status: 403 });
    }
  }
  return null;
}

export async function body(request: Request): Promise<Record<string, unknown>> {
  try {
    const j = (await request.json()) as unknown;
    return j && typeof j === "object" ? (j as Record<string, unknown>) : {};
  } catch {
    return {};
  }
}

export const str = (v: unknown, max = 500) => (typeof v === "string" ? v.slice(0, max) : "");
