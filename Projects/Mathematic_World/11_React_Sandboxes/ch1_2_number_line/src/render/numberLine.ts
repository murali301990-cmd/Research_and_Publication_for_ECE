/** Canvas renderer for tab 1 (dark navy number line). Pure drawing: all state comes in through DrawState. */
import { type Op, type SolutionSet, complement, formatNumber, solveAbs } from '../logic/solver';

export const C = { bg: '#0B1020', grid: '#18223A', axis: '#2A3A5E', text: '#8FA0C8', cyan: '#22D3EE', amber: '#F59E0B', coral: '#FB7185' };

export interface Ghost {
  a0: number;
  x0: number;
  a1: number;
  x1: number;
  label: string;
  t0: number;
}
export interface DrawState {
  disp: { a: number; x: number; r: number };
  op: Op;
  cx: number;
  ppu: number;
  ghost: Ghost | null;
  reflectT: number; // 0..1 progress of a reflection (0 = none)
  flash: number; // 0..1 amber flash after a sign flip
  now: number;
}

export function niceStep(raw: number): number {
  const p = Math.pow(10, Math.floor(Math.log10(raw)));
  for (const m of [1, 2, 5, 10]) if (m * p >= raw) return m * p;
  return 10 * p;
}
const fmt = (v: number) => formatNumber(v);

function arrow(ctx: CanvasRenderingContext2D, x0: number, y0: number, x1: number, y1: number, col: string) {
  ctx.strokeStyle = col;
  ctx.fillStyle = col;
  ctx.lineWidth = 2.5;
  ctx.beginPath();
  ctx.moveTo(x0, y0);
  ctx.lineTo(x1, y1);
  ctx.stroke();
  const t = Math.atan2(y1 - y0, x1 - x0);
  ctx.beginPath();
  ctx.moveTo(x1, y1);
  ctx.lineTo(x1 - 10 * Math.cos(t - 0.4), y1 - 10 * Math.sin(t - 0.4));
  ctx.lineTo(x1 - 10 * Math.cos(t + 0.4), y1 - 10 * Math.sin(t + 0.4));
  ctx.closePath();
  ctx.fill();
}

function bars(ctx: CanvasRenderingContext2D, set: SolutionSet, X: (u: number) => number, y: number, w: number, col: string, glow: number, width: number) {
  ctx.save();
  ctx.strokeStyle = col;
  ctx.lineWidth = width;
  ctx.lineCap = 'butt';
  ctx.shadowColor = col;
  ctx.shadowBlur = glow;
  for (const i of set) {
    const x0 = i.lo === -Infinity ? -20 : X(i.lo);
    const x1 = i.hi === Infinity ? w + 20 : X(i.hi);
    if (i.lo === i.hi) continue;
    ctx.beginPath();
    ctx.moveTo(Math.max(-20, x0), y);
    ctx.lineTo(Math.min(w + 20, x1), y);
    ctx.stroke();
  }
  ctx.restore();
}

