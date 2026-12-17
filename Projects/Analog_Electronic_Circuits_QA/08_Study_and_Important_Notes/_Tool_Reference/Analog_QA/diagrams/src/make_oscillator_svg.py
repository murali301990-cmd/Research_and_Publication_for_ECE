"""Generate oscillator_waveform.svg: Wien-bridge oscillator start-up.

The amplitude grows exponentially while loop gain > 1, then an amplitude-control
element pulls loop gain back to exactly 1 and the sine settles.
Run:  python make_oscillator_svg.py
"""
import math
from pathlib import Path

W, H = 900, 560
X0, X1 = 90, 860          # plot area x
YC, YA = 290, 170         # centre line, max amplitude in px
T_END = 30.0              # cycles shown
T_SETTLE = 14.0           # cycle where limiting takes over


def envelope(t: float) -> float:
    # Exponential growth from noise, smoothly saturating at 1.0
    grow = 0.03 * math.exp(0.28 * t)
    return grow / math.sqrt(1 + grow ** 2)


pts = []
N = 3000
for i in range(N + 1):
    t = T_END * i / N
    y = envelope(t) * math.sin(2 * math.pi * t)
    pts.append((X0 + (X1 - X0) * t / T_END, YC - YA * y))
wave = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts)
env_top = "M" + " L".join(f"{x:.1f},{YC - YA * envelope(T_END * (x - X0) / (X1 - X0)):.1f}" for x, _ in pts[::20])
env_bot = "M" + " L".join(f"{x:.1f},{YC + YA * envelope(T_END * (x - X0) / (X1 - X0)):.1f}" for x, _ in pts[::20])
xs = X0 + (X1 - X0) * T_SETTLE / T_END

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" font-family="Segoe UI, Arial, sans-serif">
  <rect width="{W}" height="{H}" fill="#ffffff"/>
  <text x="{W/2}" y="40" text-anchor="middle" font-size="24" font-weight="600" fill="#1f2937">Wien-Bridge Oscillator: Start-up and Amplitude Stabilisation</text>
  <rect x="{X0}" y="{YC-YA-10}" width="{xs-X0:.1f}" height="{2*YA+20}" fill="#fef3c7" opacity="0.6"/>
  <rect x="{xs:.1f}" y="{YC-YA-10}" width="{X1-xs:.1f}" height="{2*YA+20}" fill="#dcfce7" opacity="0.6"/>
  <line x1="{X0}" y1="{YC}" x2="{X1}" y2="{YC}" stroke="#94a3b8" stroke-width="1.5"/>
  <line x1="{X0}" y1="{YC-YA-10}" x2="{X0}" y2="{YC+YA+10}" stroke="#1f2937" stroke-width="2"/>
  <path d="{env_top}" fill="none" stroke="#c2410c" stroke-width="2" stroke-dasharray="7 5"/>
  <path d="{env_bot}" fill="none" stroke="#c2410c" stroke-width="2" stroke-dasharray="7 5"/>
  <path d="{wave}" fill="none" stroke="#1d4ed8" stroke-width="2"/>
  <line x1="{xs:.1f}" y1="{YC-YA-10}" x2="{xs:.1f}" y2="{YC+YA+10}" stroke="#64748b" stroke-width="1.5" stroke-dasharray="4 4"/>
  <g font-size="16" fill="#1f2937">
    <text x="{(X0+xs)/2:.1f}" y="{YC-YA-22}" text-anchor="middle" font-weight="600" fill="#92400e">Start-up: loop gain |Aβ| &gt; 1</text>
    <text x="{(xs+X1)/2:.1f}" y="{YC-YA-22}" text-anchor="middle" font-weight="600" fill="#166534">Steady state: |Aβ| = 1</text>
    <text x="{X0-10}" y="{YC+5}" text-anchor="end">0 V</text>
    <text x="{X1}" y="{YC+YA+38}" text-anchor="end" fill="#4b5563">time →</text>
    <text x="{X0+8}" y="{YC+YA+38}" fill="#c2410c">- - - amplitude envelope</text>
  </g>
  <g font-size="15" fill="#374151" text-anchor="middle">
    <text x="{W/2}" y="{H-50}">f<tspan font-size="11" dy="4">0</tspan><tspan dy="-4"> = 1 / (2πRC)   ·   amplifier gain = 3 at f</tspan><tspan font-size="11" dy="4">0</tspan><tspan dy="-4">  (R</tspan><tspan font-size="11" dy="4">f</tspan><tspan dy="-4"> = 2R</tspan><tspan font-size="11" dy="4">g</tspan><tspan dy="-4">)</tspan></text>
    <text x="{W/2}" y="{H-25}" fill="#4b5563">Noise grows exponentially until a lamp, thermistor, diode or JFET AGC reduces gain to exactly 3.</text>
  </g>
</svg>
'''
Path(__file__).with_name("oscillator_waveform.svg").write_text(svg, encoding="utf-8")
print("wrote oscillator_waveform.svg")
