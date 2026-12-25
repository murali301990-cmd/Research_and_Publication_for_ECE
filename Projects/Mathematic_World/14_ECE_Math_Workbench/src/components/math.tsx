"use client";

import katex from "katex";
import { memo, useMemo } from "react";

/** The most recently typeset formulas, so a lab that flips between two states never typesets the same TeX twice. */
const typeset = new Map<string, string>();
const TYPESET_MAX = 100;
function render(tex: string, display: boolean): string {
  const key = (display ? "D" : "I") + tex;
  let html = typeset.get(key);
  if (html === undefined) html = katex.renderToString(tex, { displayMode: display, throwOnError: false, strict: "ignore", trust: false });
  else typeset.delete(key);
  typeset.set(key, html);
  if (typeset.size > TYPESET_MAX) typeset.delete(typeset.keys().next().value!);
  return html;
}

/** A display equation. */
export const Equation = memo(function Equation({ tex }: { tex: string }) {
  const html = useMemo(() => render(tex, true), [tex]);
  return <div className="text-slate-900" dangerouslySetInnerHTML={{ __html: html }} />;
});

/** Text with inline $…$ math. */
export const MathText = memo(function MathText({ text }: { text: string }) {
  const parts = useMemo(() => text.split(/(\$[^$]+\$)/g), [text]);
  return (
    <>
      {parts.map((p, i) =>
        p.length > 2 && p.startsWith("$") && p.endsWith("$") ? (
          <span key={i} dangerouslySetInnerHTML={{ __html: render(p.slice(1, -1), false) }} />
        ) : (
          <span key={i}>{p}</span>
        ),
      )}
    </>
  );
});

/** Display equations written in a sandbox's own source ($$…$$ or \[…\]), used when it sends no telemetry. */
export function extractEquations(source: string, max = 12): string[] {
  // Only the page's own markup: math inside <script>/<style> is JS-escaped or templated, not real TeX.
  const markup = source.replace(/<(script|style)\b[\s\S]*?<\/\1>/gi, " ");
  const out: string[] = [];
  const re = /\$\$([\s\S]+?)\$\$|\\\[([\s\S]+?)\\\]/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(markup)) && out.length < max) {
    const tex = (m[1] ?? m[2] ?? "").trim();
    if (!tex || tex.length > 400 || tex.includes("${") || out.includes(tex)) continue;
    try {
      katex.renderToString(tex, { throwOnError: true, strict: "ignore" });
      out.push(tex);
    } catch {
      /* not valid TeX — skip */
    }
  }
  return out;
}
