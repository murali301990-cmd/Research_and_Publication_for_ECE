// Search and topic filters of the sandbox navigator. Pure functions with no imports, so
// scripts/check-navigator.mjs can test them against the real 180-lab index.

export interface SandboxCategory {
  range: string;
  name: string;
  count: number;
}

export interface SandboxItem {
  path: string;
  name: string;
  title?: string;
  serial?: string;
  origCh?: number;
  category?: string;
  sub: string;
  ext: string;
  mtime: number;
}

/** Title without the leading "077. " (the serial has its own column). */
export const plainTitle = (s: SandboxItem): string => (s.title ?? s.name.replace(/\.(html?|js|svg)$/i, "")).replace(/^\d{3}\.\s+/, "");

/* ---------- topic pills ---------- */

export type TopicId = "snubber" | "protection" | "gate" | "comp" | "magnetics";
const cat = (s: SandboxItem) => Number(/^Category (\d+)/.exec(s.category ?? "")?.[1] ?? 0);

/** A lab can belong to several topics (an "Active Miller Clamp" is both a clamp and a gate-drive circuit). */
export const TOPICS: { id: TopicId; label: string; test: (s: SandboxItem) => boolean }[] = [
  { id: "snubber", label: "Snubbers/Clamps", test: (s) => cat(s) === 1 || /snubber|\bclamp(s|ing)?\b|zobel/i.test(plainTitle(s)) },
  {
    id: "protection",
    label: "Protection",
    test: (s) =>
      cat(s) === 2 ||
      /protect|overvoltage|overcurrent|surge|crowbar|fault|fus(e|ible)\b|lockout|brownout|dropout|phase-loss|reversal|limit(er|ing)?\b|latch|shutdown|cutoff|interlock|short-circuit|insulation|isolation barrier|failure|thermal foldback|inrush|ntc thermistor|pre-charge resistor/i.test(plainTitle(s)),
  },
  { id: "gate", label: "Gate Drive", test: (s) => cat(s) === 10 || /\bgate\b|gate-|miller|bootstrap|2lto|slew-rate|level shifter/i.test(plainTitle(s)) },
  { id: "comp", label: "Compensators", test: (s) => /compensat(ion|or)|error amp|tl431|feedback (network|link)|isolated feedback|feed-forward|dual loop|loop-injection|load-line|transient response/i.test(plainTitle(s)) && !/remote sense/i.test(plainTitle(s)) },
  { id: "magnetics", label: "Magnetics/EMI", test: (s) => /\bemi\b|choke|ferrite|inductor|transformer|magnetic|saturable|shield|y-capacitor|lc (input|post)|rogowski|fluxgate|winding/i.test(plainTitle(s)) },
];

/* ---------- fuzzy search ---------- */

const words = (s: string) => s.toLowerCase().normalize("NFKD").replace(/[\u0300-\u036f]/g, "").split(/[^a-z0-9π]+/).filter(Boolean);
const ROMAN: Record<string, string> = { "1": "i", "2": "ii", "3": "iii", "4": "iv" };

/** Edit distance (insert, delete, replace, swap), stopping early above `max`. */
function editDistance(a: string, b: string, max: number): number {
  if (Math.abs(a.length - b.length) > max) return max + 1;
  let prev2: number[] = [];
  let prev = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    const row = [i];
    for (let j = 1; j <= b.length; j++) {
      const cost = a[i - 1] === b[j - 1] ? 0 : 1;
      row[j] = Math.min(prev[j] + 1, row[j - 1] + 1, prev[j - 1] + cost);
      if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) row[j] = Math.min(row[j], prev2[j - 2] + 1);
    }
    if (Math.min(...row) > max) return max + 1;
    prev2 = prev;
    prev = row;
  }
  return prev[b.length];
}

const commonPrefix = (a: string, b: string) => {
  let i = 0;
  while (i < a.length && i < b.length && a[i] === b[i]) i++;
  return i;
};

