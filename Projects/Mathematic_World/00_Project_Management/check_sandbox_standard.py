"""Audit every sandbox in 09_Interactive_Sandboxes against the Mathematic World sandbox standard.
Usage: python check_sandbox_standard.py        (prints one line per file; CORE = Handbook Ch.1 lesson sandboxes)
"""
import glob, re
from pathlib import Path

D = Path(__file__).resolve().parent.parent / "09_Interactive_Sandboxes"

def checks(s, name):
    low = s.lower()
    return {
        "semantic colours (vendor/wb-colors.js)": "vendor/wb-colors.js" in s and "var(--wb-bg)" in s,
        "no colour literals in script": not re.search(r"#[0-9a-fA-F]{3,8}\b|\b(?:rgba?|hsla?)\(", "".join(re.findall(r"<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)</script>", s))),
        "live telemetry (wb.report params/equations/steps)": bool(re.search(r"wb\??\.report\??\.?\(\s*\{", s)) and all(k in s for k in ("params", "equations", "steps")) and "window.wb?.report" in s,
        "Stop button": "stop" in low and "tog" in low,
        "speed 0.1x-2x": "0.1" in s and "data-sp" in s,
        "calc lines": 'id="calc"' in s or "id='calc'" in s,
        "derivation": 'id="der"' in s,
        "KaTeX local": "vendor/mw-math.js" in s,
        "offline (no CDN)": not re.search(r"(src|href)=[\"']https?://", s),
    }

if __name__ == "__main__":
    for f in sorted(glob.glob(str(D / "*.html"))):
        n = Path(f).name
        s = Path(f).read_text(encoding="utf-8")
        if "http-equiv=\"refresh\"" in s:
            print(f"{n[:60]:60} redirect file (opens its lesson in the lab)")
            continue
        c = checks(s, n)
        core = "_Ch1_" in n
        bad = [k for k, v in c.items() if not v]
        print(f"{n[:60]:60} {'CORE' if core else 'legacy'}  {'PASS' if not bad else 'missing: ' + ', '.join(bad)}")
