import type { ComponentType } from 'react';
import { BalanceTab } from './BalanceTab';
import { NumberLineTab } from './NumberLineTab';

export interface TabDef {
  id: string;
  title: string;
  blurb: string;
  Comp?: ComponentType;
}

/** One entry per design. Tabs without `Comp` are queued and show a placeholder. */
export const TABS: TabDef[] = [
  { id: 'line', title: '1 · Number line', blurb: '3Blue1Brown-style dark vector number line', Comp: NumberLineTab },
  { id: 'balance', title: '2 · Balance scale', blurb: 'Mechanical balance with spring physics', Comp: BalanceTab },
  { id: 'desmos', title: '3 · Dual view', blurb: 'Light Desmos layout: V-graph + synced number line' },
  { id: 'scope', title: '4 · Oscilloscope', blurb: 'CRT comparator and rectifier' },
  { id: 'swiss', title: '5 · Swiss', blurb: 'Editorial grid with calipers' },
  { id: 'pillars', title: '6 · 3D pillars', blurb: 'Three.js distance pillars' },
  { id: 'stepper', title: '7 · Stepper', blurb: 'Algebraic step engine with sign-flip alerts' },
  { id: 'lens', title: '8 · Microscope', blurb: 'Zoomable number line with ε-lens' },
  { id: 'nodes', title: '9 · Node pipeline', blurb: 'Draggable math DAG' },
  { id: 'game', title: '10 · Puzzle', blurb: 'Target-zone levels and free-play' },
];
