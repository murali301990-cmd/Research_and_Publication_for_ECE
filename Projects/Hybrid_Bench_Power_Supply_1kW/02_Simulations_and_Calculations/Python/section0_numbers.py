#!/usr/bin/env python
"""Every number used in Section 0 (System Overview). Run: python section0_numbers.py"""
from math import pi, sqrt

# --- specification (Master_Prompt.md, section 2) ---
P_BUS48 = 1000.0; V48 = 48.0; V400 = 400.0; F_SW = 65e3; F_LINE = 50.0
P_BENCH = 600.0; P_AUX = 2 * 15 * 1.5 + 5 * 5; P_PD = 100.0
# --- assumptions, to be confirmed in Sections 1 to 5 ---
ETA_PFC, ETA_LLC, ETA_BENCH, ETA_AUX, ETA_PD, ETA_CHG = 0.95, 0.96, 0.94, 0.87, 0.95, 0.95
PF = 0.99
C400 = 820e-6      # finished PFC Guide 8
C48 = 2000e-6      # to be sized in Section 3
I_LIM = 60.0       # battery FET current limit during take-over, to be sized in Section 3
V_ARM = 46.0       # battery take-over threshold (proposed)
V400_ON, V400_OFF = 385.0, 370.0
SCALE = {"VBUS400": 500, "VBUS48": 75, "VBAT": 75, "VOUT": 75, "IOUT": 25, "VAC_RECT": 450}


def show(k, v): print(f"  {k:<46}{v}")


print("1. Power budget at the 48 V bus")
p_b, p_a, p_p = P_BENCH / ETA_BENCH, P_AUX / ETA_AUX, P_PD / ETA_PD
load = p_b + p_a + p_p; left = P_BUS48 - load
show("bench / aux / PD input (W)", f"{p_b:.1f} / {p_a:.1f} / {p_p:.1f}")
show("total load (W), bus current (A)", f"{load:.1f}, {load / V48:.2f}")
show("left for charging (W)", f"{left:.1f}; into pack {left * ETA_CHG:.0f} W = {left * ETA_CHG / 55.2:.2f} A at 55.2 V")
wrong = P_BUS48 - P_BENCH - P_AUX - P_PD
show("prompt formula with output powers (W)", f"{wrong:.0f}, too high by {wrong - left:.0f}")
p400 = P_BUS48 / ETA_LLC; pin = p400 / ETA_PFC
show("400 V bus power / mains power (W)", f"{p400:.0f} / {pin:.0f}")
for v in (85, 120, 230): show(f"mains current at {v} V (A rms)", f"{pin / v / PF:.2f}")
for v in (40.0, 44.0, 51.2): show(f"pack current at {v} V (A)", f"{load / v:.1f}")
for ah in (10, 20): show(f"ideal run time, {ah} Ah (min)", f"{51.2 * ah / load * 60:.0f}")

print("2. 400 V bus")
rip = p400 / (2 * pi * F_LINE * C400 * V400)
show("ripple at 50 Hz (V pk-pk), trough (V)", f"{rip:.1f}, {V400 - rip / 2:.1f}")
for lab, v0 in (("from 400 V", V400), ("from ripple trough", V400 - rip / 2)):
    show(f"hold-up to {V400_OFF:.0f} V {lab} (ms)", f"{0.5 * C400 * (v0**2 - V400_OFF**2) / p400 * 1e3:.1f}")
show("LLC gain needed at 370 V", f"{V400 / V400_OFF:.3f}")
show("mains rms that lifts the idle bus to 385 V", f"{V400_ON / sqrt(2):.0f} V; peak at 265 V = {265 * sqrt(2):.0f}, at 275 V = {275 * sqrt(2):.0f}")

print("3. 48 V bus when the LLC stops")
i = load / V48; slope = i / C48
show("load current (A), bus fall (V/ms)", f"{i:.1f}, {slope / 1e3:.2f}")
show("48 V to 46 V (ms)", f"{(V48 - V_ARM) / slope * 1e3:.2f}")
show("extra dip in 10 us (mV)", f"{slope * 10e-6 * 1e3:.0f}")
dv = 58.4 - V_ARM
show("no current limit: 12.4 V step through 20 mOhm (A)", f"{dv / 0.020:.0f}")
t = C48 * dv / (I_LIM - i)
show("with 60 A limit: rise time (ms), FET energy (mJ)", f"{t * 1e3:.2f}, {I_LIM * dv / 2 * t * 1e3:.0f}")

print("4. Tier 1 latency allocation (ns)")
alloc = {"sense filter": 100, "comparator": 10, "logic and isolator": 30, "PWM trip path": 50, "gate driver": 50, "MOSFET turn-off": 100}
tot = sum(alloc.values())
show("sum / longest blanking that still meets 500", f"{tot} / {500 - tot}")
show("worst case with 2 us blanking", tot + 2000)
show("PFC on-time at 265 V mains peak (us)", f"{(1 - 265 * sqrt(2) / V400) / F_SW * 1e6:.2f}")

print("5. ADC (0-3.3 V, 12 bit)")
for sig, pts in {"VBUS400": (370, 385, 400, 430), "VBUS48": (40.5, 44, 46, 48, 49.5, 60), "VOUT": (60, 63), "IOUT": (20,), "VAC_RECT": (75 * sqrt(2), 275 * sqrt(2))}.items():
    g = 3.3 / SCALE[sig]
    for x in pts: show(f"{sig} {x:.1f} (gain {g:.5f})", f"{x * g:.3f} V, code {round(x * g / 3.3 * 4095)}")
show("VOUT step with 12 bits (mV), counts for 10 mV", f"{75 / 4096 * 1e3:.1f}, {75 / 0.01:.0f}")
show("IOUT step with 12 bits (mA), counts for 1 mA", f"{25 / 4096 * 1e3:.1f}, {25 / 0.001:.0f}")

print("6. FAULT_N line (4.7 k pull-up, 5 receivers with 100 k pull-down, 150 pF)")
rp, rd = 4.7e3, 100e3 / 5
show("high level, 5 receivers (V)", f"{3.3 * rd / (rd + rp):.2f}")
show("pull-up current when low (mA), rise 10-90 % (us)", f"{3.3 / rp * 1e3:.2f}, {2.2 * (rp * rd / (rp + rd)) * 150e-12 * 1e6:.2f}")

print("7. Timing")
show("period / half period (us)", f"{1e6 / F_SW:.3f} / {0.5e6 / F_SW:.3f}")
show("CPU cycles in 7.69 us at 120 / 170 MHz", f"{0.5 / F_SW * 120e6:.0f} / {0.5 / F_SW * 170e6:.0f}")
n = range(1, 65001)
show("supervisor nested in the 10th-cycle branch (Hz)", sum(k % 10 == 0 and k % 65 == 0 for k in n))
show("supervisor with its own counter (Hz)", sum(k % 65 == 0 for k in n))
