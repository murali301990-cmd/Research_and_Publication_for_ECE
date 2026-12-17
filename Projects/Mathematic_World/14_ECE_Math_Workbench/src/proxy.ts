import { NextResponse, type NextRequest } from "next/server";
import { hostOf, SANDBOX_HOST } from "@/lib/sandbox-origin";

// The sandbox origin may only reach sandbox files, never the dashboard pages or its APIs.
export function proxy(request: NextRequest) {
  if (hostOf(request.headers.get("host")) === SANDBOX_HOST && !request.nextUrl.pathname.startsWith("/api/sandbox/")) {
    return new NextResponse("Not found", { status: 404 });
  }
  return NextResponse.next();
}
