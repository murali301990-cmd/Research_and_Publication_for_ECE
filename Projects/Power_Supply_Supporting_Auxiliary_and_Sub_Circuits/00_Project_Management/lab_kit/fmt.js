/* number formatting: engineering prefixes, true minus sign */
const FU = (() => {
  const q = (v, d, plus = '') => { const s = Math.abs(v).toFixed(d), z = +s === 0; return (z ? '' : v < 0 ? '−' : plus) + s; }, NP = ['°C', '%', 'rpm', '°', '×', 'dB', '', 'K', '°C/W', 'mV/K', 'min', 'h', 's⁻¹'];
  const pre = (a, u) => { if (NP.includes(u ?? '') || /^[µnmpkM][AVWFHsΩJ]/.test(u ?? '')) return [1, u ?? '']; a = Math.abs(a); if (!(a > 0)) return [1, u]; for (const [k, p] of [[1e-9, 'G'], [1e-6, 'M'], [1e-3, 'k'], [1, ''], [1e3, 'm'], [1e6, 'µ'], [1e9, 'n'], [1e12, 'p']]) { if (k < 1 && a * k >= (u === 'V' && k === 1e-3 ? 9.9995 : 0.99995)) return [k, p + u]; if (k >= 1 && a * k >= (u === 'V' && k === 1 ? 0.0995 : 0.9995)) return [k, p + u]; } return [1e12, 'p' + u]; };
  const f = (v, u, sl) => { if (!isFinite(v)) return '—'; const floor = { V: 5e-6, A: 5e-10, W: 5e-10 }[u] ?? 0; if (Math.abs(v) <= floor) return '0 ' + u; const [k, p] = pre(v, u), x = v * k, a = Math.abs(x), d = sl ? (a >= 100 || Math.abs(x - Math.round(x)) < 1e-6 ? 0 : a >= 10 ? 1 : 2) : p === '°C' || p === 'rpm' ? (p === 'rpm' ? 0 : 1) : a >= 1000 ? 0 : a >= 100 ? 1 : a >= 10 ? 2 : 3; return q(x, d) + (p === '°' || p === '%' || p === '×' || p === '' ? p : ' ' + p); };
  return Object.assign(f, { q, pre });
})();
/* LaTeX numbers */
const TX = (v, u, d) => { const [k, p] = FU.pre(v, u), x = v * k, a = Math.abs(x); return (x < 0 ? '-' : '') + a.toFixed(d ?? (a >= 100 ? 1 : a >= 10 ? 2 : a >= 1 ? 2 : 3)) + (p ? '\\,\\text{' + p.replace('µ', '}\\mu\\text{').replace('Ω', '}\\Omega\\text{').replace('°', '}^\\circ\\text{').replace('%', '\\%') + '}' : ''); };
/* pass / warn / fail entry for the check list */
const CK = (ok, t, warn) => [ok ? 'ok' : warn ? 'wn' : 'no', t], CL = (v, a, b) => Math.min(b, Math.max(a, v));
