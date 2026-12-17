"""Assemble the single-file Chapter 1 lab.

The lab file (Mathematic_World_Ch1_Arithmetic_Algebra_Lab_RevA.html) keeps its native step lessons and
embeds every standalone lesson listed in EMBEDS (as an isolated iframe srcdoc) so the whole chapter is ONE file.
Add a new lesson: create its standalone sandbox next to the others, add one line to EMBEDS, run:
    python build_ch1_single.py
Re-running is safe (the injected regions are replaced between markers).
"""
import json, re
from pathlib import Path

D = Path(__file__).resolve().parent.parent / "09_Interactive_Sandboxes"
LAB = D / "Mathematic_World_Ch1_Arithmetic_Algebra_Lab_RevA.html"

# (id, nav label, standalone source file)
EMBEDS = [
    ("1.1-e1", "Example 1 · Continuum Explorer", "Mathematic_World_Ch1_Arithmetic_L1.1_Continuum_Explorer_RevA.html"),
    ("1.1-e2", "Example 2 · Completeness of ℝ, √2", "Mathematic_World_Ch1_Arithmetic_L1.1_Example2_Completeness_Sqrt2_RevA.html"),
    ("1.2", "1.2 Equalities, ratios, %, |x|", "Mathematic_World_Ch1_Arithmetic_L1.2_Equalities_Ratios_Percent_Abs_RevA.html"),
]

def clean(html: str) -> str:
    # remove links that would navigate the iframe away from the single file
    html = re.sub(r'<a\b[^>]*href="[^"]*(Ch1_Arithmetic|Hub_RevA)[^"]*"[^>]*>.*?</a>', '', html, flags=re.S)
    # viewport-height units would feed back into the auto-sized iframe
    html = re.sub(r'(\d+)vh', lambda m: str(int(m.group(1)) * 9) + 'px', html)
    return html

s = LAB.read_text(encoding="utf-8")

def strip(s, a, b):
    return re.sub(re.escape(a) + r".*?" + re.escape(b), "", s, flags=re.S)


s = strip(s, "<!--EMBED-HOST-->", "<!--/EMBED-HOST-->")
s = strip(s, "/*EMBED-JS*/", "/*/EMBED-JS*/")

# nav: rebuild the whole lesson list in chapter order (native lessons use data-l, embedded use data-e)
PENDING = ["1.3 Powers &amp; logarithms", "1.4 Binomial theorem", "1.5 Progressions &amp; sums", "1.6 Means &amp; inequalities"]
def ebtn(k):
    i = [e[0] for e in EMBEDS].index(k)
    sub = "&nbsp;&nbsp;↳ " if "-e" in k else ""
    return f'<button data-e="{i}">{sub}{EMBEDS[i][1]}</button>'
btns = ['<button class="on" data-l="0">1.1 Real numbers</button>', ebtn("1.1-e1"), ebtn("1.1-e2"),
        '<button data-l="1">1.1.1 Integer numbers: even, odd, primes, divisibility</button>', ebtn("1.2")]
btns += [f'<button disabled>{p}</button>' for p in PENDING]
extra = [e for e in EMBEDS if e[0] not in ("1.1-e1", "1.1-e2", "1.2")]
btns += [ebtn(e[0]) for e in extra]   # lessons added later appear after the pending list; reorder above if wanted
navhtml = "<!--EMBED-NAV-->\n    <h2>Chapter 1 lessons</h2>\n    " + "\n    ".join(btns) + "\n    <!--/EMBED-NAV-->"
s = re.sub(r"<nav>.*?</nav>", lambda m: "<nav>" + navhtml + "</nav>", s, count=1, flags=re.S)

host = '<!--EMBED-HOST--><div id="embHost" style="display:none"><iframe id="embFrame" style="width:100%;border:1px solid #d7deee;border-radius:12px;background:#fff;min-height:700px" title="lesson"></iframe></div><!--/EMBED-HOST-->'
s = s.replace("</main>", "</main>\n  " + host, 1)

data = [{"id": e[0], "html": clean((D / e[2]).read_text(encoding="utf-8"))} for e in EMBEDS]
payload = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")
js = """/*EMBED-JS*/
const EMB=%s;
(function(){
  const host=document.getElementById('embHost'),fr=document.getElementById('embFrame'),main=document.querySelector('main.card');
  function fit(){try{const d=fr.contentDocument;if(d)fr.style.height=Math.max(700,d.body.offsetHeight+48)+'px'}catch(e){}}
  fr.addEventListener('load',()=>{fit();try{new ResizeObserver(fit).observe(fr.contentDocument.body)}catch(e){}});
  function showEmb(i){
    main.style.display='none';host.style.display='block';
    document.querySelectorAll('nav button[data-l]').forEach(b=>b.classList.remove('on'));
    document.querySelectorAll('nav button[data-e]').forEach(b=>b.classList.toggle('on',+b.dataset.e===i));
    fr.srcdoc=EMB[i].html;history.replaceState(null,'','#'+EMB[i].id);
  }
  const nativeLesson=lesson;
  lesson=function(i){host.style.display='none';main.style.display='';document.querySelectorAll('nav button[data-e]').forEach(b=>b.classList.remove('on'));nativeLesson(i)};
  document.querySelectorAll('nav button[data-l]').forEach(b=>b.onclick=()=>lesson(+b.dataset.l));
  document.querySelectorAll('nav button[data-e]').forEach(b=>b.onclick=()=>showEmb(+b.dataset.e));
  const k=EMB.findIndex(e=>e.id===decodeURIComponent(location.hash.slice(1)));if(k>=0)showEmb(k);
})();
/*/EMBED-JS*/""" % payload
end = s.rindex("</script>")
s = s[:end] + js + "\n" + s[end:]
LAB.write_text(s, encoding="utf-8")
print("built", LAB.name, f"{LAB.stat().st_size//1024} KB with", len(EMBEDS), "embedded lessons")
