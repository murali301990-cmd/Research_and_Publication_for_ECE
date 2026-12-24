"""python register.py 107 108 ...   Registers built labs in the project TOC, sandboxes_index.json, the roadmap table and the Workbench TOC. Safe to run again."""
import json, os, re, subprocess, sys
K = os.path.dirname(os.path.abspath(__file__)); P = os.path.dirname(os.path.dirname(K)); ROOT = os.path.dirname(os.path.dirname(P))
CATS = [(104, 107, 7, 'Synchronous Rectification, Resonant Tanks & Fast Transients'), (108, 121, 8, 'PFC, AC Line, Three-Phase & DC-Link Circuits'), (122, 136, 9, 'Soft Switching, Multilevel & Coupled-Magnetics Stages'), (137, 149, 10, 'Advanced Gate Drive & Paralleled Devices'), (150, 166, 11, 'Isolated Sensing, Digital Control & Telemetry'), (167, 180, 12, 'Thermal, Safety Monitoring & Backup Energy')]
rd = lambda p: open(p, encoding='utf-8', newline='').read()
def wr(p, s): open(p, 'w', encoding='utf-8', newline='').write(s)
def meta(chs):
    js = "import('file:///%s').then(({load})=>console.log(JSON.stringify(process.argv.slice(1).map(n=>{const {LAB}=load(n);return {ch:LAB.ch,no:LAB.no,title:LAB.title,file:LAB.file+'.html',key:LAB.key,eq:LAB.eqs(LAB.sim({...LAB.P0,fault:'normal'}),{...LAB.P0,fault:'normal'}).length}}))))" % os.path.join(K, 'build.mjs').replace('\\', '/')
    return json.loads(subprocess.run(['node', '-e', js, *chs], capture_output=True, text=True, encoding='utf-8', check=True).stdout)
