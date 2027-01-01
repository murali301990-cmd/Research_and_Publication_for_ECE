"""Cuts the init scripts into the hands-on steps of the workspace guides: code lines without comments, and unit and meaning of every value from the comments.

  python -X utf8 workspace_steps.py <out.json>      then run_workspace_steps.m executes the steps and writes what the workspace shows
"""
import json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
CALC = HERE.parents[1] / "02_Simulations_and_Calculations/Specs_and_Calcs"
TOPICS = {"T01": ("startup_init", "init_AC_Mains_Input"), "T02": ("init_AC_DC_Front_End",), "T03": ("init_PFC_Stage",), "T04": ("init_High_Voltage_Bus",), "T05": ("init_Isolated_SMPS",), "T06": ("init_DC_DC_Conversion",)}
FILES = {"T01": "AC_Mains_Input", "T02": "AC_DC_Front_End", "T03": "PFC_Stage", "T04": "High_Voltage_Bus", "T05": "Isolated_SMPS", "T06": "DC_DC_Conversion"}
UNIT = r"(?:V RMS|A RMS|A peak|V/V|V/s|W/\(V s\)|W/V|W s/V|1/\(A s\)|1/A|A\^2 s|A\^2|A/mm2|H per turn squared|W per A|K/W|dBuV|dB|kHz|Hz|nF|ohm per winding|ohm|rad/s|rad|degrees|percent|turns|VA|Wb|V|A|W|J|F|H|s|S|T|C|m|-|%)"


def cut(line):
    """Code and comment of one line; a % inside quotes stays code."""
    q = False
    for i, c in enumerate(line):
        if c == "'" and (q or not re.search(r"[\w.)\]']$", line[:i])): q = not q
        if c == "%" and not q: return line[:i].rstrip(), line[i + 1:].strip()
    return line.rstrip(), ""


def statements(code):
    out, d, s, q = [], 0, "", False
    for i, c in enumerate(code):
        if c == "'" and (q or not re.search(r"[\w.)\]']$", code[:i])): q = not q
        if not q: d += (c in "([{") - (c in ")]}")
        if c == ";" and d == 0 and not q: out.append(s.strip()); s = ""
        else: s += c
    out = [x for x in out + [s.strip()] if x]; k = 0
    while k < len(out):                                      # "if a, b = 1; end" is one statement, a loop too
        if out[k].startswith(("if ", "for ")) and not re.search(r"\bend$", out[k]): out[k:k + 2] = [out[k] + "; " + out[k + 1]]
        else: k += 1
    return out


def meaning(com, n, tag=""):
    """Units (one per value), text and origin from a comment such as 'ohm, H, line conductor  (standard, IEC 60725)'."""
    com0 = com; reg = re.findall(r"\[([^\]]*)\]\s*$", com); com = re.sub(r"\s*\[[^\]]*\]\s*$", "", com)
    org = re.search(r"\((choice|standard|assumed|test only|TDK|TI|rule of thumb|CFD7|SR|UCC|ETD49|ETD29|N87|TL|SFH|ISO)([^()]*)\)\s*$", com)
    if org: com = com[:org.start()].strip()
    u = []
    while (m := re.match(rf"({UNIT})(?:,\s*|\s+(?=at )|:\s*|$)", com)): u.append(m[1]); com = com[m.end():]
    u = (u * n if len(u) == 1 else u + [u[-1]] * (n - len(u)) if u else [""] * n)[:n]
    src = (org[1] + org[2]).strip() if org else (f"register {reg[0]}" if reg else "")
    return u, com.strip(), src if tag != "T06" else each(com0, n)


def each(com, n):
    """From topic 6 on: one origin for each value of the line, from '(choice, assumed)' and '[V48_nom, V48_off]'."""
    a = re.search(r"\(([^()]*)\)\s*(?:\[[^\]]*\]\s*)?$", com); b = re.search(r"\[([^\]]*)\]\s*$", com); o = [""] * n
    if a and re.match(r"(choice|assumed|CSD|WE|STPS|LM5|SPRABU2)", a[1]):
        k = a[1].split(";" if ";" in a[1] else ","); o = [x.strip() for x in k] if len(k) == n else [a[1].strip()] * n
    if b:
        k = [x.strip() for x in b[1].split(",")]
        if len(k) == n: o = [("register " + x if x != "choice" else x) if not o[i] else o[i] for i, x in enumerate(k)]
        elif not any(o): o = ["register " + b[1].strip()] * n
    return o


def steps(tag):
    out = []
    for f in TOPICS[tag]:
        cur = None; open_ = None
        for no, line in enumerate((CALC / f"{f}.m").read_text(encoding="utf-8").splitlines(), 1):
            head = re.match(r"% -{10,}\s*(.*)", line)
            if f == "startup_init" and re.match(r"% \S", line) and no > 3: head = re.match(r"% (.*)", line)
            if head: cur = dict(file=f, line=no, title=head[1], lines=[]); out.append(cur); continue
            code, com = cut(line)
            if open_: no, code, com = open_[0], open_[1] + " " + code.strip(), open_[2]
            if code.rstrip().endswith("..."): open_ = (no, code.rstrip()[:-3].rstrip(), com or (open_[2] if open_ else "")); continue      # a line that goes on below
            open_ = None
            if not code.strip() or code.strip() in ("startup_init", "init_AC_Mains_Input", "init_AC_DC_Front_End", "init_PFC_Stage", "init_High_Voltage_Bus", "init_Isolated_SMPS"): continue
            st = statements(re.sub(r"[ \t]{2,}", " ", code.strip()))
            get = [re.match(r"((?:Specs|SimCtrl|Boost|DCDC|Ctrl|Grid|AcIn|Down|Fe|Pfc|Bus|Iso|Up|Dc)\.\w+)\s*=\s*(.*)", s, re.S) for s in st]
            names = [m for m in get if m]; u, txt, org = meaning(com, max(1, len(names)), tag)
            cur["lines"].append(dict(no=no, code="; ".join(st) + ";", st=st, set=[dict(name=m[1], rhs=m[2], unit=u[k], text=txt, origin=org if isinstance(org, str) else org[k]) for k, m in enumerate(names)]))
    return [s for s in out if s["lines"]]


if __name__ == "__main__":
    d = {t: steps(t) for t in TOPICS if all((CALC / f"{f}.m").is_file() for f in TOPICS[t])}
    Path(sys.argv[1]).write_text(json.dumps(d, ensure_ascii=False), encoding="utf-8")
    for t, s in d.items():
        print(t, len(s), "steps,", sum(len(l["set"]) for q in s for l in q["lines"]), "values, longest line", max(len(l["code"]) for q in s for l in q["lines"]))
        if "-v" in sys.argv:
            for q in s:
                print("##", q["title"])
                for l in q["lines"]:
                    for x in l["set"]: print(f'   {x["name"]} | {x["unit"]} | {x["text"]} | {x["origin"]}')
