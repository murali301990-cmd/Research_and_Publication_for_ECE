// Engine B: native React/Canvas simulation modules, registered per topic.
import { EQ_DEFAULTS, EqualitiesSim, type EqParams } from "./equalities-sim";
import type { SimDef } from "./types";

const equalities: SimDef<EqParams> = {
  id: "1.2",
  key: "1.2",
  title: "1.2 Equalities, Inequalities, Arithmetic Operations & Absolute Value",
  description: "Sliders a, r, x, k · relation = < ≤ > ≥ · + − × ÷ on both sides with the negative-multiplication sign flip · |x − a| as distance.",
  defaults: EQ_DEFAULTS,
  Component: EqualitiesSim,
};

export const SIMS = [equalities] as unknown as SimDef[];
export const findSim = (id: string | null) => SIMS.find((s) => s.id === id) ?? null;