function endpoint(ctx: CanvasRenderingContext2D, px: number, y: number, closed: boolean, col: string) {
  ctx.save();
  ctx.shadowColor = col;
  ctx.shadowBlur = 14;
  ctx.lineWidth = 3;
  ctx.strokeStyle = col;
  ctx.fillStyle = closed ? col : C.bg;
  ctx.beginPath();
  ctx.arc(px, y, 8, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.restore();
}

export function draw(ctx: CanvasRenderingContext2D, w: number, h: number, s: DrawState) {
  const { a, x, r } = s.disp;
  const X = (u: number) => w / 2 + (u - s.cx) * s.ppu;
  const axisY = Math.round(h * 0.58);
  const lift = Math.sin(Math.PI * Math.min(1, s.reflectT)) * 70 * (s.reflectT > 0 ? 1 : 0);

  ctx.fillStyle = C.bg;
  ctx.fillRect(0, 0, w, h);

  // grid
  ctx.lineWidth = 1;
  ctx.strokeStyle = C.grid;
  for (let y = axisY % 48; y < h; y += 48) {
    ctx.beginPath();
    ctx.moveTo(0, y);
    ctx.lineTo(w, y);
    ctx.stroke();
  }
  const step = niceStep(64 / s.ppu);
  const u0 = Math.floor((s.cx - w / 2 / s.ppu) / step) * step;
  ctx.font = '12px "Cascadia Mono", Consolas, monospace';
  ctx.textAlign = 'center';
  for (let u = u0; X(u) < w + 20; u += step) {
    const px = X(u);
    ctx.strokeStyle = Math.abs(u) < step / 1e3 ? '#2E4170' : C.grid;
    ctx.lineWidth = Math.abs(u) < step / 1e3 ? 2 : 1;
    ctx.beginPath();
    ctx.moveTo(px, 0);
    ctx.lineTo(px, h);
    ctx.stroke();
    ctx.fillStyle = C.text;
    ctx.fillText(fmt(Math.round(u / step) * step), px, axisY + 30);
  }
  // axis
  ctx.strokeStyle = C.axis;
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(0, axisY);
  ctx.lineTo(w, axisY);
  ctx.stroke();

  // reflection mirror line
  if (s.flash > 0.01) {
    ctx.save();
    ctx.strokeStyle = `rgba(245,158,11,${s.flash})`;
    ctx.lineWidth = 3;
    ctx.setLineDash([8, 8]);
    ctx.shadowColor = C.amber;
    ctx.shadowBlur = 18 * s.flash;
    ctx.beginPath();
    ctx.moveTo(X(0), 20);
    ctx.lineTo(X(0), h - 20);
    ctx.stroke();
    ctx.restore();
  }

  // solution + excluded bars
  const set = solveAbs(a, r, s.op);
  bars(ctx, complement(set), X, axisY, w, 'rgba(251,113,133,0.55)', 0, 6);
  bars(ctx, set, X, axisY, w, C.cyan, 16, 8);
  for (const i of set) {
    if (i.lo === i.hi) endpoint(ctx, X(i.lo), axisY - lift * 0.3, true, C.cyan);
    else {
      if (i.lo !== -Infinity) endpoint(ctx, X(i.lo), axisY - lift * 0.3, i.loClosed, C.cyan);
      if (i.hi !== Infinity) endpoint(ctx, X(i.hi), axisY - lift * 0.3, i.hiClosed, C.cyan);
    }
  }

  // radius arcs a-r and a+r (below the axis)
  if (r > 0) {
    ctx.save();
    ctx.strokeStyle = C.amber;
    ctx.fillStyle = C.amber;
    ctx.lineWidth = 2;
    ctx.setLineDash([6, 6]);
    for (const sgn of [-1, 1]) {
      const px = X(a + sgn * r);
      const mid = (X(a) + px) / 2;
      const rx = Math.abs(px - X(a)) / 2;
      ctx.beginPath();
      ctx.ellipse(mid, axisY + 6, Math.max(1, rx), 38, 0, 0, Math.PI);
      ctx.stroke();
      ctx.setLineDash([]);
      ctx.textAlign = 'center';
      ctx.font = '13px "Cascadia Mono", Consolas, monospace';
      ctx.fillText(`a${sgn < 0 ? '−' : '+'}r = ${fmt(a + sgn * r)}`, mid, axisY + 66);
      ctx.setLineDash([6, 6]);
    }
    ctx.restore();
  }

  // caliper |x-a| (above the axis)
  {
    const pa = X(a);
    const px = X(x);
    const mid = (pa + px) / 2;
    const rx = Math.max(1, Math.abs(px - pa) / 2);
    const ry = Math.min(70, 24 + rx * 0.25);
    ctx.save();
    ctx.strokeStyle = C.amber;
    ctx.shadowColor = C.amber;
    ctx.shadowBlur = 14;
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.ellipse(mid, axisY - 12 - lift, rx, ry, 0, Math.PI, Math.PI * 2);
    ctx.stroke();
    ctx.restore();
    ctx.fillStyle = C.amber;
    ctx.font = 'bold 14px "Cascadia Mono", Consolas, monospace';
    ctx.textAlign = 'center';
    ctx.fillText(`|x − a| = ${fmt(Math.abs(x - a))}`, mid, axisY - 12 - ry - lift - 10);
  }

  // operation ghost arrows (cyan vectors old -> new)
  if (s.ghost) {
    const age = (s.now - s.ghost.t0) / 1800;
    if (age < 1) {
      ctx.save();
      ctx.globalAlpha = 1 - age * age;
      const ay = axisY + 112;
      for (const [u0g, u1g, lab, dy] of [
        [s.ghost.a0, s.ghost.a1, 'a', 0],
        [s.ghost.x0, s.ghost.x1, 'x', 22],
      ] as [number, number, string, number][]) {
        arrow(ctx, X(u0g), ay + dy, X(u1g), ay + dy, C.cyan);
        ctx.fillStyle = C.cyan;
        ctx.font = '12px "Cascadia Mono", Consolas, monospace';
        ctx.textAlign = 'left';
        ctx.fillText(lab + ' ' + s.ghost.label, Math.min(X(u0g), X(u1g)) + 4, ay + dy - 6);
      }
      ctx.restore();
    }
  }

  // markers
  ctx.save();
  ctx.shadowColor = C.cyan;
  ctx.shadowBlur = 22;
  ctx.fillStyle = C.cyan;
  ctx.beginPath();
  ctx.arc(X(x), axisY - lift * 0.6, 11, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
  ctx.fillStyle = '#E6F7FF';
  ctx.font = 'bold 14px system-ui';
  ctx.textAlign = 'center';
  ctx.fillText('x', X(x), axisY - lift * 0.6 + 5);
  ctx.save();
  ctx.strokeStyle = C.amber;
  ctx.fillStyle = C.bg;
  ctx.lineWidth = 3;
  ctx.shadowColor = C.amber;
  ctx.shadowBlur = 14;
  ctx.beginPath();
  ctx.arc(X(a), axisY - lift * 0.6, 11, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.restore();
  ctx.fillStyle = C.amber;
  ctx.fillText('a', X(a), axisY - lift * 0.6 + 5);
}
