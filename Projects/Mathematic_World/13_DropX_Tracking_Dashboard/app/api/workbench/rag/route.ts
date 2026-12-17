import { NextResponse } from "next/server";
import { body, guard, str } from "@/lib/server/guard";
import { ragSearch } from "@/lib/server/rag-worker";
import { readRagStatus } from "@/lib/server/telemetry";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json({ rags: await readRagStatus() });
}

// Hybrid BM25 + dense search through the workspace's own ee_rag_bridge.py (local Python process).
export async function POST(request: Request) {
  const denied = guard(request);
  if (denied) return denied;
  const b = await body(request);
  const rag = str(b.rag, 10);
  if (rag !== "math" && rag !== "ee") return NextResponse.json({ ok: false, error: "rag must be math or ee" }, { status: 400 });
  const query = str(b.query, 500).trim();
  if (!query) return NextResponse.json({ ok: false, error: "Type a question first." }, { status: 400 });
  const k = Math.min(20, Math.max(1, Number(b.k) || 5));
  return NextResponse.json(await ragSearch({ rag, query, k, filter: str(b.filter, 60), kind: str(b.kind, 30) }));
}
