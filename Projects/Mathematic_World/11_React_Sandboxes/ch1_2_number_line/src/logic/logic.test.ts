import { describe, expect, it } from 'vitest';
import { complement, contains, formatSet, holds, solveAbs } from './solver';
import { applyOp, flipOp, multiplyChain, multiplyInequality, scaleSet, shiftSet } from './ops';

describe('solveAbs  |x-a| op r', () => {
  it('< gives an open interval', () => {
    expect(formatSet(solveAbs(2, 3, '<'))).toBe('(−1, 5)');
  });
  it('<= gives a closed interval', () => {
    expect(formatSet(solveAbs(2, 3, '<='))).toBe('[−1, 5]');
  });
  it('= gives two points, one point at r=0, none for r<0', () => {
    expect(formatSet(solveAbs(2, 3, '='))).toBe('{−1, 5}');
    expect(formatSet(solveAbs(2, 0, '='))).toBe('{2}');
    expect(formatSet(solveAbs(2, -1, '='))).toBe('∅');
  });
  it('> and >= give unbounded unions', () => {
    expect(formatSet(solveAbs(2, 3, '>'))).toBe('(−∞, −1) ∪ (5, ∞)');
    expect(formatSet(solveAbs(2, 3, '>='))).toBe('(−∞, −1] ∪ [5, ∞)');
  });
  it('edge cases r<0 and r=0', () => {
    expect(solveAbs(0, -1, '<')).toEqual([]);
    expect(solveAbs(0, 0, '<')).toEqual([]);
    expect(formatSet(solveAbs(0, 0, '<='))).toBe('{0}');
    expect(formatSet(solveAbs(0, -2, '>'))).toBe('(−∞, ∞)');
    expect(formatSet(solveAbs(0, 0, '>'))).toBe('(−∞, 0) ∪ (0, ∞)');
    expect(formatSet(solveAbs(1, 0, '>='))).toBe('(−∞, ∞)');
  });
  it('contains agrees with holds on a grid', () => {
    for (const op of ['=', '<', '<=', '>', '>='] as const) {
      for (const r of [-1, 0, 1, 2.5]) {
        const set = solveAbs(1, r, op);
        for (let x = -6; x <= 8; x += 0.5) expect(contains(set, x)).toBe(holds(x, 1, r, op));
      }
    }
  });
  it('complement is the exact opposite', () => {
    for (const op of ['<', '<=', '>', '>='] as const) {
      const s = solveAbs(0, 2, op);
      const c = complement(s);
      for (let x = -5; x <= 5; x += 0.5) expect(contains(c, x)).toBe(!contains(s, x));
    }
  });
});

describe('negative multiplication flips the sign', () => {
  it('flipOp pairs', () => {
    expect(flipOp('<')).toBe('>');
    expect(flipOp('>')).toBe('<');
    expect(flipOp('<=')).toBe('>=');
    expect(flipOp('>=')).toBe('<=');
    expect(flipOp('=')).toBe('=');
  });
  it('x < 3 times -2 becomes -2x > -6', () => {
    expect(multiplyInequality('<', 3, -2)).toEqual({ op: '>', c: -6, flipped: true });
  });
  it('x <= 3 times 2 keeps <= and does not flip', () => {
    expect(multiplyInequality('<=', 3, 2)).toEqual({ op: '<=', c: 6, flipped: false });
  });
  it('multiplying by 0 is rejected', () => {
    expect(() => multiplyInequality('<', 3, 0)).toThrow();
    expect(() => multiplyChain({ lo: 0, loOp: '<', hi: 1, hiOp: '<' }, 0)).toThrow();
  });
  it('chain -1 < x <= 5 times -1 reflects: -5 <= -x < 1, strictness moves', () => {
    const r = multiplyChain({ lo: -1, loOp: '<', hi: 5, hiOp: '<=' }, -1);
    expect(r.flipped).toBe(true);
    expect(r.chain).toEqual({ lo: -5, loOp: '<=', hi: 1, hiOp: '<' });
    expect(r.intermediate).toEqual({ left: 1, leftOp: '>', right: -5, rightOp: '>=' });
  });
  it('positive k keeps the chain', () => {
    const r = multiplyChain({ lo: -1, loOp: '<', hi: 5, hiOp: '<=' }, 2);
    expect(r.flipped).toBe(false);
    expect(r.chain).toEqual({ lo: -2, loOp: '<', hi: 10, hiOp: '<=' });
  });
});

describe('operations on the statement and on the set agree', () => {
  it('shift: solving after +c equals shifting the solution set', () => {
    for (const op of ['=', '<', '<=', '>', '>='] as const) {
      const s = { a: 2, r: 3, x: 1, op };
      const res = applyOp(s, 'add', 4);
      expect(res.state.a).toBe(6);
      expect(formatSet(solveAbs(res.state.a, res.state.r, op))).toBe(formatSet(shiftSet(solveAbs(2, 3, op), 4)));
    }
  });
  it('scale by k (incl. negative): solving the new statement equals scaling the set', () => {
    for (const k of [2, 0.5, -1, -3]) {
      for (const op of ['=', '<', '<=', '>', '>='] as const) {
        const s = { a: 2, r: 3, x: 1, op };
        const res = applyOp(s, 'mul', k);
        const viaSolve = formatSet(solveAbs(res.state.a, res.state.r, op));
        const viaSet = formatSet(scaleSet(solveAbs(2, 3, op), k));
        expect(viaSolve).toBe(viaSet);
        expect(res.flipped).toBe(k < 0);
        expect(res.reflected).toBe(k < 0);
      }
    }
  });
  it('divide by k is multiplication by 1/k; divide by 0 throws', () => {
    const res = applyOp({ a: 4, r: 2, x: 4, op: '<' }, 'div', -2);
    expect(res.state).toEqual({ a: -2, r: 1, x: -2, op: '<' });
    expect(res.flipped).toBe(true);
    expect(() => applyOp({ a: 1, r: 1, x: 1, op: '<' }, 'div', 0)).toThrow();
  });
  it('sub is add of the negative', () => {
    expect(applyOp({ a: 1, r: 1, x: 5, op: '<' }, 'sub', 3).state).toMatchObject({ a: -2, x: 2, r: 1 });
  });
});

describe('truth badge', () => {
  it('holds', () => {
    expect(holds(5, 2, 3, '<=')).toBe(true);
    expect(holds(5, 2, 3, '<')).toBe(false);
    expect(holds(5, 2, 3, '=')).toBe(true);
    expect(holds(-1, 2, 3, '>=')).toBe(true);
  });
});
