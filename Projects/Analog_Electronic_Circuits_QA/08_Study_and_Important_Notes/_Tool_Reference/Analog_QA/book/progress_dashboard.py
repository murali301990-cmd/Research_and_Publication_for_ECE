"""Live progress dashboard for the handbook.

    python book/progress_dashboard.py            # serves http://localhost:8765 (auto-refreshes every 15 s)

Every page load re-reads STUDY_PLAN.md, topics/chNN_*.md and diagrams/, so it always shows the
current state of the files the chapter sessions are writing.  Per topic (5 questions each):

    simulation plots  40 %   diagrams/waveforms/qN_K.png  for the topic's 5 question numbers
    KiCad schematics  30 %   diagrams/schematics/qN_K.svg
    written questions 25 %   "## Question" blocks under the topic heading in topics/chNN_*.md
    reference box      5 %   "## Topic reference — Tn.m" after the questions
"""
import html
import re
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# 08 layout: final books go flat into 08/HTML and 08/PDF (shown on the dashboard); tool files
# (scripts, diagrams) live in 08/_Tool_Reference/Analog_QA; topic .md notes in 08/_Archive/Analog_QA/topics.
N8 = ROOT.parents[1]
TOPICS_DIR = N8 / "_Archive" / ROOT.name / "topics"
HTML_DIR, PDF_DIR = N8 / "HTML", N8 / "PDF"
PORT = 8765
SESSIONS = {  # chapter -> the session writing it
    "1": "done (main session)", "2": "ch02-bjt", "3": "ch03-04-fet-opamp", "4": "ch03-04-fet-opamp",
    "5": "ch05-07-prec-filt-osc", "6": "ch05-07-prec-filt-osc", "7": "ch05-07-prec-filt-osc",
    "8": "ch08-09-noise-power", "9": "ch08-09-noise-power", "10": "ch10-12-digital", "11": "ch10-12-digital",
    "12": "ch10-12-digital", "13": "ch13-15-app-mixed", "14": "ch13-15-app-mixed", "15": "ch13-15-app-mixed",
    "A": "ch13-15-app-mixed",
}


def study_plan():
    """[(chapter_no, chapter_title, [(topic_id, title, priority), ...]), ...] from STUDY_PLAN.md."""
    chapters, cur = [], None
    for line in (ROOT / "STUDY_PLAN.md").read_text(encoding="utf-8").splitlines():
        m = re.match(r"^## Chapter (\d+) — (.+)$", line)
        if m:
            cur = (m.group(1), m.group(2).strip(), []); chapters.append(cur); continue
        if line.startswith("## Appendices"):
            cur = ("A", "Appendices", []); chapters.append(cur); continue
        m = re.match(r"^\| \[[ x]\] \| (T[\dA]+\.\d+) \| (.+?) \| .*?\| (★+) \|", line)
        if m and cur:
            cur[2].append((m.group(1), m.group(2).strip(), m.group(3)))
    return chapters


def chapter_text(ch):
    pat = f"ch{int(ch):02d}_*.md" if ch != "A" else "chA_*.md"
    files = sorted((TOPICS_DIR).glob(pat))
    return files[0].read_text(encoding="utf-8") if files else ""


def topic_sections(text):
    """{topic_id: section text} split on '## Tn.m ' headings (reference boxes stay with their topic)."""
    out, cur, buf = {}, None, []
    for line in text.splitlines():
        m = re.match(r"^## (T[\dA]+\.\d+) ", line)
        if m:
            if cur:
                out[cur] = "\n".join(buf)
            cur, buf = m.group(1), []
        elif cur:
            buf.append(line)
    if cur:
        out[cur] = "\n".join(buf)
    return out


def measure():
    wf = {p.stem for p in (ROOT / "diagrams" / "waveforms").glob("q*_*.png")}
    sc = {p.stem for p in (ROOT / "diagrams" / "schematics").glob("q*_*.svg")}
    rows = []
    for ch, title, topics in study_plan():
        secs = topic_sections(chapter_text(ch))
        trows = []
        for i, (tid, ttitle, prio) in enumerate(topics):
            names = [f"q{ch}_{5 * i + k}" for k in range(1, 6)]
            n_wf = sum(n in wf for n in names)
            n_sc = sum(n in sc for n in names)
            body = secs.get(tid, "")
            n_q = len(re.findall(r"^## Question", body, re.M))
            ref = f"Topic reference — {tid}:" in body
            pct = round(40 * n_wf / 5 + 30 * n_sc / 5 + 25 * min(n_q, 5) / 5 + 5 * ref)
            trows.append(dict(id=tid, title=ttitle, prio=prio, wf=n_wf, sc=n_sc, q=n_q, ref=ref, pct=pct))
        rows.append(dict(ch=ch, title=title, topics=trows, session=SESSIONS.get(ch, "")))
    return rows


def bar(pct, cls):
    return (f'<div class="bar"><div class="fill {cls}" style="width:{pct}%"></div>'
            f'<span>{pct}%</span></div>')


def status(pct):
    if pct >= 100:
        return "done", "Completed"
    if pct > 0:
        return "run", "In progress"
    return "todo", "Not started"


