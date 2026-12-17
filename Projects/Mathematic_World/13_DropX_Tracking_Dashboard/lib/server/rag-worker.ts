// One long-lived local Python process that imports the workspace's ee_rag_bridge.py, so the
// embedding model loads once instead of per query. Talks JSON lines over stdin/stdout (no network).
import { spawn, type ChildProcessWithoutNullStreams } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import { getConfig } from "./config";

const MARK = "@@WBRAG@@";
// Library chatter (model loading, warnings) may print to stdout, so replies carry a marker prefix.
const SCRIPT = `
import json, os, sys
root = sys.argv[1]
sys.path.insert(0, root)
os.chdir(root)
out = sys.stdout
sys.stdout = sys.stderr
import ee_rag_bridge as b
for line in sys.stdin:
    req = {}
    try:
        req = json.loads(line)
        a = req.get("args", {})
        if req.get("op") == "search":
            res = b.search(a.get("rag", ""), a.get("query", ""), int(a.get("k", 5)), a.get("filter", ""), a.get("kind", ""), False)
        else:
            res = {"ok": False, "error": "unknown op"}
    except Exception as e:
        res = {"ok": False, "error": f"{type(e).__name__}: {e}"}
    out.write("${MARK}" + json.dumps({"id": req.get("id"), "result": res}, default=str) + "\\n")
    out.flush()
`;

interface Worker {
  proc: ChildProcessWithoutNullStreams;
  pending: Map<number, (v: unknown) => void>;
  buf: string;
  stderr: string;
}
const g = globalThis as unknown as { __wbRag?: Worker; __wbRagSeq?: number };

export const ragWorkerAlive = () => !!g.__wbRag && g.__wbRag.proc.exitCode === null;

function start(): Worker {
  const { root } = getConfig();
  if (!existsSync(path.join(/*turbopackIgnore: true*/ root, "ee_rag_bridge.py"))) throw new Error("ee_rag_bridge.py not found at the workspace root");
  const proc = spawn(/*turbopackIgnore: true*/ process.env.DASHBOARD_PYTHON || "python", ["-c", SCRIPT, root], {
    cwd: root,
    windowsHide: true,
    env: { ...process.env, PYTHONIOENCODING: "utf-8", ANONYMIZED_TELEMETRY: "False", HF_HUB_OFFLINE: "1" },
  });
  const w: Worker = { proc, pending: new Map(), buf: "", stderr: "" };
  proc.stdout.setEncoding("utf8");
  proc.stdout.on("data", (chunk: string) => {
    w.buf += chunk;
    let i: number;
    while ((i = w.buf.indexOf("\n")) >= 0) {
      const line = w.buf.slice(0, i);
      w.buf = w.buf.slice(i + 1);
      const at = line.indexOf(MARK);
      if (at < 0) continue;
      try {
        const msg = JSON.parse(line.slice(at + MARK.length)) as { id: number; result: unknown };
        w.pending.get(msg.id)?.(msg.result);
        w.pending.delete(msg.id);
      } catch {
        /* partial or foreign line */
      }
    }
  });
  proc.stderr.setEncoding("utf8");
  proc.stderr.on("data", (c: string) => (w.stderr = (w.stderr + c).slice(-2000)));
  const fail = (why: string) => {
    for (const resolve of w.pending.values()) resolve({ ok: false, error: why });
    w.pending.clear();
    if (g.__wbRag === w) g.__wbRag = undefined;
  };
  proc.on("error", (e) => fail(`Could not start python: ${e.message}`));
  proc.on("exit", (code) => fail(`RAG worker exited (code ${code}). ${w.stderr.split(/\r?\n/).filter(Boolean).slice(-2).join(" ")}`));
  g.__wbRag = w;
  return w;
}

export function ragSearch(args: { rag: string; query: string; k: number; filter: string; kind: string }, timeoutMs = 180_000): Promise<unknown> {
  const w = ragWorkerAlive() ? g.__wbRag! : start();
  const id = (g.__wbRagSeq = (g.__wbRagSeq ?? 0) + 1);
  return new Promise((resolve) => {
    const timer = setTimeout(() => {
      w.pending.delete(id);
      resolve({ ok: false, error: "The RAG search timed out (first query loads the embedding model)." });
    }, timeoutMs);
    w.pending.set(id, (v) => {
      clearTimeout(timer);
      resolve(v);
    });
    w.proc.stdin.write(JSON.stringify({ id, op: "search", args }) + "\n");
  });
}

export function stopRagWorker() {
  g.__wbRag?.proc.kill();
  g.__wbRag = undefined;
}
