import { NextResponse, type NextRequest } from "next/server";
import { body, guard, str } from "@/lib/server/guard";
import { logTokens, readTokens, validProject } from "@/lib/server/telemetry";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  const project = request.nextUrl.searchParams.get("project") ?? "";
  if (!validProject(project)) return NextResponse.json({ error: "unknown project" }, { status: 400 });
  return NextResponse.json(await readTokens(project));
}

export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const b = await body(request);
  const project = str(b.project, 80);
  const agent = str(b.agent, 80).trim();
  if (!validProject(project) || !agent) return NextResponse.json({ error: "project and agent are required" }, { status: 400 });
  const input = Number(b.input) || 0;
  const output = Number(b.output) || 0;
  if (input < 0 || output < 0 || input + output <= 0 || input + output > 1e9) return NextResponse.json({ error: "enter input and/or output tokens (1 to 1e9)" }, { status: 400 });
  return NextResponse.json(await logTokens(project, { agent, query: str(b.query, 300), input, output, limit: Number(b.limit) || undefined }));
}
