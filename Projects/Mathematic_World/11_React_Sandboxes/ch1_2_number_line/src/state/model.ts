/** Shared model for every tab: one statement |x - a| op r plus an operand k, with undo history. */
import { useSyncExternalStore } from 'react';
import { type OpKind, type OpResult, type State, applyOp } from '../logic/ops';
import type { Op } from '../logic/solver';

export interface LastOp {
  id: number;
  kind: OpKind;
  k: number;
  before: State;
  result: OpResult;
}
export interface Model extends State {
  k: number;
  history: State[];
  last: LastOp | null;
}

const DEFAULT: Omit<Model, 'history' | 'last'> = { a: 2, r: 3, x: 1, k: 2, op: '<' };
let m: Model = { ...DEFAULT, history: [], last: null };
let opId = 0;
const subs = new Set<() => void>();
const emit = (p: Partial<Model>) => {
  m = { ...m, ...p };
  subs.forEach((f) => f());
};
const snap = (): State => ({ a: m.a, r: m.r, x: m.x, op: m.op });

export const getModel = () => m;
export const useModel = () =>
  useSyncExternalStore(
    (f) => {
      subs.add(f);
      return () => subs.delete(f);
    },
    getModel,
  );

const round = (v: number) => Math.round(v * 20) / 20; // 0.05 grid
export const actions = {
  setA: (a: number) => emit({ a: round(a) }),
  setR: (r: number) => emit({ r: round(r) }),
  setX: (x: number) => emit({ x: round(x) }),
  setK: (k: number) => emit({ k: round(k) }),
  setOp: (op: Op) => emit({ op }),
  /** apply +k, -k, *k or /k to the statement; the k slider is the operand */
  apply(kind: OpKind): boolean {
    try {
      const before = snap();
      const result = applyOp(before, kind, m.k);
      emit({ ...result.state, history: [...m.history, before].slice(-50), last: { id: ++opId, kind, k: m.k, before, result } });
      return true;
    } catch {
      return false; // k = 0 for * and /
    }
  },
  undo() {
    const h = m.history;
    if (!h.length) return;
    emit({ ...h[h.length - 1], history: h.slice(0, -1), last: null });
  },
  reset: () => emit({ ...DEFAULT, history: [], last: null }),
};
