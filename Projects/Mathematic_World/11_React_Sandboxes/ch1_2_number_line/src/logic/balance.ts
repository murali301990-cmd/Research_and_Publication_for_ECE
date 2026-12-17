/** Equation / inequality with an affine or absolute-value left side, operated on "both sides at once". */
import { flipOp } from './ops';
import { type Op, type SolutionSet, formatNumber, iv, normalize, solveAbs } from './solver';

/** value(x) = s * g(x) + t, with g = |p x + q| (abs) or p x + q (linear) */
export interface Expr {
  s: number;
  abs: boolean;
  p: number;
  q: number;
  t: number;
}
export interface Eq {
  lhs: Expr;
  rel: Op;
  c: number; // right-hand side constant
}
export type BothKind = 'add' | 'sub' | 'mul' | 'div';

export const val = (e: Expr, x: number) => {
  const g = e.p * x + e.q;
  return e.s * (e.abs ? Math.abs(g) : g) + e.t;
};

/** linear expressions keep s = 1 and t = 0 (everything folded into p, q) */
function fold(e: Expr): Expr {
  return e.abs ? e : { s: 1, abs: false, p: e.s * e.p, q: e.s * e.q + e.t, t: 0 };
}

export function cmp(a: number, b: number, rel: Op, eps = 1e-9): boolean {
  switch (rel) {
    case '=':
      return Math.abs(a - b) <= eps;
    case '<':
      return a < b - eps;
    case '<=':
      return a <= b + eps;
    case '>':
      return a > b + eps;
    case '>=':
      return a >= b - eps;
  }
}

const ALL: SolutionSet = [iv(-Infinity, Infinity, false, false)];

/** solution set of  lhs(x) rel c  in x */
export function solveEq(eq: Eq): SolutionSet {
  const { s, abs, p, q, t } = eq.lhs;
  let rel = eq.rel;
  if (s === 0) return cmp(t, eq.c, rel) ? ALL : [];
  const d = (eq.c - t) / s;
  if (s < 0) rel = flipOp(rel);
  if (abs) {
    if (p === 0) return cmp(Math.abs(q), d, rel) ? ALL : [];
    return solveAbs(-q / p, d / Math.abs(p), rel);
  }
  if (p === 0) return cmp(q, d, rel) ? ALL : [];
  const b = (d - q) / p;
  const r2 = p < 0 ? flipOp(rel) : rel;
  switch (r2) {
    case '=':
      return [iv(b, b, true, true)];
    case '<':
      return [iv(-Infinity, b, false, false)];
    case '<=':
      return [iv(-Infinity, b, false, true)];
    case '>':
      return [iv(b, Infinity, false, false)];
    case '>=':
      return [iv(b, Infinity, true, false)];
  }
}

export interface BothResult {
  eq: Eq;
  flipped: boolean;
}

/** apply  +k, -k, *k, /k  to BOTH sides.  k < 0 for * or / flips the relation; k = 0 for * or / throws. */
export function applyBoth(eq: Eq, kind: BothKind, k: number): BothResult {
  if (kind === 'add' || kind === 'sub') {
    const c = kind === 'add' ? k : -k;
    return { eq: { lhs: fold({ ...eq.lhs, t: eq.lhs.t + c }), rel: eq.rel, c: eq.c + c }, flipped: false };
  }
  if (k === 0) throw new RangeError('cannot multiply or divide both sides by 0');
  const f = kind === 'mul' ? k : 1 / k;
  const lhs = fold({ ...eq.lhs, s: eq.lhs.s * f, t: eq.lhs.t * f });
  return { eq: { lhs, rel: f < 0 ? flipOp(eq.rel) : eq.rel, c: eq.c * f }, flipped: f < 0 };
}

/** which way the balance tips at x: >0 left pan heavier, <0 right pan heavier */
export const imbalance = (eq: Eq, x: number) => val(eq.lhs, x) - eq.c;
export const statementHolds = (eq: Eq, x: number) => cmp(val(eq.lhs, x), eq.c, eq.rel);

/** centre of the |u| fold for the number line (a in |x - a|), or 0 */
export const centre = (e: Expr) => (e.abs && e.p !== 0 ? -e.q / e.p : 0);

// ---------- LaTeX ----------
const n = (v: number) => formatNumber(Math.round(v * 1e6) / 1e6).replace('−', '-');
function join(terms: string[]): string {
  return terms
    .filter((t) => t !== '')
    .map((t, i) => (i === 0 ? t : t.startsWith('-') ? ' - ' + t.slice(1) : ' + ' + t))
    .join('');
}
function linTex(p: number, q: number): string {
  const px = p === 0 ? '' : p === 1 ? 'x' : p === -1 ? '-x' : `${n(p)}x`;
  return join([px, q !== 0 || px === '' ? n(q) : '']);
}
export function exprTex(e: Expr): string {
  if (!e.abs) return linTex(e.p, e.q);
  const sc = e.s === 1 ? '' : e.s === -1 ? '-' : n(e.s);
  return join([`${sc}\\left|${linTex(e.p, e.q)}\\right|`, e.t !== 0 ? n(e.t) : '']);
}
const relTex: Record<Op, string> = { '=': '=', '<': '\\lt', '<=': '\\le', '>': '\\gt', '>=': '\\ge' };
export const eqTex = (eq: Eq) => `${exprTex(eq.lhs)} ${relTex[eq.rel]} ${n(eq.c)}`;
export { normalize };
