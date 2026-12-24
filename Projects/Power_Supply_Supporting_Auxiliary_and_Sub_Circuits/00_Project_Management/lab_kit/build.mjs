/* node build.mjs 107 108 ...   Assembles one self-contained HTML file per circuit into both sandbox folders. */
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url'; import { Sch } from './sym.mjs';
export const DIR = path.dirname(fileURLToPath(import.meta.url)), ROOT = path.resolve(DIR, '../../../..'), rd = f => fs.readFileSync(path.join(DIR, f), 'utf8').replace(/\r\n/g, '\n');
export const OUT = [path.join(ROOT, '08_Interactive_Sandboxes'), path.join(DIR, '../../09_Interactive_Sandboxes')];
export function load(n) {
  const [run, sch] = rd(`labs/${n}.js`).split('//@@SCH\n'); if (!sch) throw new Error('no schematic part in ' + n);
  const lib = rd('solver.js') + rd('fmt.js'), LAB = new Function(lib + run + ';return LAB;')(), h = Sch(); new Function('h', sch)(h); const S = h.done();
  return { n, run, LAB, S, Ckt: new Function(lib + ';return {Ckt, WV, FU, TX}')() };
}
export function build(n) {
  const { run, LAB, S } = load(n), vb = LAB.vb || '-24 2 752 348', strip = s => s.replace(/^\s*\/\/.*\n/gm, '').trimEnd();
  const svg = S.svg.replace('@@LANES@@', '<g id="lanes"></g>') + '<g id="guides"></g><g id="nbs"></g><g id="tps"></g><g id="flow"></g><g id="prs"></g>', uses = /Ckt\(/.test(run);
  const wv = rd('solver.js').slice(rd('solver.js').indexOf('/* helpers for waveforms'));
  const html = rd('head.html').replaceAll('{{TITLE}}', LAB.title).replace('{{VB}}', vb).replace('{{SVG}}', () => svg) + '<script>\n' + (uses ? rd('solver.js') : wv).trimEnd() + '\n' + rd('fmt.js').trimEnd() + '\n' + strip(run) + '\n\n' + rd('engine.js').trimEnd() + '\n</script>\n</body>\n</html>\n';
  new Function(html.split('<script>\n')[1].split('</script>')[0]); for (const d of OUT) fs.writeFileSync(path.join(d, LAB.file + '.html'), html); return { file: LAB.file, kb: Math.round(html.length / 1024) };
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) for (const n of process.argv.slice(2)) console.log(n, build(n));
