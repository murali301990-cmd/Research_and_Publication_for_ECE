import { useEffect, useRef, useState } from 'react';
import { Tex } from '../components/Tex';
import { contains, formatSet, formatSetTex, holds, solveAbs, type Op } from '../logic/solver';
import { multiplyChain } from '../logic/ops';
import { absTex, dTex, opText, unfoldedTex } from '../logic/tex';
import { type DrawState, type Ghost, C, draw } from '../render/numberLine';
import { actions, useModel } from '../state/model';

/** critically damped spring step: returns [pos, vel] */
function spring(p: number, v: number, target: number, dt: number): [number, number] {
  const K = 170;
  const D = 2 * Math.sqrt(K);
  const a = (target - p) * K - v * D;
  const nv = v + a * dt;
  return [p + nv * dt, nv];
}

const OPS: Op[] = ['=', '<', '<=', '>', '>='];

export function NumberLineTab() {
  const m = useModel();
  const cv = useRef<HTMLCanvasElement>(null);
  const live = useRef(m); // latest model for the animation loop
  live.current = m;
  const sim = useRef({
    disp: { a: m.a, x: m.x, r: m.r },
    vel: { a: 0, x: 0, r: 0 },
    cx: 1,
    ppu: 46,
    ghost: null as Ghost | null,
    reflectT: 0,
    flash: 0,
    seenOp: 0,
    drag: null as null | 'x' | 'a' | 'pan',
    lastX: 0,
    playT: 0,
  });
  const [playing, setPlaying] = useState(false);
  const playRef = useRef(false);
  playRef.current = playing;

  // react to a new operation: ghost arrows, reflection lift, amber flash
  useEffect(() => {
    const s = sim.current;
    const l = m.last;
    if (!l || l.id === s.seenOp) return;
    s.seenOp = l.id;
    const label = { add: `+ ${l.k}`, sub: `− ${l.k}`, mul: `× ${l.k}`, div: `÷ ${l.k}` }[l.kind];
    s.ghost = { a0: l.before.a, x0: l.before.x, a1: l.result.state.a, x1: l.result.state.x, label, t0: performance.now() };
    if (l.result.reflected) {
      s.reflectT = 0.001;
      s.flash = 1;
    }
    // keep the new statement in view
    const need = Math.max(Math.abs(l.result.state.a) + l.result.state.r, Math.abs(l.result.state.x)) + 2;
    const c = cv.current;
    if (c) s.ppu = Math.max(8, Math.min(s.ppu, (c.clientWidth / 2 / need) * 0.95));
  }, [m.last]);

  useEffect(() => {
    const c = cv.current!;
    const ctx = c.getContext('2d')!;
    let raf = 0;
    let prev = performance.now();
    let lastPlaySet = 0;
    const loop = (now: number) => {
      const dt = Math.min(0.033, (now - prev) / 1000);
      prev = now;
      const s = sim.current;
      const mm = live.current;
      const dpr = window.devicePixelRatio || 1;
      const w = c.clientWidth;
      const h = c.clientHeight;
      if (c.width !== Math.round(w * dpr) || c.height !== Math.round(h * dpr)) {
        c.width = Math.round(w * dpr);
        c.height = Math.round(h * dpr);
      }
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      if (playRef.current) {
        s.playT += dt;
        if (now - lastPlaySet > 60) {
          lastPlaySet = now;
          actions.setX(mm.a + (mm.r + 2.5) * Math.sin(s.playT * 0.9));
        }
      }
      for (const k of ['a', 'x', 'r'] as const) {
        const [p, v] = spring(s.disp[k], s.vel[k], mm[k], dt);
        s.disp[k] = p;
        s.vel[k] = v;
      }
      if (s.reflectT > 0) {
        s.reflectT += dt / 0.9;
        if (s.reflectT >= 1) s.reflectT = 0;
      }
      s.flash = Math.max(0, s.flash - dt * 0.7);
      const ds: DrawState = { disp: s.disp, op: mm.op, cx: s.cx, ppu: s.ppu, ghost: s.ghost, reflectT: s.reflectT, flash: s.flash, now };
      draw(ctx, w, h, ds);
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  // pointer: drag x or a (spring follows), else pan; wheel = zoom about the cursor
  const unitAt = (px: number) => {
    const c = cv.current!;
    return sim.current.cx + (px - c.clientWidth / 2) / sim.current.ppu;
  };
  const onDown = (e: React.PointerEvent) => {
    const c = cv.current!;
    c.setPointerCapture(e.pointerId);
    const px = e.nativeEvent.offsetX;
    const s = sim.current;
    const X = (u: number) => c.clientWidth / 2 + (u - s.cx) * s.ppu;
    const mm = live.current;
    const dx = Math.abs(px - X(mm.x));
    const da = Math.abs(px - X(mm.a));
    s.drag = dx < 18 && dx <= da ? 'x' : da < 18 ? 'a' : 'pan';
    s.lastX = px;
    setPlaying(false);
  };
  const onMove = (e: React.PointerEvent) => {
    const s = sim.current;
    if (!s.drag) return;
    const px = e.nativeEvent.offsetX;
    if (s.drag === 'x') actions.setX(unitAt(px));
    else if (s.drag === 'a') actions.setA(unitAt(px));
    else s.cx -= (px - s.lastX) / s.ppu;
    s.lastX = px;
  };
  const onUp = () => {
    sim.current.drag = null;
  };
  useEffect(() => {
    const c = cv.current!;
    const wheel = (e: WheelEvent) => {
      e.preventDefault();
      const s = sim.current;
      const px = e.offsetX;
      const u = s.cx + (px - c.clientWidth / 2) / s.ppu;
      s.ppu = Math.max(6, Math.min(600, s.ppu * Math.exp(-e.deltaY * 0.0015)));
      s.cx = u - (px - c.clientWidth / 2) / s.ppu;
    };
    c.addEventListener('wheel', wheel, { passive: false });
    return () => c.removeEventListener('wheel', wheel);
  }, []);

  const truth = holds(m.x, m.a, m.r, m.op);
  const set = solveAbs(m.a, m.r, m.op);
  const inSet = contains(set, m.x);
  const l = m.last;
  let opTexLine = '';
  if (l) {
    const nm = (v: number) => (Math.round(v * 100) / 100).toString().replace('-', '-');
    if (l.kind === 'add' || l.kind === 'sub') opTexLine = `${l.kind === 'add' ? '+' : '-'}${nm(l.k)}:\\; a' = ${nm(l.result.state.a)},\\; x' = ${nm(l.result.state.x)}\\ (\\text{shift})`;
    else {
      const f = l.result.factor;
      opTexLine = `${l.kind === 'mul' ? '\\times' : '\\div'}(${nm(l.k)}):\\; a' = ${nm(l.result.state.a)},\\; r' = |${nm(f)}|\\,r = ${nm(l.result.state.r)}`;
      if ((l.before.op === '<' || l.before.op === '<=') && l.result.flipped) {
        const lo = l.before.a - l.before.r;
        const hi = l.before.a + l.before.r;
        const ch = multiplyChain({ lo, loOp: l.before.op === '<' ? '<' : '<=', hi, hiOp: l.before.op === '<' ? '<' : '<=' }, f);
        const it = ch.intermediate;
        if (it) opTexLine += `\\quad ${nm(it.left)} ${it.leftOp === '>' ? '\\gt' : '\\ge'} ${nm(f)}x ${it.rightOp === '>' ? '\\gt' : '\\ge'} ${nm(it.right)}\\ \\Rightarrow\\ \\text{signs flip}`;
      } else if (l.result.flipped) opTexLine += `\\quad \\text{region reflects across } 0\\ (\\text{signs flip})`;
    }
  }

  return (
    <div className="nl">
      <div className="nl-head">
        <div className="nl-expr">
          <Tex tex={absTex(m.a, m.r, m.op)} display />
          <div className="nl-sub">
            <Tex tex={unfoldedTex(m.a, m.r, m.op)} /> <span className="sep">·</span> <Tex tex={`x \\in ${formatSetTex(set)}`} />
          </div>
        </div>
        <div className={'badge ' + (truth ? 'ok' : 'bad')}>
          <Tex tex={dTex(m.op)} /> <b>{truth ? 'TRUE' : 'FALSE'}</b>
          <small>{inSet === truth ? 'x ' + (inSet ? '∈' : '∉') + ' solution set' : ''}</small>
        </div>
      </div>
      {opTexLine && (
        <div className={'nl-op' + (l?.result.flipped ? ' flip' : '')} key={l?.id}>
          <Tex tex={opTexLine} />
        </div>
      )}
      <canvas
        ref={cv}
        className="nl-canvas"
        onPointerDown={onDown}
        onPointerMove={onMove}
        onPointerUp={onUp}
        onPointerCancel={onUp}
        aria-label="Interactive number line: drag x or a, wheel to zoom, drag background to pan"
      />
      <div className="dock">
        <label>a <input type="range" min={-10} max={10} step={0.05} value={m.a} onChange={(e) => actions.setA(+e.target.value)} /><output>{m.a.toFixed(2)}</output></label>
        <label>r <input type="range" min={-2} max={10} step={0.05} value={m.r} onChange={(e) => actions.setR(+e.target.value)} /><output>{m.r.toFixed(2)}</output></label>
        <label>x <input type="range" min={-10} max={10} step={0.05} value={m.x} onChange={(e) => actions.setX(+e.target.value)} /><output>{m.x.toFixed(2)}</output></label>
        <label>k <input type="range" min={-5} max={5} step={0.05} value={m.k} onChange={(e) => actions.setK(+e.target.value)} /><output>{m.k.toFixed(2)}</output></label>
        <div className="seg" role="radiogroup" aria-label="relation">
          {OPS.map((o) => (
            <button key={o} className={m.op === o ? 'on' : ''} onClick={() => actions.setOp(o)} role="radio" aria-checked={m.op === o}>
              {opText[o]}
            </button>
          ))}
        </div>
        <div className="seg">
          <button onClick={() => actions.apply('add')}>+ k</button>
          <button onClick={() => actions.apply('sub')}>− k</button>
          <button onClick={() => actions.apply('mul')} disabled={m.k === 0}>× k</button>
          <button onClick={() => actions.apply('div')} disabled={m.k === 0}>÷ k</button>
        </div>
        <div className="seg">
          <button onClick={() => setPlaying((p) => !p)}>{playing ? '❚❚ Pause' : '▶ Play'}</button>
          <button onClick={() => actions.undo()} disabled={!m.history.length}>↶ Undo</button>
          <button onClick={() => { actions.reset(); setPlaying(false); sim.current.cx = 1; sim.current.ppu = 46; }}>Reset</button>
        </div>
      </div>
      <p className="hint" style={{ color: C.text }}>
        Solution set <b>{formatSet(set)}</b>. Cyan bar = solutions, coral = excluded; ○ open (strict), ● closed. A negative <i>k</i> in × or ÷ reflects everything across 0 and flips the signs.
      </p>
    </div>
  );
}
