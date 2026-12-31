"""Finds text that touches a line, a frame or another text in the drawings of a guide.

  python -X utf8 check_overlap.py <guide.html>        prints every hit, exit code 1 if there is one

The page is measured in headless Edge, so the real font sizes count. A line drawn below its own text (a white halo) is no hit.
"""
import json, re, subprocess, sys, tempfile
from html import unescape
from pathlib import Path

EDGE = "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
JS = r"""<script>window.addEventListener('load',()=>{const hits=[];document.querySelectorAll('figure').forEach((f,k)=>{const s=f.querySelector('svg');if(!s)return;
if(s.getBoundingClientRect().width<s.viewBox.baseVal.width){f.style.maxWidth=f.style.width=s.style.maxWidth=s.style.width=s.viewBox.baseVal.width+'px';s.style.height='auto'}   // full size: the width of very small letters is rounded
const U=s.getBoundingClientRect().width/s.viewBox.baseVal.width, T=[];
s.querySelectorAll('text').forEach(t=>{const c=t.textContent.trim();if(!c)return;const b=t.getBBox(),m=t.getScreenCTM();const z=b.height;
 const p=[[b.x+.4,b.y+.24*z],[b.x+b.width-.4,b.y+.24*z],[b.x+b.width-.4,b.y+.80*z],[b.x+.4,b.y+.80*z]].map(([x,y])=>[m.a*x+m.c*y+m.e,m.b*x+m.d*y+m.f]);
 const xs=p.map(q=>q[0]),ys=p.map(q=>q[1]);const r={c,x0:Math.min(...xs),x1:Math.max(...xs),y0:Math.min(...ys),y1:Math.max(...ys),halo:t.getAttribute('stroke')==='#fff',el:t};
 const old=T.find(q=>q.c===c&&Math.abs(q.x0-r.x0)<1&&Math.abs(q.y0-r.y0)<1);if(old){old.halo=old.halo||r.halo}else T.push(r)});
const cap=(f.querySelector('figcaption b')||{}).textContent||('figure '+k);
for(let i=0;i<T.length;i++)for(let j=i+1;j<T.length;j++){const a=T[i],b=T[j];if(Math.min(a.x1,b.x1)-Math.max(a.x0,b.x0)>.8&&Math.min(a.y1,b.y1)-Math.max(a.y0,b.y0)>.8)hits.push([cap,a.c,'text',b.c])}
s.querySelectorAll('path,line,polyline,polygon,rect,circle,ellipse').forEach(e=>{const g=getComputedStyle(e);if(g.stroke==='none'||g.stroke==='rgb(255, 255, 255)'||+g.strokeOpacity===0||e.closest('defs'))return;
 let L=0;try{L=e.getTotalLength()}catch(x){return}const m=e.getScreenCTM(),sc=Math.hypot(m.a,m.b),n=Math.min(6000,Math.ceil(L*sc/1.2)+1),seen=new Set();
 const bb=e.getBoundingClientRect(),C=T.filter(t=>!t.halo&&t.x0<bb.right+1&&t.x1>bb.left-1&&t.y0<bb.bottom+1&&t.y1>bb.top-1);if(!C.length)return;
 for(let i=0;i<=n;i++){const q=e.getPointAtLength(L*i/n),x=m.a*q.x+m.c*q.y+m.e,y=m.b*q.x+m.d*q.y+m.f;for(const t of C)if(!seen.has(t)&&x>t.x0&&x<t.x1&&y>t.y0&&y<t.y1){seen.add(t);
  const box=s.getBoundingClientRect();hits.push([cap,t.c,'line',Math.round((x-box.left)/U)+','+Math.round((y-box.top)/U)])}}})});
document.body.innerHTML='<pre id=R>'+JSON.stringify(hits).replace(/&/g,'&amp;').replace(/</g,'&lt;')+'</pre>'})</script>"""


def check_text(html):
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        q = Path(tmp) / "q.html"; q.write_text(html.replace("</body>", JS + "</body>"), encoding="utf-8")
        o = subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--window-size=1500,1200", f"--user-data-dir={tmp}/u", "--dump-dom", q.as_uri()], capture_output=True, timeout=90).stdout.decode("utf-8", "replace")
    return json.loads(unescape(re.search(r'<pre id="R">(.*?)</pre>', o, re.S)[1]))


if __name__ == "__main__":
    h = check_text(Path(sys.argv[1]).read_text(encoding="utf-8")); u = sorted({tuple(x) for x in h})
    for x in u: print(" | ".join(x))
    print(len(u), "overlaps"); sys.exit(bool(u))
