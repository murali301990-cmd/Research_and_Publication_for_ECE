"""Register or update a lesson/example in the Workbench TOC (EE_Projects_TOC.json).

Usage:
  python register_lesson.py <project> <chapter title contains> <id> "<title>" <match1,match2,...> [--after <id>] [--pending]
Example:
  python register_lesson.py Mathematic_World "Arithmetic & Elementary Algebra" h1.1.e3 "1.1 Example 3: ..." ch1_arithmetic_l1.1,lab --after h1.1.e2
Existing ids are updated in place (title, match, done), new ids are inserted (default: end of chapter, done=True).
`match` = lowercase file-path substrings; selecting the topic in the Workbench shows only those files.
"""
import json, sys
from pathlib import Path

F = Path(__file__).resolve().parent / "EE_Projects_TOC.json"

def register(project, chap, sid, title, match, after=None, done=True, folder="09_Interactive_Sandboxes"):
    d = json.loads(F.read_text(encoding="utf-8"))
    p = next(x for x in d if x["name"] == project)
    c = next(x for x in p["chapters"] if chap.lower() in x["title"].lower())
    subs = c["subchapters"]
    cur = next((s for s in subs if s["id"] == sid), None)
    if cur:
        cur.update(title=title, match=match, done=done)
    else:
        new = {"id": sid, "title": title, "folderRef": folder, "done": done, "match": match}
        i = next((k + 1 for k, s in enumerate(subs) if s["id"] == after), len(subs))
        subs.insert(i, new)
    F.write_text(json.dumps(d, indent=2, ensure_ascii=False), encoding="utf-8")
    return sum(s["done"] for ch in p["chapters"] for s in ch["subchapters"]), sum(len(ch["subchapters"]) for ch in p["chapters"])

if __name__ == "__main__":
    a = sys.argv[1:]
    after = a[a.index("--after") + 1] if "--after" in a else None
    r = register(a[0], a[1], a[2], a[3], a[4].split(","), after, "--pending" not in a)
    print("TOC done/total:", r)
