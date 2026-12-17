import { NextResponse, type NextRequest } from "next/server";
import { SANDBOX_HOST } from "@/lib/sandbox-origin";

// The sandbox origin may only reach sandbox files, never the dashboard or its APIs.
export function proxy(request: NextRequest) {
  const host = (request.headers.get("host") ?? "").replace(/:\d+$/, "").toLowerCase();
  if (host === SANDBOX_HOST && !request.nextUrl.pathname.startsWith("/api/sandbox/")) {
    return new NextResponse("Not found", { status: 404 });
  }
  return NextResponse.next();
}
