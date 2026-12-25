(() => {
  const TITLE = LAB.title, $ = id => document.getElementById(id), all = q => [...document.querySelectorAll(q)], css = getComputedStyle(document.documentElement), col = {};
  for (const k of ['bg', 'pill', 'text', 'bright', 'muted', 'white', 'scope', 'grid', 'net', 'ch1', 'ch2', 'ch3', 'ch4', 'ref', 'rst', 'bad', 'por', 'loop']) col[k] = css.getPropertyValue('--' + k).trim();
  const CH = ['ch1', 'ch2', 'ch3', 'ch4'], DOT = ['🔴', '🔵', '🟡', '🟢'], EMO = { ch1: '🔴', ch2: '🔵', ch3: '🟡', ch4: '🟢', ref: '🟠', rst: '🟣', por: '🩷', loop: '⚪', bad: '🔴', net: '🔵' }, clamp = (v, a, b) => Math.min(b, Math.max(a, v)), fq = FU.q;

  /* ---------- state ---------- */
  const P = { ...LAB.P0, fault: 'normal' }, S = { phase: 0, paused: false, speed: 1, flow: 1, probes: LAB.probes.slice(), vis: [1, 1, 1, 1], arm: -1, mode: 'default', hz: 1, vz: 1, t0: 0, follow: true, auto: true, edge: LAB.edge || 1, single: false, badges: true, win: LAB.win[0][0] };
  const SWEEP = LAB.sweep || 16;                      // seconds of real time per sweep at 1x, whatever the window
  let sim = LAB.sim(P), dirty = true, W = { a: 0, b: 1, ref: 0, k: 1, u: 's' };
  const winLen = () => W.b - W.a, tCur = () => W.a + S.phase * winLen(), D = () => sim.ds && sim.ds[W.ds] || sim;
  function setWin() { const w = LAB.win.find(q => q[0] === S.win), [a, b, ref = 0] = w[2](sim, P), L = b - a, o = w[3] || {}, [k, u] = o.xu || (L >= 0.9995 ? [1, 's'] : L >= 0.9995e-3 ? [1e3, 'ms'] : L >= 0.9995e-6 ? [1e6, 'µs'] : [1e9, 'ns']); W = { a, b, ref, k, u, ds: o.ds }; }

  /* sample lookup on the solver's variable time grid */
  function ix(t) { const T = D().t; let lo = 0, hi = T.length - 1; while (hi - lo > 1) { const m = (lo + hi) >> 1; T[m] <= t ? lo = m : hi = m; } return lo; }
  function raw(k, t) { const d0 = D(), A = d0.a[k], T = d0.t; if (!A) return 0; const i = ix(t), d = T[i + 1] - T[i], u = d > 0 ? clamp((t - T[i]) / d, 0, 1) : 1; return A[i] + (A[i + 1] - A[i]) * u; }
  const g = k => raw(k, tCur()), SIG = LAB.sig, dec = () => { const L = winLen() * W.k; return L >= 200 ? 1 : L >= 2 ? 2 : 3; }, at = t => fq(W.ref ? (t - W.ref) * W.k : t * W.k, dec(), W.ref ? '+' : '') + ' ' + W.u;
  const nice = v => { if (!(v > 0)) return 1; const p = Math.pow(10, Math.floor(Math.log10(v))); return [1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10].find(q => q * p >= v * 0.999) * p; }; let RG = {};
  function rng(k) {                                   // fixed range, or an automatic one from the solved data
    const id = k + W.ds, s = SIG[k]; if (RG[id]) return RG[id]; let r = typeof s.rng === 'function' ? s.rng(sim, P, W) : s.rng;
    if (!r) { const A = D().a[k] || [0], T = D().t; let lo = Infinity, hi = -Infinity; for (let i = 0; i < A.length; i++) { if (A[i] < lo) lo = A[i]; if (A[i] > hi) hi = A[i]; } if (s.ref) { const f = s.ref(sim, P); if (f) { lo = Math.min(lo, f[0]); hi = Math.max(hi, f[0]); } } const m = Math.max(Math.abs(lo), Math.abs(hi), 1e-12); if (s.tight) { const w = Math.max(hi - lo, m * 1e-4) * 1.15, c = (hi + lo) / 2; r = [c - w / 2, c + w / 2]; } else r = lo < -0.03 * m ? (hi > 0.03 * m ? [-nice(m * 1.05), nice(m * 1.05)] : [-nice(m * 1.05), 0]) : [0, nice(hi * 1.05)]; }
    return RG[id] = r;
  }
  const top = new WeakMap(), big = k => { const A = D().a[k]; if (!top.has(A)) { let m = 0; for (const v of A) if (Math.abs(v) > m) m = Math.abs(v); top.set(A, m); } return top.get(A); };      // solver leakage below a millionth of the peak reads as zero
  const show = (k, t) => { if (!D().a[k]) return 'n/a'; let v = raw(k, t); if (Math.abs(v) < 1e-6 * big(k)) v = 0; return SIG[k].fmt ? SIG[k].fmt(v) : FU(v, SIG[k].u); };
  const stateAt = t => LAB.state(t, k => raw(k, t), sim, P);

  /* ---------- controls built from the lab description ---------- */
  $('sls').innerHTML = LAB.sl.map(([k, n, a, b, s, , list]) => `<div class="sl"><label for="s-${k}">${n}</label><output id="o-${k}"></output><input type="range" id="s-${k}" min="${list ? 0 : a}" max="${list ? list.length - 1 : b}" step="${list ? 1 : s}"></div>`).join('');
  const grp = (id, rows, attr) => { $(id).insertAdjacentHTML('beforeend', rows.map(([k, n, , tip], i) => `<button class="${attr === 'win' ? 'osc-btn' : 'sg'}" data-${attr}="${k}"${tip && typeof tip === 'string' ? ` title="${tip}"` : ''}>${n}</button>`).join('')); };
  grp('gPre', LAB.pre, 'pre'); grp('gFlt', [['normal', 'Normal'], ...LAB.flt.map(([k, n, tip]) => [k, n, 0, tip])], 'flt'); grp('gWin', LAB.win.map(([k, n]) => [k, n]), 'win'); if (LAB.win.length < 2) $('gWin').style.display = 'none';
  const slf = (f, v) => typeof f === 'function' ? f(v) : FU(v, f, 1);
  LAB.sl.forEach(([k, , , , , , list]) => $('s-' + k).addEventListener('input', e => { P[k] = list ? list[+e.target.value] : +e.target.value; mark('pre', ''); recompute(); }));
  const mark = (attr, v, cls) => all(`[data-${attr}]`).forEach(b => { const on = b.dataset[attr] === String(v); b.classList.toggle(attr === 'win' ? 'active' : 'on', on); b.classList.toggle('f', on && !!cls); b.setAttribute('aria-pressed', on); });
  function preset(n) { Object.assign(P, LAB.P0, { fault: 'normal' }, LAB.pre.find(q => q[0] === n)[2]); mark('pre', n); mark('flt', 'normal'); S.phase = 0; sim = LAB.sim(P); view(LAB.win[0][0]); recompute(1); }
  all('[data-pre]').forEach(b => b.onclick = () => preset(b.dataset.pre));
  all('[data-flt]').forEach(b => b.onclick = () => { P.fault = b.dataset.flt; mark('flt', P.fault, P.fault !== 'normal'); recompute(); });
  all('[data-spd]').forEach(b => b.onclick = () => { S.speed = +b.dataset.spd; mark('spd', b.dataset.spd); });
  all('[data-flow]').forEach(b => b.onclick = () => { S.flow = +b.dataset.flow; mark('flow', b.dataset.flow); drawGuides(); render(true); });
  function view(w) { S.win = w; mark('win', w); setWin(); RG = {}; const o = LAB.win.find(q => q[0] === w)[3]; S.probes = (o && o.pr || (S.auto0 ? S.auto0 : S.probes)).slice(); if (o && o.pr) S.auto0 ||= LAB.probes.slice(); else S.auto0 = null; S.hz = 1; S.t0 = W.a; S.follow = true; $('hz').textContent = '1.0x'; $('scr').classList.remove('pan'); dirty = true; drawProbes(); }
  all('[data-win]').forEach(b => b.onclick = () => { view(b.dataset.win); S.phase = 0; labels(); render(true); });
  $('bBadge').onclick = () => { S.badges = !S.badges; $('nbs').style.display = S.badges ? '' : 'none'; $('bBadge').classList.toggle('on', S.badges); $('bBadge').setAttribute('aria-pressed', S.badges); };
  function recompute(same) { if (!same) sim = LAB.sim(P); RG = {}; setWin(); clampView(); dirty = true; labels(); render(true); }

  /* ---------- schematic layers: lanes, guides, pointers, badges, test points ---------- */
  const BR = {}; for (const [k, b] of Object.entries(LAB.br)) BR[k] = { ...b, pts: b.pts.trim().split(/\s+/).map(q => q.split(',').map(Number)) };
  const VB = $('sch').viewBox.baseVal, VX = [VB.x + 4, VB.x + VB.width - 4];
  for (const [k, b] of Object.entries(BR)) {
    b.lg = `${b.tag} (${b.path})`; b.seg = []; b.len = 0; 
    for (let i = 1; i < b.pts.length; i++) { const [x0, y0] = b.pts[i - 1], [x1, y1] = b.pts[i], l = Math.hypot(x1 - x0, y1 - y0); b.seg.push({ x0, y0, ux: (x1 - x0) / l, uy: (y1 - y0) / l, s: b.len, l }); b.len += l; }
    b.n = Math.max(1, Math.round(b.len / 95)); b.gap = b.len / b.n; b.travel = Math.round(900 / b.gap) * b.gap;
  }
  const along = (b, s) => { const q = b.seg.find(z => s <= z.s + z.l) || b.seg[b.seg.length - 1], u = s - q.s; return { x: q.x0 + q.ux * u, y: q.y0 + q.uy * u, a: Math.atan2(q.uy, q.ux) * 180 / Math.PI }; };
  $('lanes').innerHTML = Object.entries(BR).map(([k, b]) => `<path class="lane ${b.sig ? 'sig' : ''}" id="ln-${k}" style="--c:var(--${b.c})" d="M${b.pts.map(q => q.join(',')).join(' L')}"/>`).join('');
  $('legend').innerHTML = Object.entries(BR).map(([k, b]) => `<span class="lg" id="lg-${k}" style="--c:var(--${b.c})"><i></i>${b.lg}</span>`).join('');
  $('nbs').innerHTML = (LAB.nb || []).map(([x, y, w, c], i) => `<g class="nb" style="--c:var(--${c})"><rect x="${x - w / 2}" y="${y - 8}" width="${w}" height="16" rx="3"/><text id="nb${i}" x="${x}" y="${y + 4}"></text></g>`).join('');
  $('tps').innerHTML = Object.entries(SIG).filter(q => q[1].tp).map(([k, s]) => `<g class="tp hit" data-sig="${k}" role="button" tabindex="0" aria-label="Test point ${s.tp}: ${s.name}" transform="translate(${s.at})"><circle r="6.5"/><text y="3.4">${s.tp}</text></g>`).join('');
  function drawGuides() {
    $('guides').innerHTML = Object.values(BR).map(b => {
      let h = ''; for (let s = 14; s < b.len - 6; s += 27) { const q = along(b, s), r = q.a + (S.flow < 0 && !b.sig ? 180 : 0); h += `<path transform="translate(${q.x.toFixed(1)},${q.y.toFixed(1)}) rotate(${r.toFixed(0)})" d="M-3,-4 L2.5,0 L-3,4"/>`; }
      return `<g class="guide" style="--c:var(--${b.c})">${h}</g>`;
    }).join('');
  }
  $('flow').innerHTML = Object.entries(BR).map(([k, b]) => Array.from({ length: b.n }, (_, i) =>
    `<g class="flow-pointer" id="fp-${k}-${i}" style="--c:var(--${b.c})"><g class="rot"><circle class="halo" r="11"/><circle class="core" r="5.5"/><circle class="spec" r="2"/><path class="chev" d="M-3,-4 L5,0 L-3,4" transform="translate(9.5,0)"/></g>${i === 0 ? '<g class="pill"><rect class="pl" y="-8.5" height="17" rx="4"/><text class="pt" y="4"></text></g>' : ''}</g>`).join('')).join('');
  for (const [k, b] of Object.entries(BR)) b.el = Array.from({ length: b.n }, (_, i) => { const e = $(`fp-${k}-${i}`); return { g: e, rot: e.querySelector('.rot'), pill: e.querySelector('.pill'), rect: e.querySelector('.pl'), txt: e.querySelector('.pt') }; });
  const hitB = (a, b) => a[0] < b[1] && b[0] < a[1] && a[2] < b[3] && b[2] < a[3];
  function textBoxes() {             // part names and values, measured once per label change
    if (S.tb) return S.tb; S.tb = [...$('sch').querySelectorAll('text')].filter(e => !e.closest('#nbs,#tps,#flow,#prs')).map(e => e.getBBox()).filter(r => r.width).map(r => [r.x, r.x + r.width, r.y + 1, r.y + r.height - 1]); return S.tb;
  }
  function drawFlow(t) {
    const busy = [...textBoxes(), ...(S.pb || []), ...(S.badges === false ? [] : (LAB.nb || []).map(([x, y, w]) => [x - w / 2, x + w / 2, y - 8, y + 8]))];
    for (const [k, b] of Object.entries(BR)) {
      const v = raw(k, t), on = Math.abs(v) > (b.min ?? b.mn), rev = !b.sig && (S.flow < 0) !== (v < 0);
      $('ln-' + k).classList.toggle('on', on); $('lg-' + k).classList.toggle('off', !on);
      b.el.forEach((e, i) => {
        e.g.style.display = on ? '' : 'none'; if (!on) return;
        let s = (S.phase * b.travel + i * b.gap) % b.len; if (rev) s = b.len - s;
        const q = along(b, s); e.g.setAttribute('transform', `translate(${q.x.toFixed(1)},${q.y.toFixed(1)})`); e.rot.setAttribute('transform', `rotate(${(q.a + (rev ? 180 : 0)).toFixed(0)})`);
        if (e.pill) {                                 // value pill, 14 px clear of the wire
          const tx = `${b.tag} = ${FU(v, b.u || 'A')}`, w = tx.length * 6.3 + 10, vert = Math.abs(Math.sin(q.a * Math.PI / 180)) > 0.5; if (e.txt.textContent !== tx) { e.txt.textContent = tx; e.rect.setAttribute('width', w); e.rect.setAttribute('x', -w / 2); }
          let best = null; for (const [f, far] of [[b.flip || 1, 1], [-(b.flip || 1), 1], [b.flip || 1, 1.8], [-(b.flip || 1), 1.8]]) {      // keep clear of probes, badges and other pills; flip sides only when needed
            const dy = vert ? 0 : clamp(q.y + (b.dy || -24) * f * far, VB.y + 11, VB.y + VB.height - 11) - q.y, dx = clamp(q.x + (vert ? (b.side || 1) * f * far * (14 + w / 2) : 0), VX[0] + w / 2, VX[1] - w / 2) - q.x, bx = [q.x + dx - w / 2 - 1, q.x + dx + w / 2 + 1, q.y + dy - 9.5, q.y + dy + 9.5], n = busy.filter(z => hitB(bx, z)).length; if (!best || n < best.n) best = { n, dx, dy, bx, f }; if (!n) break;
          }
          b.flip = best.f; busy.push(best.bx); e.pill.setAttribute('transform', `translate(${best.dx.toFixed(1)},${best.dy.toFixed(1)})`);
        }
      });
    }
  }
  function drawProbes() {
    const used = {}; S.pb = [];
    $('prs').innerHTML = S.probes.map((k, c) => {
      const s = SIG[k]; if (!s.tp) { const x = VB.x + 14 + c * 21, y = VB.y + VB.height - 12; S.pb.push([x - 10, x + 10, y - 10, y + 10]); return `<g class="pr hit${S.arm === c ? ' arm' : ''}" data-pr="${c}" role="button" tabindex="0" aria-label="Probe CH${c + 1} on ${s.name}" style="--c:var(--${CH[c]})"><circle cx="${x}" cy="${y}" r="9"/><text x="${x}" y="${y + 3.7}">${c + 1}</text></g>`; } const n = used[k] = (used[k] || 0) + 1, [ox, oy] = s.off || [0, -1], r = ox && oy ? 17 : 24, x = s.at[0] + ox * r + (n - 1) * 19, y = s.at[1] + oy * r; S.pb.push([x - 10, x + 10, y - 10, y + 10]);
      return `<g class="pr hit${S.arm === c ? ' arm' : ''}" data-pr="${c}" role="button" tabindex="0" aria-label="Probe CH${c + 1} on ${s.name}. Activate, then choose a test point." style="--c:var(--${CH[c]})"><line x1="${s.at[0]}" y1="${s.at[1]}" x2="${x}" y2="${y}"/><circle cx="${x}" cy="${y}" r="9"/><text x="${x}" y="${y + 3.7}">${c + 1}</text></g>`;
    }).join('');
    $('sch').classList.toggle('arming', S.arm >= 0); $('hint').style.display = S.arm >= 0 ? 'block' : 'none'; if (S.arm >= 0) $('hint').textContent = `CH${S.arm + 1} picked up — click a test point 1–${Object.values(SIG).filter(s => s.tp).length}`;
  }
  function schClick(e) {
    const pr = e.target.closest('[data-pr]'), tp = e.target.closest('[data-sig]');
    if (pr) S.arm = S.arm === +pr.dataset.pr ? -1 : +pr.dataset.pr;
    else if (tp) {
      if (S.arm < 0) { const s = SIG[tp.dataset.sig]; $('hint').textContent = `TP${s.tp} = ${s.name}. Click a coloured probe first, then this point.`; $('hint').style.display = 'block'; clearTimeout(schClick.h); schClick.h = setTimeout(() => { if (S.arm < 0) $('hint').style.display = 'none'; }, 2600); return; }
      S.probes[S.arm] = tp.dataset.sig; S.arm = -1; dirty = true;
    } else S.arm = -1;
    drawProbes(); labels(); render(true);
  }
  $('sch').addEventListener('click', schClick);
  $('sch').addEventListener('keydown', e => { if ((e.key === 'Enter' || e.key === ' ') && e.target.closest('.hit')) { e.preventDefault(); schClick(e); } });
  $('sch').addEventListener('pointermove', e => { const q = e.target.closest('[data-tip]'), t = $('tip'); if (!q || S.arm >= 0) { t.style.display = 'none'; return; } const [a, b] = q.dataset.tip.split('|'), r = $('stage').getBoundingClientRect(); t.innerHTML = `<b>${a}</b>${b || ''}`; t.style.display = 'block'; t.style.left = clamp(e.clientX - r.left + 14, 4, r.width - t.offsetWidth - 6) + 'px'; t.style.top = clamp(e.clientY - r.top + 14, 4, r.height - t.offsetHeight - 6) + 'px'; });
  $('sch').addEventListener('pointerleave', () => { $('tip').style.display = 'none'; });

  /* ---------- numbers beside the parts, tiles and checks ---------- */
  function labels() { S.tb = null;
    for (const [k, b] of Object.entries(BR)) { const A = sim.a[k] || Object.values(sim.ds || {}).map(d => d.a[k]).find(Boolean) || [0]; let m = 0; for (const v of A) m = Math.max(m, Math.abs(v)); b.mn = Math.max(1e-9, m * 0.004); }      // hide flow pointers below 0.4 % of the peak
    all('[data-k]').forEach(e => { const s = LAB.sl.find(q => q[0] === e.dataset.k); e.textContent = slf(s[5], P[s[0]]); });
    LAB.sl.forEach(([k, , , , , f, list]) => { $('s-' + k).value = list ? list.indexOf(P[k]) : P[k]; $('o-' + k).textContent = slf(f, P[k]); });
    for (const [id, v] of Object.entries(LAB.vals ? LAB.vals(P, sim) : {})) if ($(id)) $(id).textContent = v;
    const { kpi, chk } = LAB.out(sim, P);
    $('kpis').innerHTML = kpi.map(([c, a, b, d]) => `<div class="kp" style="--c:var(--${c})"><small>${a}</small><strong>${b}</strong><em>${d}</em></div>`).join('');
    $('cks').innerHTML = chk.map(([c, t]) => `<span class="ck ${c}">${c === 'ok' ? '✓' : c === 'wn' ? '!' : '✕'} ${t}</span>`).join('');
    $('meas').innerHTML = `<div class="ms" style="--c:var(--net)"><small>@ Cursor</small><b id="mT"></b></div>` + S.probes.map((k, c) => `<div class="ms" style="--c:var(--${CH[c]});opacity:${S.vis[c] ? 1 : 0.4}"><small>CH${c + 1} ${SIG[k].name}</small><b id="m${c}"></b></div>`).join('');
    all('[data-fx]').forEach(e => { e.style.display = e.dataset.fx === P.fault ? '' : 'none'; }); trigInfo();
  }

  /* ---------- trigger, zoom, view ---------- */
  function trigTime() { const k = S.probes[2], A = D().a[k], T = D().t; if (!A) return null; const [lo, hi] = WV.ext(T, A, W.a, W.b); if (!(hi - lo > 1e-9 * Math.max(1, Math.abs(hi)))) return null; return WV.cross(T, A, (lo + hi) / 2, S.edge, W.a, W.b); }
  function trigInfo() { const t = trigTime(); $('bTrig').textContent = 'TRIG ' + (S.edge < 0 ? '↓' : '↑'); $('trigSt').textContent = t != null ? `Trig'd ${at(t)}` : S.auto ? 'Auto' : 'Wait trig'; }
  const span = () => winLen() / S.hz;
  function clampView() { const w = span(); S.t0 = w >= winLen() ? W.a + (winLen() - w) / 2 : clamp(S.t0, W.a, W.b - w); }
  function zoomH(f, tc) { const z = clamp(S.hz * f, 0.5, 10), u = (tc - S.t0) / span(); S.hz = z; S.t0 = tc - u * span(); clampView(); dirty = true; $('hz').textContent = z.toFixed(1) + 'x'; $('scr').classList.toggle('pan', z > 1); render(true); }
  function zoomV(f) { S.vz = clamp(S.vz * f, 0.5, 4); $('vz').textContent = S.vz.toFixed(1) + 'x'; dirty = true; render(true); }
  function resetView() { S.vz = 1; $('vz').textContent = '1.0x'; view(LAB.win[0][0]); labels(); render(true); }
  $('hIn').onclick = () => zoomH(1.5, tCur()); $('hOut').onclick = () => zoomH(1 / 1.5, tCur()); $('vIn').onclick = () => zoomV(1.25); $('vOut').onclick = () => zoomV(1 / 1.25); $('bView').onclick = resetView;
  $('bTrig').onclick = () => { S.edge = -S.edge; trigInfo(); const t = trigTime(); if (t != null) { S.phase = (t - W.a) / winLen(); if (S.hz > 1) { S.t0 = t - span() * 0.3; clampView(); } } dirty = true; render(true); };
  $('bAuto').onclick = () => { S.auto = !S.auto; S.follow = S.follow || S.auto; $('bAuto').classList.toggle('active', S.auto); trigInfo(); };
  $('bSingle').onclick = () => { S.phase = 0; S.single = true; S.follow = true; $('bSingle').classList.add('active'); setPaused(false); };
  $('bRun').onclick = () => { if (S.paused && S.phase >= 0.9999) S.phase = 0; endSingle(); setPaused(!S.paused); };
  const endSingle = () => { S.single = false; $('bSingle').classList.remove('active'); };
  all('.osc-btn.ch').forEach(b => b.onclick = () => { const c = +b.dataset.ch; S.vis[c] = S.vis[c] ? 0 : 1; b.classList.toggle('active', !!S.vis[c]); dirty = true; labels(); render(true); });
  function setPaused(p) { S.paused = !!p; $('bRun').textContent = S.paused ? '❚❚ PAUSED' : '● RUN'; $('bRun').classList.toggle('active', !S.paused); last = performance.now(); render(true); }

  /* ---------- layout modes ---------- */
  function setMode(m) {
    S.mode = m; $('grid').dataset.mode = m; $('bSplit').textContent = m === 'split' ? '✕ Exit Fullscreen' : '⛶ Expand Circuit'; $('bSplit').classList.toggle('on', m === 'split'); $('bScope').textContent = m === 'scope' ? '✕ Exit Scope' : '⛶ Expand Scope'; $('bScope').classList.toggle('on', m === 'scope');
    if (m === 'split') document.documentElement.requestFullscreen?.().catch(() => {}); else if (document.fullscreenElement) document.exitFullscreen?.().catch(() => {});
  }
  $('bSplit').onclick = () => setMode(S.mode === 'split' ? 'default' : 'split'); $('bScope').onclick = () => setMode(S.mode === 'scope' ? 'default' : 'scope');
  addEventListener('keydown', e => { if (e.key === 'Escape') { if (S.arm >= 0) { S.arm = -1; drawProbes(); } else if (S.mode !== 'default') setMode('default'); } });
  document.addEventListener('fullscreenchange', () => { if (!document.fullscreenElement && S.mode === 'split') setMode('default'); });

  /* ---------- oscilloscope ---------- */
  const c0 = $('cv0'), c1 = $('cv1'), g0 = c0.getContext('2d'), g1 = c1.getContext('2d'), FONT = css.getPropertyValue('--mono'), G = { w: 0, h: 0, l: 50, r: 10, t: 6, b: 20 };
  const X = t => G.l + (t - S.t0) / span() * (G.w - G.l - G.r), Tx = x => S.t0 + (x - G.l) / (G.w - G.l - G.r) * span();
  function tracks() { const v = S.vis.map((q, c) => q ? c : -1).filter(c => c >= 0), h = (G.h - G.t - G.b) / Math.max(1, v.length); return v.map((c, i) => ({ c, y: G.t + i * h, h })); }
  function yMap(tr) { const [lo, hi] = rng(S.probes[tr.c]), top = tr.y + 21, bot = tr.y + tr.h - 9, mid = (top + bot) / 2, m = (lo + hi) / 2, k = (bot - top) / (hi - lo) * S.vz, rw = v => mid - (v - m) * k; return { lo, hi, raw: rw, y: v => clamp(rw(v), tr.y + 2, tr.y + tr.h - 2) }; }
  /* peak-detect trace: each pixel column shows the lowest and highest solved sample. Columns holding many cycles become a band with its average line. */
  function drawTrace(c, k, m, x1, color) {
    const T = D().t, A = D().a[k], N = T.length, xa = Math.max(G.l, X(W.a), X(T[0])), xb = Math.min(x1, X(W.b), X(T[N - 1])), dx = 0.5, thr = (m.hi - m.lo) * 0.012; let i = ix(Tx(xa)), dir = 0, ext = raw(k, Tx(xa)), band = [], open = false; while (i < N && T[i] < Tx(xa)) i++;
    const cols = []; for (let x = xa; x <= xb + 1e-6; x += dx) { const ta = Tx(x), tb = Tx(x + dx), v = raw(k, ta); let lo = v, hi = v, rv = 0, s = 0, w = 0, pt = ta, pv = v; for (; i < N && T[i] <= tb; i++) { const a = A[i]; if (a < lo) lo = a; if (a > hi) hi = a; s += (a + pv) / 2 * (T[i] - pt); w += T[i] - pt; pt = T[i]; pv = a; if (dir >= 0) { if (a > ext) ext = a; else if (ext - a > thr) { dir = -1; ext = a; rv++; } } if (dir < 0) { if (a < ext) ext = a; else if (a - ext > thr) { dir = 1; ext = a; rv++; } } } cols.push([x, v, lo, hi, rv, w > 0 ? s / w : v]); }
    const R = 5, dense = cols.map((_, j) => { let n = 0; for (let q = Math.max(0, j - R); q <= Math.min(cols.length - 1, j + R); q++) n += cols[q][4]; return n >= 6; });
    c.beginPath(); cols.forEach(([x, v, lo, hi], j) => { if (dense[j]) { open = false; return; } open ? c.lineTo(x, m.raw(v)) : c.moveTo(x, m.raw(v)); open = true; if (hi - lo > (m.hi - m.lo) * 0.004) { c.lineTo(x, m.raw(hi)); c.lineTo(x, m.raw(lo)); } }); c.stroke();
    if (dense.includes(true)) {
      const env = cols.map((_, j) => { let lo = Infinity, hi = -Infinity, s = 0, n = 0; for (let q = Math.max(0, j - R); q <= Math.min(cols.length - 1, j + R); q++) { lo = Math.min(lo, cols[q][2]); hi = Math.max(hi, cols[q][3]); s += cols[q][5]; n++; } return [lo, hi, s / n]; });
      c.fillStyle = color; c.globalAlpha = 0.34; cols.forEach(([x], j) => { if (dense[j]) { const a = m.raw(env[j][1]), b = m.raw(env[j][0]); c.fillRect(x, a, dx + 0.02, Math.max(1, b - a)); } });
      c.globalAlpha = 1; c.lineWidth = 1.8; c.beginPath(); open = false; cols.forEach(([x], j) => { if (!dense[j]) { open = false; return; } open ? c.lineTo(x, m.raw(env[j][2])) : c.moveTo(x, m.raw(env[j][2])); open = true; }); c.stroke();
    }
  }
  function drawStatic() {
    const z = window.devicePixelRatio || 1; G.w = Math.max(160, $('scr').clientWidth); G.h = Math.max(120, $('scr').clientHeight);
    for (const c of [c0, c1]) { const w = Math.round(G.w * z), h = Math.round(G.h * z); if (c.width !== w || c.height !== h) { c.width = w; c.height = h; } c.getContext('2d').setTransform(z, 0, 0, z, 0, 0); }
    const g = g0, trs = tracks(), x1 = G.w - G.r; g.globalAlpha = 1; g.fillStyle = col.scope; g.fillRect(0, 0, G.w, G.h);
    const sp = span() * W.k, p10 = Math.pow(10, Math.floor(Math.log10(sp)) - 2), stepU = [1, 2, 5, 10, 20, 50, 100, 200].map(q => q * p10).find(s => sp / s <= 12.5 && (G.w - G.l) / (sp / s) > 22) || p10 * 200, step = stepU / W.k; $('tdiv').textContent = fq(stepU, 3).replace(/\.?0+$/, '') + ' ' + W.u + '/div';
    g.lineWidth = 1; g.font = `600 10px ${FONT}`; g.textAlign = 'center'; let lastLab = -99;
    for (let n = Math.ceil((S.t0 - W.ref) / step - 1e-6); W.ref + n * step <= S.t0 + span() * (1 + 1e-9); n++) {
      const t = W.ref + n * step, x = X(t); if (x < G.l - 1 || x > x1 + 1) continue; g.globalAlpha = 0.5; g.strokeStyle = col.grid; g.beginPath(); g.moveTo(x, G.t); g.lineTo(x, G.h - G.b); g.stroke();
      const lb = fq(n * stepU, 3, W.ref ? '+' : '').replace(/(\.\d*?)0+$/, '$1').replace(/\.$/, '') + ' ' + W.u, wl = g.measureText(lb).width, xl = clamp(x, G.l + 6, x1 - wl / 2 + 6); if (t >= W.a - step * 1e-6 && t <= W.b + step * 1e-6 && xl - wl / 2 - lastLab > 8) { g.globalAlpha = 1; g.fillStyle = col.muted; g.fillText(lb, xl, G.h - 6); lastLab = xl + wl / 2; }
    }
    for (const [s0, s1, c] of W.ds ? [] : sim.sh || []) { const a = Math.max(G.l, X(s0)), b = Math.min(x1, X(s1)); if (b > a) { g.fillStyle = col[c || 'ch3']; g.globalAlpha = 0.06; g.fillRect(a, G.t, b - a, G.h - G.t - G.b); } }
    for (const tr of trs) {
      const k = S.probes[tr.c], s = SIG[k], m = yMap(tr), c = col[CH[tr.c]], [pk, pu] = FU.pre(Math.max(Math.abs(m.lo), Math.abs(m.hi)), s.u);
      g.globalAlpha = 0.9; g.strokeStyle = col.grid; g.lineWidth = 1; g.beginPath(); g.moveTo(0, tr.y + tr.h); g.lineTo(G.w, tr.y + tr.h); g.stroke(); g.textAlign = 'right'; g.font = `600 10px ${FONT}`;
      const dg = (m.hi - m.lo) * pk, dc = dg >= 20 ? (dg % 2 ? 1 : 0) : dg >= 2 ? (dg % 1 ? 2 : 1) : dg >= 0.2 ? 2 : 3;
      for (const f of [0, 0.5, 1]) { const v = m.lo + (m.hi - m.lo) * f, y = m.raw(v); if (y < tr.y + 14 || y > tr.y + tr.h - 3) continue; g.globalAlpha = 0.35; g.strokeStyle = col.grid; g.beginPath(); g.moveTo(G.l, y); g.lineTo(x1, y); g.stroke(); g.globalAlpha = 1; g.fillStyle = col.muted; g.fillText(String(+(v * pk).toFixed(dc)), G.l - 5, y + 3.5); }
      g.save(); g.beginPath(); g.rect(G.l, tr.y, x1 - G.l, tr.h); g.clip(); const rf = !W.ds && s.ref && s.ref(sim, P);
      g.globalAlpha = 1; g.strokeStyle = c; g.lineWidth = 2; g.lineJoin = 'round'; if (D().a[k]) drawTrace(g, k, m, x1, c); else { g.fillStyle = col.muted; g.textAlign = 'center'; g.fillText('not used in this view', (G.l + x1) / 2, tr.y + tr.h / 2 + 6); }
      if (rf) { const y = m.raw(rf[0]); g.globalAlpha = 0.85; g.lineWidth = 1; g.strokeStyle = col.ref; g.setLineDash([6, 4]); g.beginPath(); g.moveTo(G.l, y); g.lineTo(x1, y); g.stroke(); g.setLineDash([]); const w = g.measureText(rf[1]).width; g.globalAlpha = 0.8; g.fillStyle = col.scope; const ty = y - 4 < tr.y + 24 ? y + 12 : y - 4; g.fillRect(x1 - 9 - w, ty - 9, w + 6, 12); g.globalAlpha = 1; g.fillStyle = col.ref; g.textAlign = 'right'; g.fillText(rf[1], x1 - 6, ty); }
      g.restore(); g.globalAlpha = 1; g.fillStyle = c; g.fillRect(3, tr.y + 4, 14, 14); g.fillStyle = col.bg; g.textAlign = 'center'; g.font = `700 11px ${FONT}`; g.fillText(String(tr.c + 1), 10, tr.y + 15);
      g.textAlign = 'left'; const nm = `CH${tr.c + 1}: ${s.name}${pu ? ` [${pu}]` : ''}`, nw = g.measureText(nm).width; let ds = ` ${s.desc}`; g.font = `500 10.5px ${FONT}`; while (ds.length > 3 && G.l + 14 + nw + g.measureText(ds).width > x1 - 4) ds = ''; const dw = ds ? g.measureText(ds).width + 8 : 0;
      g.globalAlpha = 0.72; g.fillStyle = col.scope; g.fillRect(G.l + 2, tr.y + 3, nw + dw + 8, 15); g.globalAlpha = 1; g.fillStyle = col.muted; if (ds) g.fillText(ds, G.l + 10 + nw, tr.y + 14); g.font = `700 11px ${FONT}`; g.fillStyle = c; g.fillText(nm, G.l + 6, tr.y + 14);
    }
    const tt = trigTime(), fy = trs.length ? trs[trs.length - 1] : null; g.font = `700 10px ${FONT}`; const ends = [0, 0, 0];         // each flag goes on the first row with room
    (D().ev || []).slice().sort((a, b) => a[0] - b[0]).filter(([t, , , w]) => X(t) >= G.l - 0.5 && X(t) <= x1 + 0.5 && fy && (!w || w === S.win)).forEach(([t, n, cn]) => {
      const x = X(t), c = col[cn || 'ref']; g.globalAlpha = 0.6; g.strokeStyle = c; g.lineWidth = 1; g.setLineDash([2, 4]); g.beginPath(); g.moveTo(x, G.t); g.lineTo(x, G.h - G.b); g.stroke(); g.setLineDash([]);
      const w = g.measureText(n).width + 8, lx = x + w + 3 > x1 ? x - w - 3 : x + 3, free = ends.findIndex(e => e < lx), row = free < 0 ? ends.indexOf(Math.min(...ends)) : free, ly = fy.y + Math.max(20, Math.min(fy.h * 0.3, fy.h - 58)) + row * 16; ends[row] = lx + w + 2; g.globalAlpha = 0.92; g.fillStyle = col.pill; g.fillRect(lx, ly, w, 14); g.globalAlpha = 1; g.strokeStyle = c; g.strokeRect(lx + 0.5, ly + 0.5, w - 1, 13); g.fillStyle = c; g.textAlign = 'left'; g.fillText(n, lx + 4, ly + 10.5);
    });
    if (tt != null && X(tt) >= G.l && X(tt) <= x1) { const x = X(tt); g.globalAlpha = 1; g.fillStyle = col.ch3; g.beginPath(); g.moveTo(x - 5, 0); g.lineTo(x + 5, 0); g.lineTo(x, 7); g.fill(); }
    if (!trs.length) { g.globalAlpha = 1; g.fillStyle = col.muted; g.textAlign = 'center'; g.font = `600 12px ${FONT}`; g.fillText('All channels are off', G.w / 2, G.h / 2); }
    dirty = false;
  }
  function drawCursor() {
    const g = g1, t = tCur(), x = X(t), x1 = G.w - G.r; g.clearRect(0, 0, G.w, G.h); if (x < G.l - 0.5 || x > x1 + 0.5) return;
    const y1 = G.h - G.b, q = g.createLinearGradient(x - 12, 0, x + 12, 0); q.addColorStop(0, 'transparent'); q.addColorStop(0.5, col.net); q.addColorStop(1, 'transparent');
    g.globalAlpha = 0.28; g.fillStyle = q; g.fillRect(x - 12, G.t, 24, y1 - G.t); g.globalAlpha = 1; g.strokeStyle = col.bright; g.lineWidth = 1.4; g.beginPath(); g.moveTo(x, G.t); g.lineTo(x, y1); g.stroke();
    const beat = S.paused ? 0.5 : 0.5 + 0.5 * Math.sin(performance.now() / 180); g.font = `700 11px ${FONT}`;
    for (const tr of tracks()) {
      const k = S.probes[tr.c]; if (!D().a[k]) continue; const y = yMap(tr).y(raw(k, t)), c = col[CH[tr.c]];
      g.globalAlpha = 0.3; g.fillStyle = c; g.beginPath(); g.arc(x, y, 9 + beat * 3, 0, 7); g.fill(); g.globalAlpha = 1; g.strokeStyle = c; g.lineWidth = 1.5; g.beginPath(); g.arc(x, y, 8, 0, 7); g.stroke(); g.fillStyle = c; g.beginPath(); g.arc(x, y, 5, 0, 7); g.fill(); g.fillStyle = col.white; g.beginPath(); g.arc(x, y, 1.8, 0, 7); g.fill();
      const s = show(k, t), w = g.measureText(s).width + 12, px = x + 15 + w > x1 ? x - 15 - w : x + 15, py = clamp(y - 9, tr.y + 19, tr.y + tr.h - 20); g.globalAlpha = 0.95; g.fillStyle = col.pill; g.beginPath(); g.roundRect(px, py, w, 18, 4); g.fill(); g.globalAlpha = 1; g.strokeStyle = c; g.lineWidth = 1.5; g.stroke(); g.fillStyle = col.bright; g.textAlign = 'left'; g.fillText(s, px + 6, py + 13);
    }
  }
  const scr = $('scr'); let drag = null;
  const px = e => { const r = scr.getBoundingClientRect(); return (e.clientX - r.left) * (scr.offsetWidth / (r.width || 1)) - scr.clientLeft; }, scrub = x => { S.phase = clamp((Tx(clamp(x, G.l, G.w - G.r)) - W.a) / winLen(), 0, 1); render(true); };
  scr.addEventListener('pointerdown', e => { const x = px(e); scr.setPointerCapture(e.pointerId); drag = { x, t0: S.t0, pan: S.hz > 1 && Math.abs(x - X(tCur())) > 14, moved: false }; if (!drag.pan) scrub(x); else scr.classList.add('drag'); });
  scr.addEventListener('pointermove', e => { if (!drag) return; const x = px(e); if (Math.abs(x - drag.x) > 3) drag.moved = true; if (!drag.pan) scrub(x); else if (drag.moved) { S.follow = false; S.t0 = drag.t0 - (x - drag.x) / (G.w - G.l - G.r) * span(); clampView(); dirty = true; render(true); } });
  const drop = e => { if (drag && drag.pan && !drag.moved && e.type === 'pointerup') scrub(px(e)); drag = null; scr.classList.remove('drag'); last = performance.now(); };
  scr.addEventListener('pointerup', drop); scr.addEventListener('pointercancel', drop); scr.addEventListener('wheel', e => { e.preventDefault(); zoomH(e.deltaY < 0 ? 1.18 : 1 / 1.18, clamp(Tx(px(e)), W.a, W.b)); }, { passive: false });

  /* ---------- Workbench telemetry ---------- */
  function report() {
    const t = tCur(), params = {}; LAB.sl.forEach(([k, n, , , , f]) => { params[n] = slf(f, P[k]); });
    S.probes.forEach((k, c) => { params[`${DOT[c]} ${SIG[k].name} [CH${c + 1}] (${SIG[k].path})`] = show(k, t); }); for (const [k, b] of Object.entries(BR)) params[`${EMO[b.c]} ${b.tag} (${b.path.replace('→', ' → ')})`] = FU(raw(k, t), b.u || 'A');
    params['@ Cursor t'] = at(t); Object.assign(params, LAB.more ? LAB.more(sim, P, k => raw(k, t), t) : {}); params.State = stateAt(t)[2]; if (P.fault !== 'normal') params.Fault = LAB.flt.find(q => q[0] === P.fault)[1];
    window.wb?.report({ title: TITLE, params, equations: LAB.eqs(sim, P).flat(), steps: LAB.steps(sim, P) });
  }

  /* ---------- frame ---------- */
  let last = performance.now(), repTimer = 0;
  function render(force) {
    const t = tCur(), g = k => raw(k, t); if (S.follow && S.hz > 1 && !drag) { const w = span(); if (t < S.t0 || t > S.t0 + w) { S.t0 = t; clampView(); dirty = true; } }
    if (dirty || G.w !== scr.clientWidth || G.h !== scr.clientHeight) { if (scr.clientWidth) drawStatic(); } if (scr.clientWidth) drawCursor(); const st = stateAt(t);
    if (S.mode !== 'scope') {
      drawFlow(t); (LAB.nb || []).forEach(([, , , , f], i) => { $('nb' + i).textContent = typeof f === 'string' ? show(f, t) : f(g, t, P, sim); });
      for (const [n, f] of Object.entries(LAB.on || {})) $('el-' + n)?.classList.toggle('lit', !!f(g, t, P, sim)); for (const [id, v] of Object.entries(LAB.live ? LAB.live(g, t, P, sim) : {})) if ($(id)) $(id).textContent = v;
      $('phase').style.setProperty('--c', `var(--${st[0]})`); $('phase').firstChild.textContent = st[1]; $('phase').lastChild.textContent = st[3];
    }
    const s = $('status'); s.textContent = st[2]; s.style.color = s.style.borderColor = `var(--${st[0] === 'net' ? 'ch4' : st[0]})`; $('curT').textContent = (W.u.endsWith('s') ? 't = ' : 'x = ') + at(t); $('mT').textContent = at(t); S.probes.forEach((k, c) => { $('m' + c).textContent = show(k, t); });
    if (force) { clearTimeout(repTimer); repTimer = 0; report(); } else if (!repTimer) repTimer = setTimeout(() => { repTimer = 0; report(); }, 75);      // about 12 Hz
  }
  function loop() {
    const now = performance.now(), dt = Math.min(0.1, (now - last) / 1000); last = now;
    if (!S.paused && !drag) { S.phase += dt * S.speed / SWEEP; if (S.phase >= 1) { if (S.single || (!S.auto && trigTime() == null)) { S.phase = 1; endSingle(); setPaused(true); } else S.phase -= 1; } render(false); }
    requestAnimationFrame(loop);
  }
  function resetSim() {
    Object.assign(P, LAB.P0, { fault: 'normal' }); Object.assign(S, { phase: 0, speed: 1, flow: 1, probes: LAB.probes.slice(), vis: [1, 1, 1, 1], arm: -1, auto: true, edge: LAB.edge || 1, auto0: null }); endSingle(); mark('pre', LAB.pre[0][0]); mark('flt', 'normal'); mark('spd', '1'); mark('flow', '1');
    all('.osc-btn.ch').forEach(b => b.classList.add('active')); $('bAuto').classList.add('active'); drawGuides(); sim = LAB.sim(P); S.vz = 1; $('vz').textContent = '1.0x'; view(LAB.win[0][0]); recompute(1); setPaused(false);
  }
  window.setPaused = setPaused; window.resetSim = resetSim; new ResizeObserver(() => { dirty = true; render(false); }).observe(scr);
  mark('pre', LAB.pre[0][0]); mark('flt', 'normal'); mark('win', S.win); drawGuides(); setWin(); S.t0 = W.a; drawProbes(); labels(); render(true); requestAnimationFrame(loop);
})();
