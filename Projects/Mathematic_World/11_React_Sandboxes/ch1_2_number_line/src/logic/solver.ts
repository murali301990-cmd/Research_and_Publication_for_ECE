/** Pure math for |x - a| (op) r. No DOM, no React: everything here is unit-tested. */

export type Op = '=' | '<' | '<=' | '>' | '>=';
export type Cmp = '<' | '<=' | '>' | '>=';

export interface Interval {
  lo: number;
  hi: number;
  loClosed: boolean;
  hiClosed: boolean;
}
export type SolutionSet = Interval[]; // normalised: sorted, disjoint, merged

const INF = Infinity;
export const iv = (lo: number, hi: number, loClosed: boolean, hiClosed: boolean): Interval => ({
  lo,
  hi,
  loClosed: lo === -INF ? false : loClosed,
  hiClosed: hi === INF ? false : hiClosed,
});

/** sort and merge overlapping / touching intervals */
export function normalize(set: SolutionSet): SolutionSet {
  const items = set
    .filter((i) => i.lo < i.hi || (i.lo === i.hi && i.loClosed && i.hiClosed))
    .map((i) => ({ ...i }))
    .sort((p, q) => p.lo - q.lo || Number(q.loClosed) - Number(p.loClosed));
  const out: Interval[] = [];
  for (const cur of items) {
    const last = out[out.length - 1];
    const touches = last && (cur.lo < last.hi || (cur.lo === last.hi && (cur.loClosed || last.hiClosed)));
    if (last && touches) {
      if (cur.hi > last.hi || (cur.hi === last.hi && cur.hiClosed)) {
        last.hi = cur.hi;
        last.hiClosed = cur.hiClosed;
      }
    } else out.push(cur);
  }
  return out;
}

/** Solution set of |x - a| op r  (r is the radius / threshold). */
export function solveAbs(a: number, r: number, op: Op): SolutionSet {
  const lo = a - r;
  const hi = a + r;
  switch (op) {
    case '=':
      if (r < 0) return [];
      if (r === 0) return [iv(a, a, true, true)];
      return [iv(lo, lo, true, true), iv(hi, hi, true, true)];
    case '<':
      return r <= 0 ? [] : [iv(lo, hi, false, false)];
    case '<=':
      return r < 0 ? [] : [iv(lo, hi, true, true)];
    case '>':
      return r < 0 ? [iv(-INF, INF, false, false)] : normalize([iv(-INF, lo, false, false), iv(hi, INF, false, false)]);
    case '>=':
      return r <= 0 ? [iv(-INF, INF, false, false)] : normalize([iv(-INF, lo, false, true), iv(hi, INF, true, false)]);
  }
}

export function contains(set: SolutionSet, x: number): boolean {
  return set.some(
    (i) => (x > i.lo || (x === i.lo && i.loClosed)) && (x < i.hi || (x === i.hi && i.hiClosed)),
  );
}

/** complement within the real line */
export function complement(set: SolutionSet): SolutionSet {
  const s = normalize(set);
  const out: Interval[] = [];
  let cursor = -INF;
  let cursorClosed = false; // is the boundary at `cursor` itself excluded-from-complement?
  for (const i of s) {
    if (i.lo > cursor || (i.lo === cursor && !i.loClosed && cursorClosed === false && cursor !== -INF)) {
      out.push(iv(cursor, i.lo, cursor === -INF ? false : !cursorClosed ? true : false, !i.loClosed));
    }
    cursor = i.hi;
    cursorClosed = i.hiClosed;
  }
  if (cursor < INF) out.push(iv(cursor, INF, !cursorClosed, false));
  return normalize(out);
}

/** truth value of  |x - a| op r  at the point x (exact; callers pass rounded slider values) */
export function holds(x: number, a: number, r: number, op: Op, eps = 1e-9): boolean {
  const d = Math.abs(x - a);
  switch (op) {
    case '=':
      return Math.abs(d - r) <= eps;
    case '<':
      return d < r - eps;
    case '<=':
      return d <= r + eps;
    case '>':
      return d > r + eps;
    case '>=':
      return d >= r - eps;
  }
}

const fmt = (v: number): string => {
  if (v === INF) return '∞';
  if (v === -INF) return '−∞';
  const s = (Math.round(v * 100) / 100).toString();
  return s.startsWith('-') ? '−' + s.slice(1) : s;
};
export const formatNumber = fmt;

/** interval notation, e.g. (−1, 5)  or  (−∞, −1] ∪ [5, ∞)  or  {−1, 5} */
export function formatSet(set: SolutionSet): string {
  const s = normalize(set);
  if (s.length === 0) return '∅';
  if (s.every((i) => i.lo === i.hi)) return '{' + s.map((i) => fmt(i.lo)).join(', ') + '}';
  return s
    .map((i) => (i.lo === i.hi ? `{${fmt(i.lo)}}` : `${i.loClosed ? '[' : '('}${fmt(i.lo)}, ${fmt(i.hi)}${i.hiClosed ? ']' : ')'}`))
    .join(' ∪ ');
}

/** same, as LaTeX for KaTeX */
export function formatSetTex(set: SolutionSet): string {
  return formatSet(set)
    .replace(/−∞/g, '-\\infty')
    .replace(/∞/g, '\\infty')
    .replace(/∅/g, '\\varnothing')
    .replace(/∪/g, '\\cup')
    .replace(/−/g, '-')
    .replace(/\{/g, '\\{')
    .replace(/\}/g, '\\}');
}
