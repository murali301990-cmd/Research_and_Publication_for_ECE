import { describe, expect, it } from 'vitest';
import { type BothKind, type Eq, applyBoth, centre, eqTex, imbalance, solveEq, statementHolds } from './balance';
import { formatSet } from './solver';

const lin = (p: number, q: number, rel: Eq['rel'], c: number): Eq => ({ lhs: { s: 1, abs: false, p, q, t: 0 }, rel, c });
const abs = (s: number, p: number, q: number, t: number, rel: Eq['rel'], c: number): Eq => ({ lhs: { s, abs: true, p, q, t }, rel, c });

describe('presets', () => {
  it('2x+1 = 7  ->  x = 3', () => expect(formatSet(solveEq(lin(2, 1, '=', 7)))).toBe('{3}'));
  it('-2x+3 < 9  ->  x > -3 (sign flips when dividing by -2)', () => expect(formatSet(solveEq(lin(-2, 3, '<', 9)))).toBe('(−3, ∞)'));
  it('|x-1| <= 3  ->  [-2, 4]', () => expect(formatSet(solveEq(abs(1, 1, -1, 0, '<=', 3)))).toBe('[−2, 4]'));
  it('-2|x-1|+4 > -2  ->  (-2, 4)', () => expect(formatSet(solveEq(abs(-2, 1, -1, 4, '>', -2)))).toBe('(−2, 4)'));
});

describe('balance operations keep the solution set', () => {
  const cases: Eq[] = [lin(2, 1, '=', 7), lin(-2, 3, '<', 9), lin(3, -2, '>=', 4), abs(1, 1, -1, 0, '<=', 3), abs(-2, 1, -1, 4, '>', -2), abs(2, -1, 3, 1, '>=', 7)];
  const ops: [BothKind, number][] = [['add', 4], ['sub', 2.5], ['mul', 3], ['mul', -2], ['div', 4], ['div', -0.5]];
  it('every op on every statement preserves the solution set', () => {
    for (const eq of cases) {
      for (const [kind, k] of ops) {
        const r = applyBoth(eq, kind, k);
        expect(formatSet(solveEq(r.eq))).toBe(formatSet(solveEq(eq)));
      }
    }
  });
  it('chains of operations still preserve it', () => {
    let eq = lin(-2, 3, '<', 9);
    const want = formatSet(solveEq(eq));
    for (const [kind, k] of [['sub', 3], ['div', -2], ['mul', 5], ['add', 1]] as [BothKind, number][]) eq = applyBoth(eq, kind, k).eq;
    expect(formatSet(solveEq(eq))).toBe(want);
  });
});

describe('sign flip', () => {
  it('only mul/div by a negative number flips', () => {
    const eq = lin(-2, 3, '<', 9);
    expect(applyBoth(eq, 'mul', -1).flipped).toBe(true);
    expect(applyBoth(eq, 'div', -2).flipped).toBe(true);
    expect(applyBoth(eq, 'mul', 2).flipped).toBe(false);
    expect(applyBoth(eq, 'add', -5).flipped).toBe(false);
    expect(applyBoth(eq, 'sub', -5).flipped).toBe(false);
  });
  it('relation maps  <,<=,>,>=  and keeps =', () => {
    expect(applyBoth(lin(1, 0, '<', 1), 'mul', -1).eq.rel).toBe('>');
    expect(applyBoth(lin(1, 0, '<=', 1), 'mul', -1).eq.rel).toBe('>=');
    expect(applyBoth(lin(1, 0, '>', 1), 'div', -3).eq.rel).toBe('<');
    expect(applyBoth(lin(1, 0, '>=', 1), 'div', -3).eq.rel).toBe('<=');
    expect(applyBoth(lin(1, 0, '=', 1), 'mul', -1).eq.rel).toBe('=');
  });
  it('-2x+3 < 9  ÷(-2)  gives  x - 1.5 > -3', () => {
    const r = applyBoth(lin(-2, 3, '<', 9), 'div', -2);
    expect(r.eq.rel).toBe('>');
    expect(r.eq.lhs.p).toBeCloseTo(1);
    expect(r.eq.lhs.q).toBeCloseTo(-1.5);
    expect(r.eq.c).toBeCloseTo(-4.5);
  });
  it('zero multiplier / divisor is rejected', () => {
    expect(() => applyBoth(lin(1, 0, '=', 1), 'mul', 0)).toThrow();
    expect(() => applyBoth(lin(1, 0, '=', 1), 'div', 0)).toThrow();
  });
});

describe('balance tilt and truth', () => {
  it('level when LHS = RHS (x = 3 for 2x+1 = 7)', () => {
    expect(imbalance(lin(2, 1, '=', 7), 3)).toBe(0);
    expect(statementHolds(lin(2, 1, '=', 7), 3)).toBe(true);
  });
  it('left pan heavier when LHS > RHS', () => expect(imbalance(lin(2, 1, '=', 7), 5)).toBeGreaterThan(0));
  it('right pan heavier when LHS < RHS', () => expect(imbalance(lin(2, 1, '=', 7), 0)).toBeLessThan(0));
  it('truth at a sample point', () => {
    expect(statementHolds(lin(-2, 3, '<', 9), 0)).toBe(true);
    expect(statementHolds(lin(-2, 3, '<', 9), -4)).toBe(false);
  });
});

describe('helpers', () => {
  it('centre of |x-1| is 1, linear is 0', () => {
    expect(centre(abs(1, 1, -1, 0, '<=', 3).lhs)).toBe(1);
    expect(centre(lin(2, 1, '=', 7).lhs)).toBe(0);
  });
  it('eqTex formats', () => {
    expect(eqTex(lin(2, 1, '=', 7))).toBe('2x + 1 = 7');
    expect(eqTex(lin(-2, 3, '<', 9))).toBe('-2x + 3 \\lt 9');
    expect(eqTex(abs(1, 1, -1, 0, '<=', 3))).toBe('\\left|x - 1\\right| \\le 3');
  });
});
