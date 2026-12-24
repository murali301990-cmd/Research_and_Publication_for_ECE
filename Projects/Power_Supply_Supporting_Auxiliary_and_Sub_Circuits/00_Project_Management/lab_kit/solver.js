/* Circuit solver: modified nodal analysis, TR-BDF2, adaptive step, Newton with junction limiting. SI units throughout. */
function Ckt(temp = 25) {
  const idx = { '0': -1 }, names = [], E = [], by = {}, evs = [], bps = [], nxt = [], VT = 8.617e-5 * (temp + 273.15); let nb = 0, st = {};
  const nd = s => { s = String(s); if (!(s in idx)) { idx[s] = names.length; names.push(s); } return idx[s]; };
  const add = (k, name, nodes, o = {}, branch) => { if (by[name]) throw new Error('duplicate element ' + name); const e = { k, name, n: nodes.map(nd), ...o }; if (branch) e.j = nb++; E.push(e); return by[name] = e; };
  const fn = f => typeof f === 'function' ? f : () => f;
  const c = {
    s: st, VT,
    R: (n, a, b, r) => add('R', n, [a, b], { g: 1 / r }),
    C: (n, a, b, v, v0 = 0) => add('C', n, [a, b], { v, v0 }),
    L: (n, a, b, v, i0 = 0) => add('L', n, [a, b], { v, i0 }, 1),
    K: (p, q, k) => add('K', '_K' + p + q, [], { p, q, m: k * Math.sqrt(by[p].v * by[q].v) }),
    V: (n, a, b, f) => add('V', n, [a, b], { f: fn(f) }, 1),
    I: (n, a, b, f) => add('I', n, [a, b], { f: fn(f) }),                              // current flows a -> b inside the source
    D: (n, a, k, o = {}) => {                                                          // Vf at If, series Rs, breakdown BV at Ibv
      const nv = (o.n || 1.6) * VT, If = o.If || 1e-3, Vf = Math.max(0.02, (o.Vf ?? 0.6) - If * (o.Rs || 0)), m = o.Rs ? '_' + n : k;
      add('D', n, [a, m], { nv, is: If / Math.expm1(Vf / nv), bv: o.BV || 0, bn: o.bn || 0.05, ib: o.Ibv || 1e-3, v: 0 }); if (o.Rs) c.R('_rs' + n, m, k, o.Rs); if (o.Cj) c.C('_cj' + n, a, k, o.Cj, o.v0 || 0);
    },
    S: (n, a, b, f, on = 1e-3, off = 1e7) => add('S', n, [a, b], { f, g1: 1 / on, g0: 1 / off, on: false }),   // f(t, state) true = closed
    M: (n, d, g, s, o = {}) => {                                                       // MOSFET: Vth, Ron at Vgs = Vd (10 V), p = P-channel
      const vth = o.Vth ?? 3; add('M', n, [d, g, s], { p: o.p ? -1 : 1, vth, kk: o.k || 1 / ((o.Ron || 0.01) * ((o.Vd || 10) - vth)), lam: o.lam ?? 0.005, w: [0, 0] });
      if (o.body !== false) c.D('_b' + n, ...(o.p ? [d, s] : [s, d]), { Vf: o.Vsd || 0.75, If: o.Isd || 1, n: 1.4, Rs: o.Rb || 0 });
      if (o.Cgs) c.C('_cgs' + n, g, s, o.Cgs, o.vgs0); if (o.Cgd) c.C('_cgd' + n, g, d, o.Cgd, o.vgd0); if (o.Cds) c.C('_cds' + n, d, s, o.Cds, o.vds0);
    },
    Q: (n, cc, b, e, o = {}) => add('Q', n, [cc, b, e], { p: o.p ? -1 : 1, is: 1e-3 / Math.exp(((o.Vbe || 0.68) - 0.002 * (temp - 25)) / VT), bf: o.BF || 150, br: o.BR || 4, kf: o.IKF || 0.2, v1: 0, v2: 0 }),
    A: (n, out, p, m, o = {}) => add('A', n, [out, p, m], { w: 2 * Math.PI * (o.GBW || 1e6), A0: o.A0 || 1e5, sr: o.SR || 1e6, hi: o.hi ?? 15, lo: o.lo ?? 0, ro: o.Ro || 50, u0: o.u0 || 0, os: o.os || 0 }, 1),   // op amp
    X: (n, out, p, m, o = {}) => add('X', n, [out, p, m], { hi: o.hi ?? 5, lo: o.lo ?? 0, ro: o.Ro || 100, td: o.td || 1e-8, wd: o.w || 1e-3, u0: o.u0 ?? (o.lo ?? 0) }, 1),                                        // comparator
    B: (n, a, b, ctl, f) => add('B', n, [a, b, ...ctl], { f }, 1),                     // voltage source f([v], t, state)
    G: (n, a, b, ctl, f) => add('G', n, [a, b, ...ctl], { f }),                        // current source a -> b, f([v], t, state)
    N: (n, a, b, p, q, r) => add('N', n, [a, b, p, q], { r }, 1),                      // ideal transformer v(ab) = r v(pq)
    ev: f => { evs.push(f); }, bp: (...a) => { bps.push(...a); }, next: f => { nxt.push(f); },
    per: (T, ph) => { nxt.push(t => Math.min(...ph.map(q => (Math.floor(t / T - q + 1e-7) + 1 + q) * T))); },
    list: () => E.filter(e => e.k !== 'K').map(e => ({ k: e.k, name: e.name, n: e.n.map(i => i < 0 ? '0' : names[i]) })),
    run
  };
  const lx = x => x < 40 ? Math.exp(x) : Math.exp(40) * (1 + x - 40);
  const dx = x => x < 40 ? Math.exp(x) : Math.exp(40);
  const pn = (v, o, nv, is) => { const vc = nv * Math.log(nv / (1.414 * is)); if (v > vc && Math.abs(v - o) > 2 * nv) { if (o > 0) { const a = 1 + (v - o) / nv; return a > 0 ? o + nv * Math.log(a) : vc; } return nv * Math.log(v / nv); } return v; };
  function run(tEnd, o = {}) {
    const nn = names.length, n = nn + nb, M = new Float64Array(n * n), G0 = new Float64Array(n * n), J = new Float64Array(n * n), F = new Float64Array(n), dyn = new Uint8Array(n), Q0 = new Float64Array(n), S = E.filter(e => e.k === 'S');
    const t0 = o.t0 || 0, T = tEnd - t0, hmax = o.hmax || T / 400, hmin = o.hmin || T * 1e-9, evT = o.ev || T * 1e-7, tol = o.tol || 0.02, NL = E.some(e => 'DMQAXBG'.includes(e.k));
    const at = (A, i, j, g) => { if (i >= 0 && j >= 0) A[i * n + j] += g; }, two = (A, i, j, g) => { at(A, i, i, g); at(A, j, j, g); at(A, i, j, -g); at(A, j, i, -g); };
    for (let i = 0; i < nn; i++) G0[i * n + i] += 1e-12;
    for (const e of E) {
      const [a, b, p, q] = e.n, r = nn + e.j;
      if (e.k === 'R') two(G0, a, b, e.g); else if (e.k === 'C') { two(M, a, b, e.v); if (a >= 0) Q0[a] += e.v * e.v0; if (b >= 0) Q0[b] -= e.v * e.v0; }
      else if (e.k === 'K') { const x = nn + by[e.p].j, y = nn + by[e.q].j; at(M, x, y, -e.m); at(M, y, x, -e.m); Q0[x] -= e.m * by[e.q].i0; Q0[y] -= e.m * by[e.p].i0; }
      if ('LVBN'.includes(e.k)) { at(G0, a, r, 1); at(G0, b, r, -1); at(G0, r, a, 1); at(G0, r, b, -1); }
      if (e.k === 'L') { at(M, r, r, -e.v); Q0[r] -= e.v * e.i0; }
      if (e.k === 'N') { at(G0, p, r, -e.r); at(G0, q, r, e.r); at(G0, r, p, -e.r); at(G0, r, q, e.r); }
      if (e.k === 'A' || e.k === 'X') { at(M, r, r, 1); Q0[r] = e.u0; }
    }
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) if (M[i * n + j]) dyn[i] = 1;
    const hot = []; for (let i = 0; i < n * n; i++) if (G0[i]) hot.push(i); const mnz = []; for (let i = 0; i < n * n; i++) if (M[i]) mnz.push(i);
    const Mx = (x, k, out) => { for (const q of mnz) out[(q / n) | 0] += k * M[q] * x[q % n]; };
    let limd = false;
    /* residual f(x, t) into F and Jacobian df/dx into J */
    const load = (x, t, lim) => {
      J.set(G0); F.fill(0); for (const q of hot) F[(q / n) | 0] += G0[q] * x[q % n]; limd = false;
      const V = i => i < 0 ? 0 : x[i], inj = (a, b, i) => { if (a >= 0) F[a] += i; if (b >= 0) F[b] -= i; };
      for (const e of E) {
        const [a, b, d] = e.n, r = nn + e.j;
        switch (e.k) {
          case 'V': F[r] -= e.f(t, st); break;
          case 'I': inj(a, b, e.f(t, st)); break;
          case 'S': { const g = e.on ? e.g1 : e.g0; two(J, a, b, g); inj(a, b, g * (V(a) - V(b))); break; }
          case 'D': {
            const vr = V(a) - V(b); let v = vr; if (lim) { v = pn(v, e.v, e.nv, e.is); if (e.bv) { const w = pn(-v - e.bv, -e.v - e.bv, e.bn, e.ib); v = v < -e.bv / 2 ? -w - e.bv : v; } if (Math.abs(v - vr) > 1e-6 + 1e-3 * e.nv) limd = true; } e.v = v;
            let i = e.is * (lx(v / e.nv) - 1), g = e.is * dx(v / e.nv) / e.nv + 1e-12; if (e.bv) { const u = (-v - e.bv) / e.bn, z = e.ib * lx(u); i -= z; g += e.ib * dx(u) / e.bn; }
            two(J, a, b, g); inj(a, b, i + g * (vr - v)); break;
          }
          case 'M': {
            const p = e.p; let D = a, Sx = d, vd = p * (V(a) - V(d)); if (vd < 0) { D = d; Sx = a; vd = -vd; } const u = (p * (V(b) - V(Sx)) - e.vth) / 0.04, ov = u > 30 ? u * 0.04 : 0.04 * Math.log1p(Math.exp(u)), dv = u > 30 ? 1 : 1 / (1 + Math.exp(-u)), l = 1 + e.lam * vd;
            const tri = vd < ov, q = tri ? ov * vd - vd * vd / 2 : ov * ov / 2, i = e.kk * q * l, gm = e.kk * (tri ? vd : ov) * l * dv, gd = e.kk * ((tri ? ov - vd : 0) * l + q * e.lam) + 1e-12;
            inj(D, Sx, p * i); at(J, D, b, gm); at(J, D, Sx, -gm - gd); at(J, D, D, gd); at(J, Sx, b, -gm); at(J, Sx, Sx, gm + gd); at(J, Sx, D, -gd); e.i = D === a ? p * i : -p * i; break;
          }
          case 'Q': {
            const p = e.p, r1 = p * (V(b) - V(d)), r2 = p * (V(b) - V(a)); let v1 = r1, v2 = r2; if (lim) { v1 = pn(r1, e.v1, VT, e.is); v2 = pn(r2, e.v2, VT, e.is); if (Math.abs(v1 - r1) + Math.abs(v2 - r2) > 3e-5) limd = true; } e.v1 = v1; e.v2 = v2;
            const f = e.is * (lx(v1 / VT) - 1), gf = e.is * dx(v1 / VT) / VT + 1e-12, R = e.is * (lx(v2 / VT) - 1), gr = e.is * dx(v2 / VT) / VT + 1e-12, sq = Math.sqrt(1 + 4 * Math.max(0, f) / e.kf), qb = (1 + sq) / 2, dq = gf / (e.kf * sq);
            const ic = (f - R) / qb - R / e.br, g1 = gf / qb - (f - R) / (qb * qb) * dq, g2 = -gr / qb - gr / e.br, ib = f / e.bf + R / e.br, h1 = gf / e.bf, h2 = gr / e.br, I = p * (ic + g1 * (r1 - v1) + g2 * (r2 - v2)), B = p * (ib + h1 * (r1 - v1) + h2 * (r2 - v2));
            inj(a, d, I); inj(b, d, B); at(J, a, b, g1 + g2); at(J, a, d, -g1); at(J, a, a, -g2); at(J, b, b, h1 + h2); at(J, b, d, -h1); at(J, b, a, -h2); at(J, d, b, -g1 - g2 - h1 - h2); at(J, d, d, g1 + h1); at(J, d, a, g2 + h2); e.i = p * ic; e.ibb = p * ib; break;
          }
          case 'A': {
            const u = x[r], z = (V(b) - V(d) + e.os) * e.w / e.sr, th = Math.tanh(z), kk = 50 * e.sr / (e.hi - e.lo) + e.w, ex = u > e.hi ? u - e.hi : u < e.lo ? u - e.lo : 0, g = 1 / e.ro;
            F[r] += -e.sr * th + e.w / e.A0 * u + kk * ex; const s = e.w * (1 - th * th); at(J, r, b, -s); at(J, r, d, s); J[r * n + r] += e.w / e.A0 + (ex ? kk : 0); if (a >= 0) F[a] += (V(a) - u) * g; at(J, a, a, g); at(J, a, r, -g); break;
          }
          case 'X': { const u = x[r], th = Math.tanh((V(b) - V(d)) / e.wd), h = (e.hi - e.lo) / 2, g = 1 / e.ro; F[r] += (u - e.lo - h * (1 + th)) / e.td; const s = h * (1 - th * th) / e.wd / e.td; at(J, r, b, -s); at(J, r, d, s); J[r * n + r] += 1 / e.td; if (a >= 0) F[a] += (V(a) - u) * g; at(J, a, a, g); at(J, a, r, -g); break; }
          case 'B': case 'G': {
            const cn = e.n.slice(2), v = cn.map(V), y = e.f(v, t, st), sg = e.k === 'B'; if (sg) F[r] -= y; else inj(a, b, y); e.i = y;
            cn.forEach((q, m) => { if (q < 0) return; const w = v.slice(), dl = 1e-6 * (1 + Math.abs(v[m])); w[m] += dl; const g = (e.f(w, t, st) - y) / dl; if (sg) J[r * n + q] -= g; else { at(J, a, q, g); at(J, b, q, -g); } });
          }
        }
      }
    };
    const piv = new Int32Array(n), lu = y => {
      for (let k = 0; k < n; k++) {
        let p = k, m = Math.abs(J[k * n + k]); for (let i = k + 1; i < n; i++) { const v = Math.abs(J[i * n + k]); if (v > m) { m = v; p = i; } } if (!(m > 0)) return false;
        if (p !== k) { for (let j = k; j < n; j++) { const v = J[k * n + j]; J[k * n + j] = J[p * n + j]; J[p * n + j] = v; } const v = y[k]; y[k] = y[p]; y[p] = v; }
        const d = 1 / J[k * n + k]; for (let i = k + 1; i < n; i++) { const f = J[i * n + k] * d; if (!f) continue; for (let j = k + 1; j < n; j++) J[i * n + j] -= f * J[k * n + j]; y[i] -= f * y[k]; }
      }
      for (let i = n - 1; i >= 0; i--) { let v = y[i]; for (let j = i + 1; j < n; j++) v -= J[i * n + j] * y[j]; y[i] = v / J[i * n + i]; } return true;
    };
    /* solve al*M*x + rhs + f(x, t) = 0 */
    let mMax = 0; for (const v of M) if (Math.abs(v) > mMax) mMax = Math.abs(v); const newton = (x, al, rhs, t, mi = 60) => {
      const y = new Float64Array(n); let mv = 1; for (let i = 0; i < nn; i++) mv = Math.max(mv, Math.abs(x[i])); const itl = Math.max(o.itol || 1e-9, 1e-15 * al * mMax * mv);   // never below rounding noise
      for (let it = 0; it < mi; it++) {
        load(x, t, it > 0 || NL); for (const q of mnz) { J[q] += al * M[q]; F[(q / n) | 0] += al * M[q] * x[q % n]; } for (let i = 0; i < n; i++) y[i] = -(F[i] + rhs[i]);
        if (!lu(y)) return false; let ok = !limd, mx = 0; for (let i = 0; i < nn; i++) mx = Math.max(mx, Math.abs(y[i])); if (!isFinite(mx)) return false; const lim = o.vlim || 1e9, sc = mx > lim ? lim / mx : 1;
        for (let i = 0; i < n; i++) { const d = y[i] * sc; x[i] += d; if (Math.abs(d) > (i < nn ? 2e-6 + 1e-6 * Math.abs(x[i]) : itl + 1e-6 * Math.abs(x[i]))) ok = false; } if (!NL || (ok && sc === 1)) return true;
      }
      return false;
    };
    const ga = 2 - Math.SQRT2, a1 = (2 - ga) / (1 - ga), ag = -1 / (ga * (1 - ga)), an = (1 - ga) / ga, big = new Float64Array(n).fill(o.floor || 1e-3), rhs = new Float64Array(n);
    const stepTo = (xn, t, h, be) => {
      if (be) { const x = xn.slice(); rhs.fill(0); Mx(xn, -1 / h, rhs); return newton(x, 1 / h, rhs, t + h) ? x : null; }
      load(xn, t, false); const fn0 = F.slice(); rhs.fill(0); Mx(xn, -2 / (ga * h), rhs); for (let i = 0; i < n; i++) if (dyn[i]) rhs[i] += fn0[i]; const xg = xn.slice(); if (!newton(xg, 2 / (ga * h), rhs, t + ga * h)) return null;
      rhs.fill(0); Mx(xg, ag / h, rhs); Mx(xn, an / h, rhs); const x = xg.slice(); return newton(x, a1 / h, rhs, t + h) ? x : null;
    };
    const q = { x: null, v: s => s === '0' || s === 0 ? 0 : q.x[idx[s]], i: s => { const e = by[s]; return e.j != null ? q.x[nn + e.j] : e.k === 'R' ? e.g * (q.v0(e.n[0]) - q.v0(e.n[1])) : e.k === 'S' ? (e.on ? e.g1 : e.g0) * (q.v0(e.n[0]) - q.v0(e.n[1])) : e.k === 'D' ? e.is * (lx((q.v0(e.n[0]) - q.v0(e.n[1])) / e.nv) - 1) : e.i; }, v0: i => i < 0 ? 0 : q.x[i] };
    const Tt = [], Xx = [], Ss = {}, On = S.map(() => []), rec = (t, x) => { if (t < -1e-15) return; Tt.push(t); Xx.push(x); S.forEach((e, i) => On[i].push(e.on)); for (const k in st) if (typeof st[k] !== 'object') (Ss[k] ||= []).push(+st[k]); };
    const sw = t => { let ch = false; for (const e of S) { const v = !!e.f(t, st); if (v !== e.on) { e.on = v; ch = true; } } return ch; };
    const nextBp = t => { let b = tEnd; for (const v of bps) if (v > t + hmin * 0.5 && v < b) b = v; for (const f of nxt) { const v = f(t + hmin * 0.5); if (v > t + hmin * 0.5 && v < b) b = v; } return b; };
    if (t0 < 0) bps.push(0); let t = t0, x = new Float64Array(n), h = hmin * 10, be = 2, xp = null, hp = 0, steps = 0, rej = 0; if (o.init) o.init(st); sw(t + hmin);
    if (o.ic) for (const k in o.ic) if (k in idx && idx[k] >= 0) x[idx[k]] = o.ic[k];
    { const x0 = x.slice(); let ok = false; for (const m of [1, 10, 0.1, 100, 1e3, 0.01]) { rhs.fill(0); const h0 = (o.h0 || hmin) * m; for (let i = 0; i < n; i++) rhs[i] = -Q0[i] / h0; x.set(x0); if (ok = newton(x, 1 / h0, rhs, t, 400)) break; } if (!ok) throw new Error('no start point'); }
    rec(t, x); let nb1 = nextBp(t);
    while (t < tEnd - hmin && steps < (o.max || 60000)) {
      let hh = Math.min(h, hmax, nb1 - t); if (nb1 - t - hh < hmin) hh = nb1 - t; const hit = t + hh >= nb1 - hmin * 0.5;
      const y = stepTo(x, t, hh, be > 0);
      if (!y) { rej++; h = hh / 5; if (h < hmin * 1e-3) throw new Error('no convergence at t = ' + t); be = Math.max(be, 1); continue; }
      let err = 0; if (xp && !be) for (let i = 0; i < n; i++) { const p = x[i] + (x[i] - xp[i]) * hh / hp, d = Math.abs(y[i] - p) / Math.max(big[i], Math.abs(y[i])); if (d > err) err = d; } err /= tol;
      if (err > 5 && hh > Math.max(hmin * 20, evT * 0.25)) { rej++; h = hh * Math.max(0.2, 0.9 / Math.sqrt(err)); continue; }
      q.x = y; const s0 = { ...st }; let fired = false; for (const f of evs) if (f(t + hh, q, st)) fired = true;
      if (fired && hh > evT) { for (const k in st) delete st[k]; Object.assign(st, s0); rej++; h = Math.max(evT * 0.9, hh / 4); continue; }
      const tn = hit ? nb1 : t + hh; for (let i = 0; i < n; i++) if (Math.abs(y[i]) > big[i]) big[i] = Math.abs(y[i]);
      xp = x; hp = hh; x = y; t = tn; steps++; rec(t, x); const ch = sw(t + hmin * 0.6);
      if (hit) nb1 = nextBp(t);
      if (fired || ch || hit) { be = 2; xp = null; h = Math.max(hmin * 20, Math.min(hh, evT) * 0.5); if (fired) nb1 = nextBp(t); } else { if (be) be--; h = hh * Math.min(2, Math.max(0.3, 0.9 / Math.sqrt(Math.max(err, 0.05)))); if (be) h = hh * 2; }
    }
    const N = Tt.length, tm = Float64Array.from(Tt), col = i => { const a = new Float64Array(N); if (i >= 0) for (let k = 0; k < N; k++) a[k] = Xx[k][i]; return a; };
    const v = (a, b) => { const p = col(idx[String(a)] ?? (() => { throw new Error('no node ' + a); })()); if (b != null) { const q = col(idx[String(b)]); for (let k = 0; k < N; k++) p[k] -= q[k]; } return p; };
    const cur = name => {
      const e = by[name]; if (!e) throw new Error('no element ' + name); if (e.j != null && !'AX'.includes(e.k)) return col(nn + e.j); const a = col(e.n[0]), b = col(e.n[1]), y = new Float64Array(N), k3 = e.n.length > 2 ? col(e.n[2]) : null;
      if (e.k === 'A' || e.k === 'X') { const u = col(nn + e.j); for (let k = 0; k < N; k++) y[k] = (u[k] - a[k]) / e.ro; return y; }
      if (e.k === 'C') { for (let k = 1; k < N; k++) { const d = tm[k] - tm[k - 1]; y[k] = d > 0 ? e.v * (a[k] - b[k] - a[k - 1] + b[k - 1]) / d : y[k - 1]; } y[0] = y[1] || 0; return y; }
      const si = S.indexOf(e); for (let k = 0; k < N; k++) {
        const w = a[k] - b[k]; if (e.k === 'R') y[k] = w * e.g; else if (e.k === 'S') y[k] = w * (On[si][k] ? e.g1 : e.g0); else if (e.k === 'D') y[k] = e.is * (lx(w / e.nv) - 1) - (e.bv ? e.ib * lx((-w - e.bv) / e.bn) : 0);
        else if (e.k === 'I') y[k] = e.f(tm[k], st); else if (e.k === 'G') y[k] = e.f(e.n.slice(2).map(i => i < 0 ? 0 : Xx[k][i]), tm[k], Object.fromEntries(Object.entries(Ss).map(([p, r]) => [p, r[k]])));
        else if (e.k === 'M') { const p = e.p; let vd = p * (a[k] - k3[k]), vs = k3[k], sg = 1; if (vd < 0) { vd = -vd; vs = a[k]; sg = -1; } const u = (p * (b[k] - vs) - e.vth) / 0.04, ov = u > 30 ? u * 0.04 : 0.04 * Math.log1p(Math.exp(u)); y[k] = sg * p * e.kk * (vd < ov ? ov * vd - vd * vd / 2 : ov * ov / 2) * (1 + e.lam * vd); }
        else if (e.k === 'Q') { const f = e.is * (lx(e.p * (b[k] - k3[k]) / VT) - 1), R = e.is * (lx(e.p * (b[k] - a[k]) / VT) - 1); y[k] = e.p * ((f - R) / ((1 + Math.sqrt(1 + 4 * Math.max(0, f) / e.kf)) / 2) - R / e.br); }
      } return y;
    };
    return { t: tm, n: N, v, i: cur, s: k => Float64Array.from(Ss[k]), on: name => Float64Array.from(On[S.indexOf(by[name])], Number), steps, rej };
  }
  return c;
}
/* helpers for waveforms on a variable time grid */
const WV = {
  map: (n, f) => Float64Array.from({ length: n }, (_, i) => f(i)),
  at: (T, A, t) => { let lo = 0, hi = T.length - 1; if (t <= T[0]) return A[0]; if (t >= T[hi]) return A[hi]; while (hi - lo > 1) { const m = (lo + hi) >> 1; T[m] <= t ? lo = m : hi = m; } const d = T[hi] - T[lo]; return d > 0 ? A[lo] + (A[hi] - A[lo]) * (t - T[lo]) / d : A[hi]; },
  avg: (T, A, a, b, p = 1) => { let s = 0, w = 0; for (let i = 1; i < T.length; i++) { const d = Math.min(T[i], b) - Math.max(T[i - 1], a); if (d <= 0) continue; const y = p === 2 ? (A[i] * A[i] + A[i] * A[i - 1] + A[i - 1] * A[i - 1]) / 3 : (A[i] + A[i - 1]) / 2; s += y * d; w += d; } return p === 2 ? Math.sqrt(s / w) : s / w; },
  har: (T, A, a, b, n = 25, N = 600) => { const c = [], y = Float64Array.from({ length: N }, (_, i) => WV.at(T, A, a + (b - a) * (i + 0.5) / N)); for (let h = 0; h <= n; h++) { let p = 0, q = 0; for (let i = 0; i < N; i++) { const w = 2 * Math.PI * h * (i + 0.5) / N; p += y[i] * Math.cos(w); q += y[i] * Math.sin(w); } c.push(h ? [2 * p / N, 2 * q / N, 2 * Math.hypot(p, q) / N] : [p / N, 0, p / N]); } return c; },      // harmonics over one period: [cos, sin, amplitude]
  thd: h => Math.sqrt(h.slice(2).reduce((s, q) => s + q[2] ** 2, 0)) / h[1][2],
  ext: (T, A, a, b) => { let lo = Infinity, hi = -Infinity; for (let i = 0; i < T.length; i++) if (T[i] >= a && T[i] <= b) { if (A[i] < lo) lo = A[i]; if (A[i] > hi) hi = A[i]; } return [lo, hi]; },
  cross: (T, A, lv, dir, a = -Infinity, b = Infinity) => { for (let i = 1; i < T.length; i++) { if (T[i] < a || T[i] > b) continue; if (dir > 0 ? A[i - 1] < lv && A[i] >= lv : A[i - 1] > lv && A[i] <= lv) return T[i - 1] + (T[i] - T[i - 1]) * (lv - A[i - 1]) / (A[i] - A[i - 1]); } return null; }
};
