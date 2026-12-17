/** Arithmetic operations on a statement |x - a| op r, and the sign-flip rule for negative multipliers. */
import { type Cmp, type Interval, type Op, type SolutionSet, iv, normalize } from './solver';

export type OpKind = 'add' | 'sub' | 'mul' | 'div';

export interface State {
  a: number;
  r: number;
  x: number;
  op: Op;
}

/** < <-> >,  <= <-> >=,  = unchanged  (what multiplying/dividing by a negative number does) */
export function flipOp(op: Op): Op {
  switch (op) {
    case '<':
      return '>';
    case '>':
      return '<';
    case '<=':
      return '>=';
    case '>=':
      return '<=';
    default:
      return op;
  }
}

/** one-sided inequality  x op c  multiplied by k:  k*x op' k*c.  k<0 flips the sign, k=0 is not allowed. */
export function multiplyInequality(op: Op, c: number, k: number): { op: Op; c: number; flipped: boolean } {
  if (k === 0) throw new RangeError('cannot multiply an inequality by 0 (all information is lost)');
  return k < 0 ? { op: flipOp(op), c: k * c, flipped: true } : { op, c: k * c, flipped: false };
}

/**
 * Compound inequality  lo (loOp) x (hiOp) hi  with loOp,hiOp in {<, <=}, written in ascending order.
 * Multiply by k and re-write ascending:  k<0 reflects the interval across 0, swaps the endpoints
 * and moves each strictness to the opposite endpoint.
 */
export interface Chain {
  lo: number;
  loOp: '<' | '<=';
  hi: number;
  hiOp: '<' | '<=';
}
export interface ChainResult {
  chain: Chain; // ascending form after the operation
  intermediate: { left: number; leftOp: Cmp; right: number; rightOp: Cmp } | null; // raw k*lo ? k*x ? k*hi with flipped signs (k<0 only)
  flipped: boolean;
}
export function multiplyChain(c: Chain, k: number): ChainResult {
  if (k === 0) throw new RangeError('cannot multiply an inequality by 0');
  if (k > 0) {
    return { chain: { lo: k * c.lo, loOp: c.loOp, hi: k * c.hi, hiOp: c.hiOp }, intermediate: null, flipped: false };
  }
  const flipTo = (o: '<' | '<='): Cmp => (o === '<' ? '>' : '>=');
  return {
    chain: { lo: k * c.hi, loOp: c.hiOp, hi: k * c.lo, hiOp: c.loOp },
    intermediate: { left: k * c.lo, leftOp: flipTo(c.loOp), right: k * c.hi, rightOp: flipTo(c.hiOp) },
    flipped: true,
  };
}

/** image of a solution set under x -> x + c  */
export function shiftSet(set: SolutionSet, c: number): SolutionSet {
  return set.map((i) => iv(i.lo + c, i.hi + c, i.loClosed, i.hiClosed));
}

/** image of a solution set under x -> k x  (k != 0). k<0: reflect, swap endpoints and closedness. */
export function scaleSet(set: SolutionSet, k: number): SolutionSet {
  if (k === 0) throw new RangeError('scale factor must be non-zero');
  const mapped: Interval[] = set.map((i) =>
    k > 0
      ? iv(k * i.lo, k * i.hi, i.loClosed, i.hiClosed)
      : iv(k * i.hi, k * i.lo, i.hiClosed, i.loClosed),
  );
  return normalize(mapped);
}

export interface OpResult {
  state: State;
  /** a negative multiplier reflected the line across 0 (and flips the linear inequality signs) */
  reflected: boolean;
  /** the unfolded inequality sign flips (k < 0 for mul/div) */
  flipped: boolean;
  /** effective multiplier on the variable (1 for add/sub) and shift */
  factor: number;
  shift: number;
}

/**
 * Apply  +c, -c, *k, /k  to the variable (x' = f(x)). The statement |x - a| op r is rewritten for the new variable:
 *   x + c :  a' = a + c, r' = r                (translate)
 *   k x   :  a' = k a,   r' = |k| r            (|kx - ka| = |k||x - a|, op unchanged for the distance form)
 * For k < 0 the *linear* form flips (see multiplyChain), shown with `flipped = true`.
 */
export function applyOp(s: State, kind: OpKind, k: number): OpResult {
  const clamp = (v: number) => Math.max(-1e4, Math.min(1e4, v));
  if (kind === 'add' || kind === 'sub') {
    const c = kind === 'add' ? k : -k;
    return {
      state: { ...s, a: clamp(s.a + c), x: clamp(s.x + c) },
      reflected: false,
      flipped: false,
      factor: 1,
      shift: c,
    };
  }
  if (k === 0) throw new RangeError('multiplier / divisor must be non-zero');
  const f = kind === 'mul' ? k : 1 / k;
  return {
    state: { ...s, a: clamp(s.a * f), x: clamp(s.x * f), r: clamp(s.r * Math.abs(f)) },
    reflected: f < 0,
    flipped: f < 0,
    factor: f,
    shift: 0,
  };
}