interface Entry {
  item: SandboxItem;
  title: string;
  words: string[];
  extra: string[];
  category: string[];
}
const indexes = new WeakMap<SandboxItem[], Entry[]>();
function indexOf(list: SandboxItem[]): Entry[] {
  let ix = indexes.get(list);
  if (!ix) {
    ix = list.map((item) => {
      const w = words(plainTitle(item));
      return { item, title: w.join(" "), words: w, extra: words(item.name.replace(/\.\w+$/, "").replace(/_lab$/, "")), category: words(item.category ?? "") };
    });
    indexes.set(list, ix);
  }
  return ix;
}

/** Strong = a hit a person would expect; weak hits (typos) only count when nothing in the list is strong. */
const STRONG = 50;
function wordScore(token: string, e: Entry): number {
  let best = 0;
  for (const w of e.words) {
    if (w === token) return 120;
    if (w.startsWith(token)) best = Math.max(best, 100);
    else if (token.length >= 5 && commonPrefix(token, w) >= Math.max(4, Math.ceil(token.length * 0.7))) best = Math.max(best, 60); // compensator ~ compensation
  }
  if (best < 80 && token.length >= 3 && e.title.includes(token)) best = 80;
  if (best < STRONG && e.extra.some((w) => w === token || (token.length >= 3 && w.startsWith(token)))) best = STRONG;
  if (!best && token.length >= 4) {
    const max = token.length >= 8 ? 2 : 1;
    if (e.words.some((w) => w.length >= 4 && editDistance(token, w.slice(0, Math.max(token.length, w.length > token.length + 1 ? token.length : w.length)), max) <= max)) best = 20;
  }
  return best;
}
function numberScore(token: string, e: Entry): number {
  const n = Number(token);
  if (e.item.serial && Number(e.item.serial) === n) return 1000;
  if (e.words.includes(token) || (ROMAN[token] && e.words.includes(ROMAN[token]))) return 300;
  if (e.item.origCh === n) return 200;
  if (token.length >= 2 && e.item.serial?.startsWith(token)) return 150;
  return wordScore(token, e);
}

/**
 * Best matches first. Every word of the query must match: a serial ("77", "077"), a source chapter ("#79", "ch79"),
 * or a word of the circuit name ("snubber", "type 3 comp", "snuber"). Category names count only when nothing else does.
 */
export function searchSandboxes(list: SandboxItem[], query: string): SandboxItem[] {
  const raw = query.trim().toLowerCase();
  if (!raw) return list;
  const chapters = [...raw.matchAll(/(?:^|\s)(?:#|ch\.?\s*#?)(\d{1,3})(?=\s|$)/g)].map((m) => Number(m[1]));
  const tokens = words(raw.replace(/(?:^|\s)(?:#|ch\.?\s*#?)\d{1,3}(?=\s|$)/g, " "));
  if (!tokens.length && !chapters.length) return [];
  const ix = indexOf(list).filter((e) => chapters.every((c) => e.item.origCh === c));
  const scores = tokens.map((t) => {
    const col = ix.map((e) => (/^\d+$/.test(t) ? numberScore(t, e) : wordScore(t, e)));
    const strong = col.some((s) => s >= STRONG);
    return strong ? col.map((s) => (s >= STRONG ? s : 0)) : col;
  });
  const phrase = tokens.join(" ");
  const hits = ix
    .map((e, i) => ({ item: e.item, i, ok: scores.every((c) => c[i] > 0), score: scores.reduce((n, c) => n + c[i], 0) + (tokens.length > 1 && e.title.includes(phrase) ? 150 : 0) }))
    .filter((h) => h.ok);
  if (hits.length) return hits.sort((a, b) => b.score - a.score || a.i - b.i).map((h) => h.item);
  return ix.filter((e) => tokens.every((t) => e.category.some((w) => w.startsWith(t)) || wordScore(t, e) >= STRONG)).map((e) => e.item);
}