def page():
    rows = measure()
    all_t = [t for c in rows for t in c["topics"]]
    total = len(all_t)
    done = sum(t["pct"] >= 100 for t in all_t)
    running = sum(0 < t["pct"] < 100 for t in all_t)
    overall = round(sum(t["pct"] for t in all_t) / total) if total else 0
    q_done = sum(min(t["q"], 5) for t in all_t)
    out = [f"""<!doctype html><html><head><meta charset="utf-8"><meta http-equiv="refresh" content="15">
<title>Handbook progress {overall}%</title><style>
body{{font:14px/1.4 'Segoe UI',Arial,sans-serif;margin:24px 32px;color:#1f2937;background:#f8fafc}}
h1{{margin:0 0 4px;font-size:22px}} .sub{{color:#6b7280;margin-bottom:18px}}
.summary{{display:flex;gap:14px;margin:12px 0 22px;flex-wrap:wrap}}
.card{{background:#fff;border:1px solid #e5e7eb;border-radius:8px;padding:10px 16px;min-width:130px}}
.card b{{display:block;font-size:22px}} .card span{{color:#6b7280;font-size:12px}}
.bar{{position:relative;height:16px;background:#e5e7eb;border-radius:8px;overflow:hidden;min-width:160px}}
.fill{{height:100%}} .fill.done{{background:#16a34a}} .fill.run{{background:#2563eb}} .fill.todo{{background:#9ca3af}}
.bar span{{position:absolute;left:0;right:0;top:0;text-align:center;font-size:11px;font-weight:600;line-height:16px;color:#111}}
.big .bar{{height:24px}} .big .bar span{{line-height:24px;font-size:13px}}
table{{border-collapse:collapse;width:100%;background:#fff;border:1px solid #e5e7eb;margin-bottom:6px}}
td,th{{padding:5px 8px;border-bottom:1px solid #f1f5f9;text-align:left;vertical-align:middle;font-size:13px}}
th{{background:#f1f5f9;font-size:12px;color:#374151}}
details{{margin-bottom:10px;background:#fff;border:1px solid #e5e7eb;border-radius:8px;padding:6px 10px}}
summary{{cursor:pointer;display:grid;grid-template-columns:260px 1fr 190px 120px;gap:12px;align-items:center;font-weight:600}}
.pill{{display:inline-block;padding:1px 8px;border-radius:10px;font-size:11px;font-weight:600}}
.pill.done{{background:#dcfce7;color:#166534}} .pill.run{{background:#dbeafe;color:#1e40af}} .pill.todo{{background:#f3f4f6;color:#4b5563}}
.n{{color:#6b7280;font-size:12px}} tr.run td{{background:#f5f9ff}}
</style></head><body>
<h1>Hardware Electronics Interview Handbook — progress</h1>
<div class="sub">Live from the project files · refreshes every 15 s · {time.strftime('%d %b %Y, %H:%M:%S')}</div>
<div class="big">{bar(overall, 'run' if overall < 100 else 'done')}</div>
<div class="summary">
<div class="card"><b>{done}</b><span>topics completed</span></div>
<div class="card"><b>{running}</b><span>topics in progress</span></div>
<div class="card"><b>{total - done - running}</b><span>topics not started</span></div>
<div class="card"><b>{q_done} / {total * 5}</b><span>questions written</span></div>
</div>"""]
    for c in rows:
        ts = c["topics"]
        cpct = round(sum(t["pct"] for t in ts) / len(ts)) if ts else 0
        cls, label = status(cpct)
        n_done = sum(t["pct"] >= 100 for t in ts)
        name = "Appendices" if c["ch"] == "A" else f"Chapter {c['ch']} — {c['title']}"
        open_ = " open" if 0 < cpct < 100 else ""
        out.append(f'<details{open_}><summary><span>{html.escape(name)}</span>{bar(cpct, cls)}'
                   f'<span class="n">{n_done}/{len(ts)} topics · {html.escape(c["session"])}</span>'
                   f'<span class="pill {cls}">{label}</span></summary>'
                   '<table><tr><th>ID</th><th>Topic</th><th style="width:200px">Progress</th>'
                   '<th>Plots</th><th>Schematics</th><th>Questions</th><th>Ref. box</th><th>Status</th></tr>')
        for t in ts:
            tcls, tlabel = status(t["pct"])
            out.append(f'<tr class="{tcls}"><td><b>{t["id"]}</b></td><td>{html.escape(t["title"])} '
                       f'<span class="n">{t["prio"]}</span></td><td>{bar(t["pct"], tcls)}</td>'
                       f'<td>{t["wf"]}/5</td><td>{t["sc"]}/5</td><td>{min(t["q"], 5)}/5</td>'
                       f'<td>{"✓" if t["ref"] else "–"}</td><td><span class="pill {tcls}">{tlabel}</span></td></tr>')
        out.append("</table></details>")
    out.append("</body></html>")
    return "\n".join(out)


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = page().encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    print(f"progress dashboard on http://localhost:{PORT}")
    ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
