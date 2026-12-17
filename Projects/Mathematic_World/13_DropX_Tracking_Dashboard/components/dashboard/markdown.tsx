import { cn } from "@/lib/utils";
import { Fragment } from "react";

// Small, dependency-free Markdown renderer (headings, lists, tables, code, quotes, inline styles).
// It builds React elements only, so file content is never injected as HTML.

function inline(text: string): React.ReactNode[] {
  const out: React.ReactNode[] = [];
  const re = /(`[^`]+`)|(\*\*[^*]+\*\*)|(\*[^*\s][^*]*\*)|(\[[^\]]+\]\([^)]+\))/g;
  let last = 0;
  let m: RegExpExecArray | null;
  let k = 0;
  while ((m = re.exec(text))) {
    if (m.index > last) out.push(text.slice(last, m.index));
    const t = m[0];
    if (t.startsWith("`")) out.push(<code key={k++} className="rounded bg-muted px-1 py-0.5 font-mono text-[0.85em]">{t.slice(1, -1)}</code>);
    else if (t.startsWith("**")) out.push(<strong key={k++}>{t.slice(2, -2)}</strong>);
    else if (t.startsWith("*")) out.push(<em key={k++}>{t.slice(1, -1)}</em>);
    else out.push(<span key={k++} className="text-primary underline-offset-2">{t.slice(1, t.indexOf("]"))}</span>);
    last = m.index + t.length;
  }
  if (last < text.length) out.push(text.slice(last));
  return out;
}

export function Markdown({ source, className }: { source: string; className?: string }) {
  const lines = source.replace(/\r\n/g, "\n").split("\n");
  const blocks: React.ReactNode[] = [];
  let i = 0;
  let key = 0;
  while (i < lines.length) {
    const line = lines[i];
    if (/^```/.test(line)) {
      const buf: string[] = [];
      i++;
      while (i < lines.length && !/^```/.test(lines[i])) buf.push(lines[i++]);
      i++;
      blocks.push(<pre key={key++} className="overflow-auto rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">{buf.join("\n")}</pre>);
    } else if (/^#{1,6}\s/.test(line)) {
      const level = /^#+/.exec(line)![0].length;
      const text = line.replace(/^#+\s*/, "");
      const cls = ["text-xl", "text-lg", "text-base", "text-sm", "text-sm", "text-xs"][level - 1];
      blocks.push(<p key={key++} className={cn("mt-3 font-semibold", cls)}>{inline(text)}</p>);
      i++;
    } else if (/^\s*([-*+]|\d+\.)\s/.test(line)) {
      const ordered = /^\s*\d+\./.test(line);
      const items: React.ReactNode[] = [];
      while (i < lines.length && /^\s*([-*+]|\d+\.)\s/.test(lines[i])) {
        const indent = /^\s*/.exec(lines[i])![0].length;
        items.push(
          <li key={i} style={{ marginLeft: Math.min(indent, 12) * 6 }}>
            {inline(lines[i].replace(/^\s*([-*+]|\d+\.)\s/, "").replace(/^\[( |x)\]\s/i, (_, c) => (c === " " ? "☐ " : "☑ ")))}
          </li>,
        );
        i++;
      }
      blocks.push(ordered ? <ol key={key++} className="list-decimal space-y-0.5 pl-5">{items}</ol> : <ul key={key++} className="list-disc space-y-0.5 pl-5">{items}</ul>);
    } else if (/^\|.*\|\s*$/.test(line) && /^\|?\s*:?-{2,}/.test(lines[i + 1] ?? "")) {
      const cells = (l: string) => l.trim().replace(/^\||\|$/g, "").split("|").map((c) => c.trim());
      const head = cells(line);
      i += 2;
      const rows: string[][] = [];
      while (i < lines.length && /^\|.*\|\s*$/.test(lines[i])) rows.push(cells(lines[i++]));
      blocks.push(
        <div key={key++} className="overflow-auto">
          <table className="w-full border-collapse text-xs">
            <thead><tr>{head.map((h, c) => <th key={c} className="border border-border bg-muted px-2 py-1 text-left font-semibold">{inline(h)}</th>)}</tr></thead>
            <tbody>{rows.map((r, ri) => <tr key={ri}>{r.map((c, ci) => <td key={ci} className="border border-border px-2 py-1">{inline(c)}</td>)}</tr>)}</tbody>
          </table>
        </div>,
      );
    } else if (/^>\s?/.test(line)) {
      const buf: string[] = [];
      while (i < lines.length && /^>\s?/.test(lines[i])) buf.push(lines[i++].replace(/^>\s?/, ""));
      blocks.push(<blockquote key={key++} className="border-l-4 border-border pl-3 text-muted-foreground">{inline(buf.join(" "))}</blockquote>);
    } else if (/^---+\s*$/.test(line)) {
      blocks.push(<hr key={key++} className="border-border" />);
      i++;
    } else if (line.trim() === "") {
      i++;
    } else {
      const buf: string[] = [];
      while (i < lines.length && lines[i].trim() !== "" && !/^(```|#{1,6}\s|>|\s*([-*+]|\d+\.)\s|\|)/.test(lines[i])) buf.push(lines[i++]);
      if (buf.length === 0) buf.push(lines[i++]);
      blocks.push(<p key={key++}>{inline(buf.join(" "))}</p>);
    }
  }
  return (
    <div className={cn("space-y-2 text-sm leading-relaxed", className)}>
      {blocks.map((b, n) => <Fragment key={n}>{b}</Fragment>)}
    </div>
  );
}
