import { type Op, formatNumber } from './solver';

export const opTex: Record<Op, string> = { '=': '=', '<': '\\lt', '<=': '\\le', '>': '\\gt', '>=': '\\ge' };
export const opText: Record<Op, string> = { '=': '=', '<': '<', '<=': '≤', '>': '>', '>=': '≥' };

const n = (v: number) => formatNumber(v).replace('−', '-');

/** x - a  written as  x - 2 / x + 2 / x */
export const shiftTex = (a: number) => (a === 0 ? 'x' : a > 0 ? `x - ${n(a)}` : `x + ${n(-a)}`);

/** |x - a| op r  with the current numbers */
export const absTex = (a: number, r: number, op: Op) => `\\left|${shiftTex(a)}\\right| ${opTex[op]} ${n(r)}`;

/** the same statement with symbols */
export const absSymTex = (op: Op) => `\\left|x - a\\right| ${opTex[op]}\\, r`;

/** unfolded linear form:  a-r < x < a+r   or   x < a-r  or  x > a+r */
export function unfoldedTex(a: number, r: number, op: Op): string {
  const lo = n(a - r);
  const hi = n(a + r);
  if (op === '=') return r < 0 ? '\\text{no solution}' : r === 0 ? `x = ${n(a)}` : `x = ${lo}\\ \\text{or}\\ x = ${hi}`;
  if (op === '<' || op === '<=') return r < 0 || (op === '<' && r === 0) ? '\\text{no solution}' : `${lo} ${opTex[op]} x ${opTex[op]} ${hi}`;
  const o = opTex[op];
  if (r < 0 || (op === '>=' && r === 0)) return '\\text{all real } x';
  return `x ${op === '>' ? '\\lt' : '\\le'} ${lo}\\ \\text{or}\\ x ${o} ${hi}`;
}

export const dTex = (op: Op) => `d(x,a) ${opTex[op]}\\, r`;