def main():
    M = sorted(meta(sys.argv[1:]), key=lambda m: m['no']); pt = P + '/00_Project_Management/TOC.md'; pj = P + '/00_Project_Management/sandboxes_index.json'; pr = P + '/08_Study_and_Important_Notes/PowerSupply_Aux_Protection_SubCircuits_Chapter_RevA.md'
    sj = rd(pj); nj = '\r\n' if '\r\n' in sj else '\n'; d = json.loads(sj); key = [k for k, v in d.items() if isinstance(v, list) and v and 'serial' in v[0]][0]; have = {x['serial'] for x in d[key]}; road = rd(pr).split('\n')
    for m in M:
        a, b, n, cat = next(c for c in CATS if c[0] <= m['no'] <= c[1]); s3 = '%03d' % m['no']
        for f in (P + '/09_Interactive_Sandboxes/', ROOT + '/08_Interactive_Sandboxes/'): assert os.path.exists(f + m['file']), m['file']
        if s3 in have: continue
        assert '%03d' % (m['no'] - 1) in {x['serial'] for x in d[key]}, 'gap before ' + s3; assert m['title'].startswith('%d. ' % m['no'])
        d[key].append({'serial': s3, 'orig_ch': m['ch'], 'title': m['title'].split('. ', 1)[1], 'display_title': m['title'], 'filename': m['file'], 'rel_path': '09_Interactive_Sandboxes/' + m['file'], 'category': 'Category %d: %s' % (n, cat), 'key_equations': m['key'], 'equation_count': m['eq'], 'status': 'Ready / Telemetry Active', 'has_wb_report': True})
        i = [k for k, x in enumerate(road) if x.startswith('| %d |' % m['ch'])]; assert len(i) == 1; road[i[0]] = road[i[0]].replace('Not started', 'Built (%s)' % m['file'])
    L = d[key]; last = int(L[-1]['serial']); assert last == len(L), (last, len(L)); d['total_sandboxes'] = len(L); d['numbering_scheme'] = re.sub(r'001-\d{3}', '001-%03d' % last, d['numbering_scheme'])
    for a, b, n, cat in CATS:
        q = [x for x in L if x['category'] == 'Category %d: %s' % (n, cat)]
        if not q: continue
        c = [x for x in d['categories'] if x['name'] == q[0]['category']]
        if not c: c = [{**{k: None for k in d['categories'][-1]}, 'name': q[0]['category']}]; d['categories'].append(c[0])
        c[0]['range'] = q[0]['serial'] if len(q) == 1 else q[0]['serial'] + '-' + q[-1]['serial']; c[0]['count'] = len(q)
    assert not any(v is None for c in d['categories'] for v in c.values()), d['categories'][-1]
    s = rd(pt); nl = '\r\n' if '\r\n' in s else '\n'; T = s.replace('\r\n', '\n').split('\n'); chs = [x['orig_ch'] for x in L]
    T = [re.sub(r'\(001–\d{3}\)', '(001–%03d)' % last, x) if x.startswith('# ') else x for x in T]; T = [re.sub(r'All \*\*\d+\*\* existing sandboxes are serially numbered `001`–`\d{3}`', 'All **%d** existing sandboxes are serially numbered `001`–`%03d`' % (last, last), x) for x in T]
    hi = max(chs); T = [re.sub(r'#104–#\d+(, #112(–#\d+)?)?`;', '#104–#%d' % min(hi, 110) + ((', #112' + ('–#%d' % hi if hi > 112 else '')) if hi >= 112 else '') + '`;', x) for x in T]; T = [re.sub(r'\*\*\d+\*\* \|$', '**%d** |' % last, x) if x.startswith('| **Total**') else x for x in T]
    for a, b, n, cat in CATS:
        q = [x for x in L if x['category'] == 'Category %d: %s' % (n, cat)]
        if not q: continue
        rng = '`%s`' % q[0]['serial'] + ('' if len(q) == 1 else '–`%s`' % q[-1]['serial']); row = '| %s | Category %d: %s | %d |' % (rng, n, cat, len(q)); i = [k for k, x in enumerate(T) if ('| Category %d: ' % n) in x and x.startswith('| `') and x.count('|') == 4]
        if i: T[i[0]] = row
        else: T.insert([k for k, x in enumerate(T) if x.startswith('| **Total**')][0], row)
        head = '## Category %d: %s (%s)' % (n, cat, rng); i = [k for k, x in enumerate(T) if x.startswith('## Category %d:' % n)]
        body = ['| `%s` | #%s | [%s](../%s) | %s | %s | ✅ Ready / Telemetry Active |' % (x['serial'], x['orig_ch'], x['display_title'], x['rel_path'], cat, x['key_equations'].replace('|', '\\|')) for x in q]
        tab = [head, '', '| Serial | Ch # | Circuit / Sandbox Title | Subsystem Category | Key Equations / Focus | Status |', '|:---:|:---:|---|---|---|:---:|', *body]
        if i:
            e = next((k for k in range(i[0] + 1, len(T)) if T[k].startswith('## ')), len(T)); T[i[0]:e] = tab + ['']
        else:
            while T and T[-1] == '': T.pop()
            T += [''] + tab + ['']
    while T and T[-1] == '': T.pop()
    wr(pt, nl.join(T) + nl); wr(pj, json.dumps(d, indent=2, ensure_ascii=False).replace('\n', nj) + nj); wr(pr, '\n'.join(road)); prev = {x['orig_ch']: (L[i - 1]['orig_ch'] if i else None) for i, x in enumerate(L)}
    for m in M:
        r = subprocess.run([sys.executable, ROOT + '/00_Project_Management/register_lesson.py', 'Power_Supply_Supporting_Auxiliary_and_Sub_Circuits', 'Interactive Sandboxes', '5.%d' % m['ch'], '%s (ch#%d)' % (m['title'], m['ch']), m['file'][:-5], '--after', '5.%d' % prev[m['ch']]], capture_output=True, text=True, encoding='utf-8', errors='replace', cwd=ROOT); print(m['no'], (r.stdout + r.stderr).strip().replace('\n', ' ')[:160])
main()
