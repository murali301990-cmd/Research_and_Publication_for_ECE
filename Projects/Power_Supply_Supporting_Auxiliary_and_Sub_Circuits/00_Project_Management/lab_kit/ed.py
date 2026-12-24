"""python ed.py <file in kit> <<< 'old ==> new' lines: exact replacements, each must match (small helper used while building labs)."""
import sys, os
K = os.path.dirname(os.path.abspath(__file__)); cur = None; txt = {}
def main():
    global cur
    for ln in sys.stdin.buffer.read().decode('utf-8').replace('\r\n', '\n').split('\n'):
        if ln.startswith('@@ '): cur = os.path.join(K, ln[3:].strip()); txt[cur] = txt.get(cur) or open(cur, encoding='utf-8').read(); continue
        if ' ==> ' not in ln: continue
        a, b = ln.split(' ==> ', 1); n = txt[cur].count(a)
        if n < 1: print('NOT FOUND in', os.path.basename(cur), ':', a[:110]); continue
        txt[cur] = txt[cur].replace(a, b)
    for f, s in txt.items(): open(f, 'w', encoding='utf-8', newline='\n').write(s)
main()
