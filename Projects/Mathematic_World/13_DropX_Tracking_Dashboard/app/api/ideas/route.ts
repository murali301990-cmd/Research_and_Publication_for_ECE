import { guard } from "@/lib/server/guard";
import { promises as fs } from "node:fs";
import path from "node:path";
import { NextResponse } from "next/server";
import { getConfig } from "@/lib/server/config";
import { formatIdeaEntry, IDEAS_LOG_HEADER, parseIdeasLog } from "@/lib/server/prompts";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const TYPES = ["Research idea", "Sandbox topic", "Simulation task", "Note"];

export async function GET() {
  const { root, ideasLog } = getConfig();
  try {
    return NextResponse.json({ path: ideasLog, ideas: parseIdeasLog(await fs.readFile(path.join(root, ideasLog), "utf8")) });
  } catch {
    return NextResponse.json({ path: ideasLog, ideas: [] });
  }
}

// Appends one entry to IDEAS_LOG.md; the file watcher then reports it as a change.
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  let payload: { title?: unknown; type?: unknown; topic?: unknown; body?: unknown };
  try {
    payload = await request.json();
  } catch {
    return NextResponse.json({ error: "invalid JSON" }, { status: 400 });
  }
  const str = (v: unknown) => (typeof v === "string" ? v : "");
  const title = str(payload.title).trim();
  const topic = str(payload.topic).trim();
  const type = TYPES.includes(str(payload.type)) ? str(payload.type) : "";
  const body = str(payload.body);
  if (!title) return NextResponse.json({ error: "A title is required." }, { status: 400 });
  if (title.length > 200 || topic.length > 200 || body.length > 10_000) {
    return NextResponse.json({ error: "Entry is too long." }, { status: 413 });
  }
  const { root, ideasLog } = getConfig();
  const abs = path.join(root, ideasLog);
  try {
    await fs.mkdir(path.dirname(abs), { recursive: true });
    const exists = await fs.stat(abs).then(() => true, () => false);
    const entry = formatIdeaEntry({ title, type, topic, body });
    await fs.appendFile(abs, (exists ? "\n" : IDEAS_LOG_HEADER) + entry, "utf8");
    return NextResponse.json({ ok: true, path: ideasLog }, { status: 201 });
  } catch {
    return NextResponse.json({ error: "Could not write the ideas log." }, { status: 500 });
  }
}
