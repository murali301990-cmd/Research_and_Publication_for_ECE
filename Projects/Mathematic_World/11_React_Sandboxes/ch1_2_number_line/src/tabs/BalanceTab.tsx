import { useEffect, useMemo, useRef, useState } from 'react';
import { Tex } from '../components/Tex';
import { type BothKind, type Eq, type Expr, applyBoth, centre, eqTex, imbalance, solveEq, statementHolds, val } from '../logic/balance';
import { formatNumber, formatSetTex, type SolutionSet } from '../logic/solver';

const lin = (p: number, q: number, rel: Eq['rel'], c: number): Eq => ({ lhs: { s: 1, abs: false, p, q, t: 0 }, rel, c });
const ab = (s: number, p: number, q: number, t: number, rel: Eq['rel'], c: number): Eq => ({ lhs: { s, abs: true, p, q, t }, rel, c });
const PRESETS: { id: string; label: string; eq: Eq }[] = [
  { id: 'p1', label: '2x + 1 = 7', eq: lin(2, 1, '=', 7) },
  { id: 'p2', label: '−2x + 3 < 9', eq: lin(-2, 3, '<', 9) },
  { id: 'p3', label: '|x − 1| ≤ 3', eq: ab(1, 1, -1, 0, '<=', 3) },
  { id: 'p4', label: '−2|x − 1| + 4 > −2', eq: ab(-2, 1, -1, 4, '>', -2) },
  { id: 'p5', label: '3x − 5 ≥ 4', eq: lin(3, -5, '>=', 4) },
];

interface Step {
  tex: string;
  note?: string;
  flip?: boolean;
}
const n2 = (v: number) => formatNumber(Math.round(v * 1e4) / 1e4);

// ---------- blocks ----------
interface Blk {
  kind: 'x' | 'unit' | 'abs';
  neg: boolean;
  label: string;
  w: number;
}
const BH = 26;
function unitBlocks(v: number): Blk[] {
  if (Math.abs(v) < 1e-9) return [];
  if (Number.isInteger(v) && Math.abs(v) <= 10) return Array.from({ length: Math.abs(v) }, () => ({ kind: 'unit' as const, neg: v < 0, label: '1', w: 26 }));
  return [{ kind: 'unit', neg: v < 0, label: n2(Math.abs(v)), w: 54 }];
}
function lhsBlocks(e: Expr): Blk[] {
  if (e.abs) {
    const inner = `${e.p === 1 ? '' : e.p === -1 ? '−' : n2(e.p)}x${e.q === 0 ? '' : e.q > 0 ? '+' + n2(e.q) : '−' + n2(-e.q)}`;
    const sc = e.s === 1 ? '' : e.s === -1 ? '−' : n2(e.s);
    return [{ kind: 'abs', neg: false, label: `${sc}|${inner}|`, w: 112 }, ...unitBlocks(e.t)];
  }
  const nx = Math.round(Math.abs(e.p));
  const xs: Blk[] =
    e.p === 0
      ? []
      : Math.abs(e.p - Math.round(e.p)) > 1e-6 || nx > 7
        ? [{ kind: 'x', neg: e.p < 0, label: `${n2(Math.abs(e.p))}x`, w: 78 }]
        : Array.from({ length: nx }, () => ({ kind: 'x' as const, neg: e.p < 0, label: 'x', w: 38 }));
  return [...xs, ...unitBlocks(e.q)];
}

