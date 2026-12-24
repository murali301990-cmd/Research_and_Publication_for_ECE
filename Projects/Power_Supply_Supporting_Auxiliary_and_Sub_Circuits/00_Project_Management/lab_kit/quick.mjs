// node quick.mjs 130 131 : one solve per preset and fault with its time, before the full check is worth running
import { pathToFileURL, fileURLToPath } from 'node:url'; import path from 'node:path';
const { load } = await import(pathToFileURL(path.join(path.dirname(fileURLToPath(import.meta.url)), 'build.mjs')).href);
for (const n of process.argv.slice(2)) { const { LAB } = load(n); let tot = 0;
  for (const [id, , o] of LAB.pre) for (const fault of id === LAB.pre[0][0] ? ['normal', 'open', 'short'] : ['normal']) { const t0 = Date.now(), p = { ...LAB.P0, ...o, fault }; let m; try { const s = LAB.sim(p); m = s.t.length + ' points'; for (const c of LAB.verify(s, p) || []) if (id === LAB.pre[0][0]) m += ` | ${c[0]} ${(+c[1]).toPrecision(4)}/${(+c[2]).toPrecision(4)}`; } catch (e) { m = 'ERROR ' + e.message; } const d = Date.now() - t0; tot += d; console.log(`#${n} ${id}/${fault} ${d} ms ${m}`); if (tot > 15000) { console.log('too slow, stopped'); break; } } }
