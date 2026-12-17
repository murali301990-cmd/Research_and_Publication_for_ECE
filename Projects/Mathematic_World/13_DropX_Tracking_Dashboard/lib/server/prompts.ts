import type { IdeaEntry, Prompt } from "@/types/workspace";

const HEADING = /^##\s+Prompt\s+(\d+)\s*(?:[—–:-]+\s*(.*))?$/i;
const FENCE = /^```/;

function firstFence(lines: string[]): string | null {
  let start = -1;
  for (let i = 0; i < lines.length; i++) {
    if (FENCE.test(lines[i])) {
      if (start < 0) start = i;
      else return lines.slice(start + 1, i).join("\n").trim();
    }
  }
  return null;
}

/** Parses a Claude_Code_Prompts_*.md file into individual prompts. */
export function parsePrompts(md: string): Prompt[] {
  const lines = md.replace(/\r\n/g, "\n").split("\n");
  const sections: { n: number; title: string; body: string[] }[] = [];
  let current: { n: number; title: string; body: string[] } | null = null;
  let inFence = false;

  for (const line of lines) {
    if (FENCE.test(line)) inFence = !inFence;
    const m = !inFence ? HEADING.exec(line) : null;
    if (m) {
      current = { n: Number(m[1]), title: (m[2] ?? "").trim(), body: [] };
      sections.push(current);
    } else if (current) {
      current.body.push(line);
    }
  }

  if (sections.length === 0) {
    const text = firstFence(lines);
    if (!text) return [];
    const h1 = lines.find((l) => /^#\s+/.test(l));
    return [{ n: 1, title: h1 ? h1.replace(/^#\s+/, "").trim() : "Prompt", text }];
  }

  return sections
    .map((s) => {
      const imgMatch = s.body.join("\n").match(/\*\*Reference Image:\*\*\s*`([^`]+)`/i);
      const text =
        firstFence(s.body) ??
        s.body
          .filter((l) => !/^\*\*Reference Image/i.test(l) && l.trim() !== "---")
          .join("\n")
          .trim();
      const p: Prompt = { n: s.n, title: s.title, text };
      if (imgMatch) p.image = imgMatch[1];
      return p;
    })
    .filter((p) => p.text.length > 0);
}

/** IDEAS_LOG.md entries start with "## <date> — <title>"; newest first. */
export function parseIdeasLog(md: string): IdeaEntry[] {
  const out: IdeaEntry[] = [];
  let cur: IdeaEntry | null = null;
  for (const line of md.replace(/\r\n/g, "\n").split("\n")) {
    const m = /^##\s+(\d{4}-\d{2}-\d{2}(?:[ T]\d{2}:\d{2})?)\s*[—–-]\s*(.+)$/.exec(line);
    if (m) {
      cur = { date: m[1], title: m[2].trim(), body: "" };
      out.push(cur);
      continue;
    }
    if (!cur) continue;
    const t = /^-\s+\*\*Topic:\*\*\s*(.+)$/.exec(line);
    const ty = /^-\s+\*\*Type:\*\*\s*(.+)$/.exec(line);
    if (ty) cur.type = ty[1].trim();
    else if (t) cur.topic = t[1].trim();
    else cur.body += (cur.body ? "\n" : "") + line;
  }
  return out.map((e) => ({ ...e, body: e.body.trim() })).reverse();
}

export function formatIdeaEntry(
  input: { title: string; type?: string; topic?: string; body?: string },
  now = new Date(),
): string {
  const pad = (n: number) => String(n).padStart(2, "0");
  const stamp = `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())} ${pad(now.getHours())}:${pad(now.getMinutes())}`;
  const oneLine = (s: string) => s.replace(/\s+/g, " ").trim();
  const lines = [`## ${stamp} — ${oneLine(input.title)}`];
  if (input.type && oneLine(input.type)) lines.push(`- **Type:** ${oneLine(input.type)}`);
  if (input.topic && oneLine(input.topic)) lines.push(`- **Topic:** ${oneLine(input.topic)}`);
  if (input.body?.trim()) lines.push("", input.body.trim().replace(/^##\s/gm, "\\## "));
  return lines.join("\n") + "\n";
}

export const IDEAS_LOG_HEADER =
  "# Ideas Log\n\nAppended by the Tracking Dashboard (Idea Capture). Newest entries are at the bottom.\n\n";
