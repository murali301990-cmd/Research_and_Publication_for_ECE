const LAB = {
  ch: 107, no: 104, title: '104. Synchronous Rectifier (SR) Self-Driven Gate Circuit', file: 'synchronous_rectifier_self_driven_gate_lab', cat: 'Rectification & Resonant Power Stages',
  key: 'V_GS = V_GW − V_F, P_SR = I²·R_DS(on)',
  P0: { Vin: 48, D: 0.45, IL: 10, Vg: 10, Rg: 4.7, Rds: 2.4 }, K: { fs: 150e3, n: 0.5, L: 10e-6, C: 470e-6, Llk: 25e-9, Ciss: 4e-9, Coss: 1e-9, VZ: 12, Vsd: 0.75, Vth: 2.2 },
  ckt(p) {
    const K = this.K, c = Ckt(), T = 1 / K.fs, Vs = p.Vin * K.n, tr = 30e-9, tg = p.D * T, f = t => { const x = ((t % T) + T) % T, e = a => Math.min(1, Math.max(0, (x - a) / tr)); return Vs * (e(0) - 2 * e(tg) + (2 * tg < T - 2 * tr ? e(2 * tg) : e(T - tr) * 1)); };
    c.V('T1', 'sa', 'B', t => f(t)); c.R('__Rw', 'sa', 'sb', 0.02); c.L('__Llk', 'sb', 'A', K.Llk, 0); c.R('__Rd', 'sb', 'A', 30); c.per(T, [0, tr / T, p.D, p.D + tr / T, 2 * p.D % 1, (2 * p.D + tr / T) % 1, 1 - tr / T]);
    const m = { Vth: K.Vth, Ron: p.Rds * 1e-3, Vsd: K.Vsd, Isd: 10, Rb: 2e-3, Cgs: K.Ciss, Cds: K.Coss }; c.M('Q_SR1', 'B', 'g1', 0, m); c.M('Q_SR2', 'A', 'g2', 0, { ...m, vgs0: 0 });
    c.V('W_g', 'w1', 'w2', t => f(t) * p.Vg / Vs); c.R('R_g1', 'w1', 'g1', p.fault === 'open' ? 1e8 : p.Rg); c.R('R_g2', 'w2', 'g2', p.Rg); const z = { Vf: 0.7, If: 0.01, BV: K.VZ, Ibv: 5e-3, bn: 0.08, Rs: 0.5 };
    c.D('D_z1', 0, 'g1', z); if (p.fault === 'short') c.R('D_z2', 0, 'g2', 0.05); else c.D('D_z2', 0, 'g2', z); c.R('R_gs1', 'g1', 0, 10e3); c.R('R_gs2', 'g2', 0, 10e3);
    const Vo = Vs * p.D, dI = Vo * (1 - p.D) * T / K.L; c.L('L_out', 'A', 'o', K.L, p.IL - dI / 2); c.C('C_out', 'o', 0, K.C, Vo); c.I('I_load', 'o', 0, p.IL); return c;
  },
  sim(p) {
    const K = this.K, T = 1 / K.fs, r = this.ckt(p).run(3 * T, { t0: -2 * T, tol: 0.03, hmax: T / 60, ev: 1e-9 }), a = { vs: r.v('sa', 'B'), g1: r.v('g1'), g2: r.v('g2'), d1: r.v('B'), i1: WV.map(r.n, () => 0), vo: r.v('o'), iL: r.i('L_out') };
    const lk = r.i('__Llk'), rd = r.i('__Rd'); a.i1 = WV.map(r.n, k => lk[k] + rd[k]); a.i2 = WV.map(r.n, k => a.iL[k] - a.i1[k]); a.ig1 = r.i('R_g1'); a.ig2 = r.i('R_g2');
    const A = r.v('A'), p1 = WV.map(r.n, k => -a.d1[k] * a.i1[k]), p2 = WV.map(r.n, k => -A[k] * a.i2[k]), iz = r.i('D_z1'), pz = WV.map(r.n, k => iz[k] < 0 ? -iz[k] * a.g1[k] : 0), w = q => WV.avg(r.t, q, T, 3 * T), cond = (v, i) => { let s = 0; for (let k = 1; k < r.n; k++) if (r.t[k] > T && i[k] > 0.3 * p.IL && v[k] < -0.4) s += r.t[k] - r.t[k - 1]; return s / (2 * T); };
    const ev = []; for (let k = 0; k < 3; k++) ev.push([k * T, 'FORWARD', 'ch4'], [(k + p.D) * T, 'RESET', 'ch2'], ...(p.D < 0.49 ? [[(k + 2 * p.D) * T, 'ZERO', 'ref']] : []));
    return { t: r.t, a, ev, T, Vs: p.Vin * K.n, Vo: w(a.vo), P1: w(p1), P2: w(p2), Pz: w(pz), bd: cond(a.d1, a.i1) + cond(A, a.i2), Vg: WV.ext(r.t, a.g1, T, 3 * T)[1], Vg2: WV.ext(r.t, a.g2, T, 3 * T)[1], Vlo: WV.at(r.t, a.g2, T * (1 + p.D * 0.9)), Vsh: WV.at(r.t, a.g2, T * (1 + p.D * 2 + (1 - 2 * p.D) * 0.8)), Vpk: WV.ext(r.t, a.d1, T, 3 * T)[1], vds: WV.at(r.t, a.d1, T * (1 + p.D * 0.6)), i1: WV.at(r.t, a.i1, T * (1 + p.D * 0.6)) };
  },
  win: [['full', '20 µs', s => [0, 3 * s.T]], ['edge', 'EDGE ns', s => [s.T - 0.1e-6, s.T + 0.3e-6, s.T]], ['zero', 'ZERO µs', (s, p) => [s.T * (1 + 2 * p.D) - 0.3e-6, s.T * 2 + 0.1e-6, s.T * (1 + 2 * p.D)]]],
  probes: ['vs', 'g1', 'd1', 'i1'],
  sig: {
    vs: { tp: 1, name: 'V_SEC', path: 'Winding A → B', at: [240, 50], u: 'V', desc: 'transformer secondary' }, g1: { tp: 2, name: 'V_GS1', path: 'Q_SR1 gate → RTN', at: [148, 200], u: 'V', rng: [-2, 16], ref: () => [12, 'Zener 12 V'], desc: 'forward SR gate', net: 'g1' },
    d1: { tp: 3, name: 'V_DS1', path: 'Winding B → RTN', at: [110, 142], u: 'V', off: [-1, 0], desc: 'forward SR drain', net: 'B' }, i1: { tp: 4, name: 'I_SR1', path: 'RTN → winding B', at: [110, 256], u: 'A', off: [-1, 0], desc: 'forward SR current' },
    g2: { tp: 5, name: 'V_GS2', path: 'Q_SR2 gate → RTN', at: [452, 200], u: 'V', rng: [-2, 16], desc: 'freewheel SR gate', net: 'g2' }, i2: { tp: 6, name: 'I_SR2', path: 'RTN → winding A', at: [490, 256], u: 'A', off: [1, 0], desc: 'freewheel SR current' },
    iL: { tp: 7, name: 'I_L', path: 'L_out → output', at: [575, 50], u: 'A', desc: 'inductor current', net: 'o' }, vo: { tp: 8, name: 'V_OUT', path: 'Output → RTN', at: [645, 50], u: 'V', desc: 'output rail', net: 'o' }
  },
  br: {
    i1: { c: 'ch4', tag: 'I_SR1', path: 'RTN→Q_SR1→B', side: -1, pts: '300,300 110,300 110,120 164,120 164,90' }, i2: { c: 'ch3', tag: 'I_SR2', path: 'RTN→Q_SR2→A', pts: '300,300 490,300 490,50' }, iL: { c: 'ch1', tag: 'I_L', path: 'A→L_out→load', dy: 24, side: -1, pts: '490,50 685,50 685,300' },
    ig1: { c: 'ch2', tag: 'I_G1', path: 'W_g→R_g1→gate', dy: 24, min: 2e-3, pts: '262,200 136,200' }, ig2: { c: 'por', tag: 'I_G2', path: 'W_g→R_g2→gate', dy: 24, min: 2e-3, pts: '338,200 464,200' }
  },
  nb: [[300, 34, 60, 'ch1', 'vs'], [205, 178, 56, 'ch2', 'g1'], [396, 178, 56, 'por', 'g2'], [640, 78, 60, 'ch1', 'vo']],
  on: { Q_SR1: g => g('g1') > 3.5, Q_SR2: g => g('g2') > 3.5 },
  sl: [['Vin', 'V_IN (primary bus)', 36, 60, 1, 'V'], ['D', 'Duty cycle D', 0.25, 0.5, 0.01, v => (v * 100).toFixed(0) + ' %'], ['IL', 'I_OUT', 2, 20, 0.5, 'A'], ['Vg', 'Gate winding V_GW (peak)', 5, 24, 0.5, 'V'], ['Rg', 'R_g1 = R_g2', 1, 22, 0.1, 'Ω'], ['Rds', 'R_DS(on) per SR', 1, 10, 0.1, v => v.toFixed(1) + ' mΩ']],
  pre: [['nominal', 'Nominal', {}], ['full', 'D = 50 %', { D: 0.5 }, 'No zero-voltage interval'], ['img', '24 V Gate Drive', { D: 0.5, Vg: 24 }, 'Gate fed with the full 24 V, as in the image'], ['low', 'Low Drive 6 V', { Vg: 6 }], ['gap', 'Low Duty 30 %', { D: 0.3 }]],
  flt: [['open', 'Open', 'R_g1 breaks: Q_SR1 gets no gate drive'], ['short', 'Short', 'D_z2 shorts: Q_SR2 gate held at 0 V']],
  vals: p => ({ vW: '±' + p.Vg + ' V' }),
  out(s, p) {
    const P = s.P1 + s.P2, sch = 0.55 * p.IL, vg = Math.min(s.Vg, s.Vg2), fl = p.fault !== 'normal';
    return { kpi: [['ch1', 'V_OUT', FU(s.Vo, 'V'), 'D × V_SEC'], ['ch4', 'SR LOSS', FU(P, 'W'), 'Schottky ' + sch.toFixed(1) + ' W'], ['ch2', 'GATE ON-LEVEL', FU(vg, 'V'), 'weaker of the two'], ['ch3', 'V_DS PEAK', FU(s.Vpk, 'V'), 'leakage spike']],
      chk: [[vg >= 8 ? 'ok' : vg >= 4.5 ? 'wn' : 'no', `Gate ${vg.toFixed(1)} V ${vg >= 8 ? 'full on' : 'weak'}`], [s.Vpk < 72 ? 'ok' : 'no', `V_DS ${s.Vpk.toFixed(0)} V, 80 V part`], [s.Pz < 0.35 ? 'ok' : 'no', `Zener ${FU(s.Pz, 'W')}`], [P < 0.3 * sch ? 'ok' : P < sch * 0.7 ? 'wn' : 'no', `Loss ${(P / sch * 100).toFixed(0)} % of Schottky`], [s.bd < 0.03 ? 'ok' : s.bd < 0.2 ? 'wn' : 'no', `Diode time ${(s.bd * 100).toFixed(0)} %`], [fl ? 'no' : 'ok', fl ? 'One SR runs as a diode' : 'Both SRs switch']] };
  },
  state(t, g, s, p) {
    const T = s.T, x = ((t % T) + T) % T / T, on1 = g('g1') > 3.5, on2 = g('g2') > 3.5, i1 = g('i1'), i2 = g('i2');
    if (x < p.D) return i1 > 0.5 && !on1 ? ['bad', 'PHASE 1 · FORWARD', 'DIODE MODE', `Q_SR1 has no gate drive. ${FU(i1, 'A')} flows in its body diode at ${FU(-g('d1'), 'V')}.`] : i2 > 1 && i1 < p.IL ? ['ref', 'COMMUTATION', 'HANDOVER', `Load current moves from Q_SR2 to Q_SR1. V_GS1 is ${FU(g('g1'), 'V')}.`] : ['ch4', 'PHASE 1 · FORWARD', 'POWER TRANSFER', `Q_SR1 carries ${FU(i1, 'A')} and drops only ${FU(Math.abs(g('d1')), 'V')}.`];
    if (x < 2 * p.D || p.D >= 0.49) return !on2 && i2 > 0.5 ? ['bad', 'PHASE 2 · FREEWHEEL', 'DIODE MODE', `Q_SR2 is off (V_GS2 ${FU(g('g2'), 'V')}), so its body diode carries ${FU(i2, 'A')}.`] : ['ch3', 'PHASE 2 · FREEWHEEL', 'FREEWHEELING', `The core resets, the winding reverses and Q_SR2 carries ${FU(i2, 'A')}.`];
    return ['ref', 'PHASE 3 · ZERO VOLTAGE', g('g2') > 2.7 ? 'GATES SHARE' : 'WEAK GATES', g('g2') > 2.7 ? `Winding at 0 V: both gates share charge at ${FU(g('g2'), 'V')} and stay partly on.` : `Winding at 0 V: V_GS2 is only ${FU(g('g2'), 'V')}. The conduction loss rises.`];
  },
  more: (s, p, g) => ({ 'SR loss (Q_SR1 + Q_SR2)': FU(s.P1 + s.P2, 'W'), 'Schottky loss (0.55 V)': FU(0.55 * p.IL, 'W'), 'Zener loss (each)': FU(s.Pz, 'W'), 'Body-diode time': (s.bd * 100).toFixed(1) + ' %' }),
  eqs(s, p) {
    const K = this.K, T = s.T, Vs = s.Vs, tz = Math.max(0, 1 - 2 * p.D), Rs = p.Rds * 1e-3, ripple = Vs * p.D * (1 - p.D) * T / K.L;
    return [['V_{SEC} = V_{IN}\\frac{N_s}{N_p},\\quad V_{OUT} = D\\,V_{SEC}', `\\Rightarrow ${p.Vin} \\times \\tfrac{1}{2} = ${TX(Vs, 'V')},\\quad ${p.D.toFixed(2)} \\times ${Vs.toFixed(1)} = ${TX(p.D * Vs, 'V')}`],
      ['V_{GS(on)} = V_{GW} - V_{F(Z)} \\le V_Z', `\\Rightarrow ${p.Vg.toFixed(1)} - 0.7 = ${TX(p.Vg - 0.7, 'V')}\\;(\\text{measured } ${TX(s.Vg, 'V')})`], ['V_{GS(zero)} = \\tfrac{1}{2}\\left(V_{GS(on)} + V_{GS(off)}\\right)', p.D < 0.49 ? `\\Rightarrow \\tfrac{1}{2}(${s.Vg.toFixed(2)} ${s.Vlo < 0 ? '-' : '+'} ${Math.abs(s.Vlo).toFixed(2)}) = ${TX((s.Vg + s.Vlo) / 2, 'V')}` : '\\Rightarrow \\text{no zero interval at this duty cycle}'], ['P_{SR} = I_{OUT}^2 R_{DS(on)}', `\\Rightarrow ${p.IL.toFixed(1)}^2 \\times ${p.Rds.toFixed(1)}\\,\\text{m}\\Omega = ${TX(p.IL * p.IL * Rs, 'W')}`],
      ['P_{Schottky} = V_F I_{OUT}', `\\Rightarrow 0.55 \\times ${p.IL.toFixed(1)} = ${TX(0.55 * p.IL, 'W')}`], ['t_{zero} = (1-2D)\\,T_s', `\\Rightarrow (1-${(2 * p.D).toFixed(2)}) \\times ${(T * 1e6).toFixed(2)}\\,\\mu\\text{s} = ${TX(tz * T, 's')}`],
      ['P_Z = \\frac{V_{GW}-V_Z-V_F}{2R_g}\\,V_Z\\,D', p.Vg > 12.7 ? `\\Rightarrow \\frac{${p.Vg.toFixed(1)}-12-0.7}{${(2 * p.Rg).toFixed(1)}} \\times 12 \\times ${p.D.toFixed(2)} = ${TX((p.Vg - 12.7) / (2 * p.Rg) * 12 * p.D, 'W')}` : '\\Rightarrow V_{GW} < V_Z + V_F:\\; \\text{the Zener stays off}'],
      ['\\Delta I_L = \\frac{V_{OUT}(1-D)T_s}{L_{out}}', `\\Rightarrow \\frac{${(Vs * p.D).toFixed(1)} \\times ${(1 - p.D).toFixed(2)} \\times ${(T * 1e6).toFixed(2)}}{10} = ${TX(ripple, 'A')}`]];
  },
  steps: (s, p) => [
    '• Interview (Core Purpose): A Schottky rectifier wastes V_F × I. A MOSFET channel drops only I × R_DS(on). Self-driven means the transformer itself makes the gate signals, so no controller IC is needed.',
    `• Interview (Component Sizing & Trade-Offs): Pick the gate winding so that V_GS sits between about 8 V and the Zener level. Here it gives ${s.Vg.toFixed(1)} V. The Zeners should only catch spikes. With 24 V on the gate winding and 4.7 Ω resistors, each Zener would burn more than 6 W.`,
    `• Interview (Zero-Voltage Interval): With a two-switch forward, the core resets in a time D·T_s. For the rest of the period the winding sits at 0 V and the two gate capacitances share their charge, so both gates settle near ${((s.Vg + s.Vlo) / 2).toFixed(1)} V. That must stay above the threshold, or the body diodes conduct. Gates wired straight to the power winding fall to 0 V here instead.`,
    '• Interview (Waveform & Probe Diagnostics): V_DS near −25 mV during conduction means the channel is on. A step to −0.7 V means only the body diode conducts. A current spike at each edge shows both SRs overlapping: speed up the gate turn-off.',
    '• Interview (Light Load): These gates follow the winding, not the current. If the inductor current reverses at light load, the SR stays on and carries it backwards. Use a V_DS-sensing controller when the converter must run in DCM.',
    `• Interview (PCB Layout & Component Selection): The leakage spike reaches ${s.Vpk.toFixed(0)} V here, so use an 80 V part, or add an RC snubber before choosing 40 V parts. Return each gate loop to its own source pin, not to the power ground. Keep the winding, Q_SR1 and Q_SR2 loop short, because its leakage inductance sets the commutation time and the V_DS spike.`,
    '• Related Topologies: 105. Synchronous Rectifier Smart Controller + V_DS Sense, two-switch forward, active-clamp forward.', '• Related Concepts: Core reset and volt-second balance, body-diode conduction, common-source inductance.'
  ],
  verify(s, p) { const Rs = p.Rds * 1e-3; return [['V_OUT = D Vs', p.D * s.Vs, s.Vo, 0.02], ['V_GS on', p.Vg > 12.7 ? 12 + (p.Vg - 12.7) / (2 * p.Rg + 1) * 0.5 : p.Vg - 0.7, s.Vg, 0.05], ['V_DS on = I R', -s.i1 * Rs * (10 - 2.2) / (s.Vg - 2.2), s.vds, 0.08], ...(p.D === 0.5 ? [['SR loss vs I2R', p.IL ** 2 * Rs, s.P1 + s.P2, 0.9]] : [['shared gate level', (s.Vg + s.Vlo) / 2, s.Vsh, 0.06]])]; }
};
//@@SCH
h.box('PRI', -14, 38, 104, 64, ['2-switch', 'forward', ['48 V', 'vl', '$Vin'], '150 kHz'], { tip: 'Primary side|Two-switch forward stage. It applies +V_IN and then −V_IN to the core, so the core resets by itself while D stays at or below 50 %.' });
h.T('T1', 150, 50, '2 : 1', { lp: 't', }); h.w('90,50 136,50', '90,90 136,90', '164,90 164,120 110,120 110,178', '164,50 490,50 490,178');
h.t(176, 66, 'A'); h.t(176, 98, 'B');
h.NM('Q_SR1', 110, 200, '2.4 mΩ', { fx: 1, k: 'Rds', w: '10.0 mΩ', tip: 'Q_SR1 — forward rectifier|Its gate is high while winding end A is positive. Current flows from source to drain, so V_DS is slightly negative.' });
h.NM('Q_SR2', 490, 200, '2.4 mΩ', { k: 'Rds', w: '10.0 mΩ', tip: 'Q_SR2 — freewheel rectifier|Its gate is high while the winding is reversed during core reset.' });
h.w('110,222 110,300', '490,222 490,300', '110,300 685,300', '136,200 195,200', '405,200 464,200');
h.Z('D_z1', 160, 300, 160, 200, '12 V', { lp: 'l', dx: 4, at: 38, tip: 'D_z1 — gate clamp|Limits V_GS to about 12 V when the winding spikes. In the forward direction it gives the gate current its return path.' }); h.R('R_gs1', 190, 200, 190, 300, '10 kΩ', { at: 62 });
h.R('R_g1', 195, 200, 262, 200, '4.7 Ω', { lp: 'b', k: 'Rg' }); h.L('W_g', 262, 200, 338, 200, '±10 V', { id: 'vW', w: '±24.5 V', tip: 'W_g — gate winding|A separate low-voltage winding on T1. Its two ends drive the two gates in opposite phase.' }); h.R('R_g2', 338, 200, 405, 200, '4.7 Ω', { lp: 'b', k: 'Rg' });
h.R('R_gs2', 410, 200, 410, 300, '10 kΩ', { lp: 'l', at: 62 }); h.Z('D_z2', 440, 300, 440, 200, '12 V', { lp: 'r', dx: -4, at: 38 });
h.L('L_out', 490, 50, 562, 50, '10 µH', { lp: 't' }); h.w('562,50 685,50'); h.C('C_out', 600, 50, 600, 300, '470 µF', { at: 200 }); h.I('I_load', 685, 50, 685, 300, '10 A', { lp: 'l', k: 'IL', at: 170, nm: 'Load' });
h.g(300, 300, 'RTN', { t: 'Output RTN' });
