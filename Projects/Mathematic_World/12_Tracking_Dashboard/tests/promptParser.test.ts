import { describe, expect, it } from 'vitest'
import { formatIdeaEntry, parseIdeasLog, parsePrompts } from '../server/promptParser'

const SAMPLE = `# Claude Code Project Prompts — Topic 1.2

---

## Prompt 01 — 3Blue1Brown Dark Vector Number Line
**Reference Image:** \`01_3Blue1Brown_Dark_NumberLine.jpg\`

\`\`\`text
Build an interactive sandbox.
## not a heading inside a fence
- Theme: navy
\`\`\`

---

## Prompt 02 — Mechanical Balance Scale & Fulcrum
**Reference Image:** \`02_Mechanical_Balance_Scale.jpg\`

\`\`\`text
Second prompt body
\`\`\`
`

describe('parsePrompts', () => {
  it('splits numbered prompts with title, image and fenced text', () => {
    const p = parsePrompts(SAMPLE)
    expect(p).toHaveLength(2)
    expect(p[0]).toMatchObject({ n: 1, title: '3Blue1Brown Dark Vector Number Line', image: '01_3Blue1Brown_Dark_NumberLine.jpg' })
    expect(p[1].n).toBe(2)
    expect(p[1].text).toBe('Second prompt body')
  })

  it('does not treat headings inside code fences as new prompts', () => {
    expect(parsePrompts(SAMPLE)[0].text).toContain('## not a heading inside a fence')
  })

  it('handles CRLF line endings', () => {
    expect(parsePrompts(SAMPLE.replace(/\n/g, '\r\n'))).toHaveLength(2)
  })

  it('treats an unnumbered prompt file as a single prompt', () => {
    const p = parsePrompts('# Auto Dashboard\n\n```text\nBuild it\n```\n')
    expect(p).toEqual([{ n: 1, title: 'Auto Dashboard', text: 'Build it' }])
  })

  it('returns nothing for empty or prompt-less input', () => {
    expect(parsePrompts('')).toEqual([])
    expect(parsePrompts('just prose, no fences')).toEqual([])
  })

  it('falls back to body text when a section has no fence', () => {
    const p = parsePrompts('## Prompt 03 — Plain\nsome plain text\n')
    expect(p[0].text).toBe('some plain text')
  })
})

describe('ideas log', () => {
  it('round-trips an entry through format and parse (newest first)', () => {
    const a = formatIdeaEntry({ title: 'Older', topic: '1.2' }, new Date(2026, 0, 2, 9, 5))
    const b = formatIdeaEntry({ title: 'Newer idea', body: 'Animate |x-a|<r\n## sneaky heading' }, new Date(2026, 0, 3, 10, 30))
    const entries = parseIdeasLog(`# Ideas Log\n\n${a}\n${b}`)
    expect(entries.map((e) => e.title)).toEqual(['Newer idea', 'Older'])
    expect(entries[1]).toMatchObject({ date: '2026-01-02 09:05', topic: '1.2' })
    expect(entries[0].body).toContain('Animate |x-a|<r')
    expect(entries).toHaveLength(2)
  })

  it('collapses newlines in titles', () => {
    expect(formatIdeaEntry({ title: 'a\nb' }, new Date(2026, 0, 1))).toMatch(/^## 2026-01-01 00:00 — a b\n/)
  })
})