function Pan({ blocks, opId }: { blocks: Blk[]; opId: number }) {
  // flow layout, bottom-up rows, centred
  const rows: Blk[][] = [[]];
  let w = 0;
  for (const b of blocks) {
    if (w + b.w > 150 && rows[rows.length - 1].length) {
      rows.push([]);
      w = 0;
    }
    rows[rows.length - 1].push(b);
    w += b.w + 4;
  }
  return (
    <g>
      <path d="M-86 0 L86 0 L70 14 L-70 14 Z" fill="url(#metal)" stroke="#6B7686" />
      {rows.map((row, ri) => {
        const total = row.reduce((s, b) => s + b.w + 4, -4);
        let x = -total / 2;
        return row.map((b, bi) => {
          const bx = x;
          x += b.w + 4;
          const col = b.kind === 'unit' ? '#F59E0B' : '#22D3EE';
          const y = -(ri + 1) * (BH + 4) + 2;
          return (
            <g key={`${opId}-${ri}-${bi}`} className="pop" style={{ animationDelay: `${(ri * 3 + bi) * 28}ms` }}>
              <rect x={bx} y={y} width={b.w} height={BH} rx={5} fill={b.neg ? 'transparent' : col + '33'} stroke={col} strokeWidth={2} strokeDasharray={b.neg ? '5 3' : undefined} filter="url(#glow)" />
              <text x={bx + b.w / 2} y={y + BH / 2 + 5} textAnchor="middle" fontSize={b.kind === 'abs' ? 13 : 14} fill={col} fontWeight={700}>
                {b.neg ? '−' : ''}
                {b.label}
              </text>
            </g>
          );
        });
      })}
    </g>
  );
}

// ---------- number line ----------
const U = 34;
const LX = (u: number) => 400 + u * U;
function NumberLine({ set, x, c0, mirror, absMode }: { set: SolutionSet; x: number; c0: number; mirror: boolean; absMode: boolean }) {
  const ticks = Array.from({ length: 23 }, (_, i) => i - 11);
  const ly = 84;
  const clampU = (v: number) => Math.max(-11.6, Math.min(11.6, v));
  return (
    <svg viewBox="0 0 800 170" className="bal-nl" role="img" aria-label="synced number line">
      <line x1={20} x2={780} y1={ly} y2={ly} stroke="#8B95A7" strokeWidth={2} />
      <line x1={400} x2={400} y1={10} y2={160} stroke="#F59E0B55" strokeDasharray="4 5" />
      {/* magnitude bars: negatives fold up and across 0 when mirror is on */}
      {ticks
        .filter((u) => u !== 0)
        .map((u) => {
          const h = Math.abs(u) * 4.6;
          const neg = u < 0;
          const shift = neg && mirror ? 2 * Math.abs(u) * U : 0;
          return (
            <rect
              key={u}
              className="fold"
              x={LX(u) - 6}
              y={ly - h}
              width={12}
              height={h}
              rx={2}
              fill={neg ? (mirror ? '#F59E0B' : '#FB7185') : '#F59E0B'}
              opacity={mirror ? 0.85 : 0.35}
              style={{ transformOrigin: `${LX(u)}px ${ly}px`, transform: `translateX(${shift}px) scaleY(${neg && !mirror ? -1 : 1})` }}
            />
          );
        })}
      {ticks.map((u) => (
        <g key={'t' + u}>
          <line x1={LX(u)} x2={LX(u)} y1={ly - 5} y2={ly + 5} stroke="#8B95A7" />
          <text x={LX(u)} y={ly + 22} textAnchor="middle" fontSize={11} fill="#8B95A7">
            {u}
          </text>
        </g>
      ))}
      {/* solution set */}
      {set.map((i, k) => {
        const x0 = LX(i.lo === -Infinity ? -11.8 : clampU(i.lo));
        const x1 = LX(i.hi === Infinity ? 11.8 : clampU(i.hi));
        return (
          <g key={k} filter="url(#glow)">
            {i.lo !== i.hi && <line x1={x0} x2={x1} y1={ly} y2={ly} stroke="#22D3EE" strokeWidth={7} strokeLinecap="butt" />}
            {i.lo !== -Infinity && i.lo >= -11.6 && <circle cx={LX(i.lo)} cy={ly} r={7} fill={i.loClosed ? '#22D3EE' : '#141820'} stroke="#22D3EE" strokeWidth={3} />}
            {i.hi !== Infinity && i.hi <= 11.6 && <circle cx={LX(i.hi)} cy={ly} r={7} fill={i.hiClosed ? '#22D3EE' : '#141820'} stroke="#22D3EE" strokeWidth={3} />}
          </g>
        );
      })}
      {/* distance from the centre: |x - c0| and its mirror */}
      {absMode || true ? (
        <g>
          {(() => {
            const a = LX(clampU(c0));
            const b = LX(clampU(x));
            const m = LX(clampU(2 * c0 - x));
            return (
              <>
                <path d={`M${a} ${ly - 14} Q${(a + b) / 2} ${ly - 14 - Math.min(46, Math.abs(b - a) / 3 + 8)} ${b} ${ly - 14}`} stroke="#F59E0B" strokeWidth={2.5} fill="none" />
                <path d={`M${a} ${ly - 14} Q${(a + m) / 2} ${ly - 14 - Math.min(46, Math.abs(m - a) / 3 + 8)} ${m} ${ly - 14}`} stroke="#F59E0B77" strokeWidth={2} strokeDasharray="4 4" fill="none" />
                <text x={(a + b) / 2} y={ly - 66} textAnchor="middle" fontSize={12} fill="#F59E0B">
                  |x{c0 === 0 ? '' : ' − ' + n2(c0)}| = {n2(Math.abs(x - c0))}
                </text>
              </>
            );
          })()}
        </g>
      ) : null}
      <circle className="mk" cx={LX(clampU(x))} cy={ly} r={9} fill="#22D3EE" filter="url(#glow)" />
      <text x={LX(clampU(x))} y={ly + 4} textAnchor="middle" fontSize={11} fontWeight={700} fill="#04222B">
        x
      </text>
    </svg>
  );
}

