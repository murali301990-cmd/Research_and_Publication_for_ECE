import { mkdtempSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import path from 'node:path'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { buildIndex, classifyFile, isIgnoredPath, lessonKey, scanFiles } from '../server/indexer'
import { mergeType } from '../server/watcher'
import { parseLog, parseStatus } from '../server/git'

describe('classifyFile', () => {
  it.each([
    ['a/Claude_Code_Prompts_All_10_Styles.md', 'prompt'],
    ['a/Claude_Code_Prompt_Auto_Update_Dashboard.md', 'prompt'],
    ['IDEAS_LOG.md', 'idea'],
    ['x/01_Dark.JPG', 'image'],
    ['x/lab.html', 'sandbox'],
    ['notes.md', 'doc'],
    ['x.tsx', 'code'],
    ['toc.json', 'data'],
    ['archive.zip', 'other'],
  ])('%s -> %s', (p, k) => expect(classifyFile(p)).toBe(k))
})

describe('helpers', () => {
  it('ignores node_modules, .git, __pycache__ and dist at any depth', () => {
    for (const p of ['node_modules/x.js', 'a/.git/HEAD', 'a/b/__pycache__/c.pyc', 'app/dist/index.html'])
      expect(isIgnoredPath(p)).toBe(true)
    expect(isIgnoredPath('a/distinct/file.md')).toBe(false)
  })

  it('derives lesson keys from topic folders, react apps and sandbox names', () => {
    expect(lessonKey('01_02_Equalities_Inequalities_AbsValue')).toBe('1.2')
    expect(lessonKey('ch1_2_number_line')).toBe('1.2')
    expect(lessonKey('Mathematic_World_Ch1_Arithmetic_L1.2_Equalities_RevA.html')).toBe('1.2')
    expect(lessonKey('Mathematic_World_Hub_RevA.html')).toBeUndefined()
  })

  it('merges burst events for a single path', () => {
    expect(mergeType('file_added', 'file_modified')).toBe('file_added')
    expect(mergeType('file_modified', 'file_removed')).toBe('file_removed')
    expect(mergeType(undefined, 'file_modified')).toBe('file_modified')
  })

  it('parses git status and log output', () => {
    expect(parseStatus(' M a/b.md\n?? new.txt\n')).toEqual([
      { code: 'M', path: 'a/b.md' },
      { code: '??', path: 'new.txt' },
    ])
    expect(parseLog('abc1234\x1f2026-01-01T00:00:00+00:00\x1ffix: thing\n')).toEqual([
      { hash: 'abc1234', date: '2026-01-01T00:00:00+00:00', subject: 'fix: thing' },
    ])
  })
})

describe('buildIndex', () => {
  let root: string
  const write = (rel: string, body = 'x') => {
    const f = path.join(root, rel)
    mkdirSync(path.dirname(f), { recursive: true })
    writeFileSync(f, body)
  }

  beforeAll(() => {
    root = mkdtempSync(path.join(tmpdir(), 'mw-index-'))
    const t = '08_Interactive_Sandboxes/Math_Animation_Examples/01_02_Equalities'
    write(`${t}/01_a.jpg`)
    write(`${t}/02_b.png`)
    write(`${t}/Claude_Code_Prompts_X.md`, '## Prompt 01 — A\n```text\none\n```\n## Prompt 02 — B\n```text\ntwo\n```\n')
    write('08_Interactive_Sandboxes/IDEAS_LOG.md', '# Ideas Log\n\n## 2026-01-01 10:00 — First\n- **Topic:** 1.2\n\nbody\n')
    write('Projects/Mathematic_World/09_Interactive_Sandboxes/Lab_L1.2_Thing_RevA.html', '<html></html>')
    write('Projects/Mathematic_World/09_Interactive_Sandboxes/vendor/skip.html')
    write('Projects/Mathematic_World/11_React_Sandboxes/ch1_2_number_line/package.json', '{}')
    write('Projects/Mathematic_World/11_React_Sandboxes/ch1_2_number_line/node_modules/pkg/package.json', '{}')
    write('Projects/Mathematic_World/11_React_Sandboxes/ch1_2_number_line/dist/index.html')
    write('00_Project_Management/notes.md')
  })
  afterAll(() => rmSync(root, { recursive: true, force: true }))

  const opts = () => ({
    root,
    watchDirs: ['08_Interactive_Sandboxes', '00_Project_Management', 'Projects/Mathematic_World/09_Interactive_Sandboxes', 'Projects/Mathematic_World/11_React_Sandboxes'],
    ideasLogPath: '08_Interactive_Sandboxes/IDEAS_LOG.md',
  })

  it('skips ignored directories while scanning', async () => {
    const files = await scanFiles(root, opts().watchDirs)
    expect(files.some((f) => /node_modules|\/dist\//.test(f.path))).toBe(false)
  })

  it('groups images and prompts by topic and links live sandboxes', async () => {
    const idx = await buildIndex(opts())
    expect(idx.topics).toHaveLength(1)
    const t = idx.topics[0]
    expect(t.name).toBe('01_02_Equalities')
    expect(t.images.map((i) => i.path.split('/').pop())).toEqual(['01_a.jpg', '02_b.png'])
    expect(t.promptCount).toBe(2)
    expect(t.status).toBe('live')
    expect(t.sandboxes.map((s) => s.type).sort()).toEqual(['html', 'react'])
  })

  it('computes summary totals', async () => {
    const idx = await buildIndex(opts())
    expect(idx.summary.totalTopics).toBe(1)
    expect(idx.summary.totalPrompts).toBe(2)
    expect(idx.summary.totalIdeas).toBe(2 + 1) // html + react sandbox + 1 logged idea
    expect(idx.ideas[0].title).toBe('First')
    expect(idx.summary.lastUpdated).toBeGreaterThan(0)
  })

  it('degrades gracefully with a missing ideas log and empty roots', async () => {
    const idx = await buildIndex({ root, watchDirs: ['does_not_exist'], ideasLogPath: 'nope.md' })
    expect(idx.topics).toEqual([])
    expect(idx.ideas).toEqual([])
    expect(idx.summary.totalTopics).toBe(0)
  })
})