// ---------- main tab ----------
export function BalanceTab() {
  const [preset, setPreset] = useState('p1');
  const [eq, setEq] = useState<Eq>(PRESETS[0].eq);
  const [x, setX] = useState(0);
  const [k, setK] = useState(2);
  const [mirror, setMirror] = useState(false);
  const [opId, setOpId] = useState(0);
  const [steps, setSteps] = useState<Step[]>([{ tex: eqTex(PRESETS[0].eq) }]);
  const [hist, setHist] = useState<{ eq: Eq; steps: Step[] }[]>([]);
  const [flash, setFlash] = useState(0);

  const set = useMemo(() => solveEq(eq), [eq]);
  const L = val(eq.lhs, x);
  const diff = imbalance(eq, x);
  const holds = statementHolds(eq, x);
  const rel: '>' | '=' | '<' = Math.abs(diff) < 1e-9 ? '=' : diff > 0 ? '>' : '<';

  // ---- spring-damped beam, driven imperatively at 60 fps ----
  const beam = useRef<SVGGElement>(null);
  const panL = useRef<SVGGElement>(null);
  const panR = useRef<SVGGElement>(null);
  const needle = useRef<SVGGElement>(null);
  const strings = useRef<(SVGLineElement | null)[]>([]);
  const target = useRef(0);
  target.current = 18 * Math.tanh(-diff / 6);
  useEffect(() => {
    let raf = 0;
    let prev = performance.now();
    let th = 0;
    let om = 0;
    const PX = 400;
    const PY = 150;
    const HALF = 270;
    const P = 128;
    const loop = (now: number) => {
      const dt = Math.min(0.03, (now - prev) / 1000);
      prev = now;
      const K = 70;
      const D = 6.2; // damping ratio ~0.37: a visible, decaying wobble
      om += (-K * (th - target.current) - D * om) * dt;
      th += om * dt;
      const r = (th * Math.PI) / 180;
      const lx = PX - HALF * Math.cos(r);
      const ly = PY - HALF * Math.sin(r);
      const rx = PX + HALF * Math.cos(r);
      const ry = PY + HALF * Math.sin(r);
      beam.current?.setAttribute('transform', `rotate(${th} ${PX} ${PY})`);
      panL.current?.setAttribute('transform', `translate(${lx} ${ly + P})`);
      panR.current?.setAttribute('transform', `translate(${rx} ${ry + P})`);
      needle.current?.setAttribute('transform', `rotate(${th * 3.2})`);
      const s = strings.current;
      const set4 = (i: number, x1: number, y1: number, x2: number, y2: number) => {
        const el = s[i];
        if (!el) return;
        el.setAttribute('x1', String(x1));
        el.setAttribute('y1', String(y1));
        el.setAttribute('x2', String(x2));
        el.setAttribute('y2', String(y2));
      };
      set4(0, lx, ly, lx - 70, ly + P);
      set4(1, lx, ly, lx + 70, ly + P);
      set4(2, rx, ry, rx - 70, ry + P);
      set4(3, rx, ry, rx + 70, ry + P);
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  const apply = (kind: BothKind) => {
    try {
      const r = applyBoth(eq, kind, k);
      const sym = { add: '+', sub: '−', mul: '×', div: '÷' }[kind];
      const note = `${sym} ${n2(k)} on both sides` + (r.flipped ? ' · k < 0 so the sign flips' : '');
      const next = [...steps, { tex: eqTex(r.eq), note, flip: r.flipped }];
      setHist([...hist, { eq, steps }]);
      setEq(r.eq);
      setSteps(next);
      setOpId((v) => v + 1);
      if (r.flipped) {
        setFlash((v) => v + 1);
      }
    } catch {
      /* multiply or divide by zero is disabled in the UI */
    }
  };
  const choose = (id: string) => {
    const p = PRESETS.find((q) => q.id === id)!;
    setPreset(id);
    setEq(p.eq);
    setSteps([{ tex: eqTex(p.eq) }]);
    setHist([]);
    setOpId((v) => v + 1);
  };
  const undo = () => {
    const h = hist[hist.length - 1];
    if (!h) return;
    setEq(h.eq);
    setSteps(h.steps);
    setHist(hist.slice(0, -1));
    setOpId((v) => v + 1);
  };

  const lastFlip = steps[steps.length - 1]?.flip;
  const lit = (r: string) => (rel === r ? 'lit' : '');

  return (
    <div className="bal">
      <div className="bal-main">
        <div className="bal-stmt">
          <Tex tex={eqTex(eq)} display />
          <span className={'bal-led ' + (holds ? 'ok' : 'bad')}>{holds ? 'TRUE' : 'FALSE'} at x = {n2(x)}</span>
          <span className="bal-sol">
            <Tex tex={`x \\in ${formatSetTex(set)}`} />
          </span>
        </div>
        <svg viewBox="0 0 800 470" className="bal-svg" role="img" aria-label="mechanical balance scale">
          <defs>
            <linearGradient id="metal" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0" stopColor="#D9DEE6" />
              <stop offset=".45" stopColor="#8E97A6" />
              <stop offset=".55" stopColor="#B4BCC9" />
              <stop offset="1" stopColor="#5C6575" />
            </linearGradient>
            <filter id="glow" x="-30%" y="-30%" width="160%" height="160%">
              <feGaussianBlur stdDeviation="2.2" result="b" />
              <feMerge>
                <feMergeNode in="b" />
                <feMergeNode in="SourceGraphic" />
              </feMerge>
            </filter>
          </defs>
          {/* fulcrum */}
          <path d="M400 150 L346 440 L454 440 Z" fill="url(#metal)" stroke="#4A5362" />
          <rect x={300} y={436} width={200} height={14} rx={4} fill="url(#metal)" stroke="#4A5362" />
          {/* strings */}
          {[0, 1, 2, 3].map((i) => (
            <line key={i} ref={(el) => { strings.current[i] = el; }} stroke="#9AA4B5" strokeWidth={2} />
          ))}
          {/* beam */}
          <g ref={beam}>
            <rect x={130} y={142} width={540} height={16} rx={8} fill="url(#metal)" stroke="#4A5362" />
            {Array.from({ length: 26 }, (_, i) => (
              <line key={i} x1={150 + i * 20} x2={150 + i * 20} y1={145} y2={155} stroke="#ffffff22" />
            ))}
            <circle cx={130} cy={150} r={7} fill="#3B4351" stroke="#9AA4B5" />
            <circle cx={670} cy={150} r={7} fill="#3B4351" stroke="#9AA4B5" />
          </g>
          {/* pans */}
          <g ref={panL}>
            <Pan blocks={lhsBlocks(eq.lhs)} opId={opId} />
            <text y={34} textAnchor="middle" fontSize={13} fill="#22D3EE">LHS = {n2(L)}</text>
          </g>
          <g ref={panR}>
            <Pan blocks={unitBlocks(eq.c)} opId={opId} />
            <text y={34} textAnchor="middle" fontSize={13} fill="#F59E0B">RHS = {n2(eq.c)}</text>
          </g>
          {/* tilt dial: < = > */}
          <g transform="translate(400 150)">
            <circle r={40} fill="#1B2230" stroke="url(#metal)" strokeWidth={4} />
            <g key={flash} className={lastFlip ? 'dialflash' : ''}>
              <text x={-24} y={-8} textAnchor="middle" fontSize={20} className={'sym ' + lit('>')}>&gt;</text>
              <text x={0} y={-17} textAnchor="middle" fontSize={20} className={'sym ' + lit('=')}>=</text>
              <text x={24} y={-8} textAnchor="middle" fontSize={20} className={'sym ' + lit('<')}>&lt;</text>
            </g>
            <g ref={needle}>
              <line y1={14} y2={-6} stroke="#F59E0B" strokeWidth={3} strokeLinecap="round" />
            </g>
            <circle r={5} fill="#D9DEE6" />
          </g>
        </svg>
        <div className="bal-nlwrap">
          <NumberLine set={set} x={x} c0={centre(eq.lhs)} mirror={mirror} absMode={eq.lhs.abs} />
        </div>
      </div>
      <aside className="bal-side">
        <h3>Statement</h3>
        <select value={preset} onChange={(e) => choose(e.target.value)} aria-label="preset">
          {PRESETS.map((p) => (
            <option key={p.id} value={p.id}>{p.label}</option>
          ))}
        </select>
        <h3>Apply to both sides</h3>
        <label className="val">
          value
          <input type="number" step="0.5" value={k} onChange={(e) => setK(+e.target.value)} />
        </label>
        <div className="bal-ops">
          <button onClick={() => apply('add')}>+ c</button>
          <button onClick={() => apply('sub')}>− c</button>
          <button onClick={() => apply('mul')} disabled={k === 0}>× k</button>
          <button onClick={() => apply('div')} disabled={k === 0}>÷ k</button>
        </div>
        <p className="mut">Use a negative value with × or ÷ to see the inequality flip.</p>
        <label className="tog">
          <input type="checkbox" checked={mirror} onChange={(e) => setMirror(e.target.checked)} /> Absolute-value mirror (fold negatives)
        </label>
        <label className="val">
          test x
          <input type="range" min={-10} max={10} step={0.1} value={x} onChange={(e) => setX(+e.target.value)} />
          <output>{n2(x)}</output>
        </label>
        <div className="bal-ops">
          <button onClick={undo} disabled={!hist.length}>↶ Undo</button>
          <button onClick={() => choose(preset)}>Reset</button>
        </div>
        <h3>Steps</h3>
        <ol className="steps">
          {steps.map((s, i) => (
            <li key={i} className={s.flip ? 'flip' : ''}>
              <b>{i}</b>
              <span>
                <Tex tex={s.tex} />
                {s.note && <small>{s.flip ? '⟲ ' : ''}{s.note}</small>}
              </span>
            </li>
          ))}
        </ol>
      </aside>
    </div>
  );
}
