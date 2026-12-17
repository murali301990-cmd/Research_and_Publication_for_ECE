# Analog Basics — Q&A

[← Back to README](../README.md)

## Circuit laws

### Q: What do Kirchhoff's laws state?
**A:**
- **KCL (current law):** the sum of currents entering a node equals the sum leaving it — charge is conserved.
- **KVL (voltage law):** the sum of voltage drops around any closed loop is zero — energy is conserved.

Together with Ohm's law (`V = I·R`) they are enough to solve any linear resistive network.

### Q: What is a Thevenin equivalent and how do you find it?
**A:** Any linear two-terminal network can be replaced by a single voltage source `V_th` in series with a resistance `R_th`.
1. `V_th` = open-circuit voltage at the terminals.
2. `R_th` = resistance seen at the terminals with independent voltage sources shorted and current sources opened (or `V_oc / I_sc`).

The Norton equivalent is a current source `I_N = V_th / R_th` in parallel with `R_th`.

### Q: Why does a voltage divider "sag" under load?
**A:** The load resistor appears in parallel with the lower resistor, lowering the output. The divider's Thevenin resistance is `R1 ∥ R2`.
**Rule of thumb:** keep the load at least 10× larger than `R1 ∥ R2` for < 10 % error, or buffer the divider with an op-amp follower.

## Reactive components

### Q: What is the RC time constant and why does it matter?
**A:** `τ = R·C`. A capacitor charging through a resistor reaches ~63 % of its final value after 1 τ and ~99 % after 5 τ.
`v(t) = V_final · (1 − e^(−t/τ))`

### Q: What is the impedance of a capacitor and an inductor?
**A:**
- Capacitor: `Z_C = 1 / (jωC)` — falls with frequency (open at DC, short at high f).
- Inductor: `Z_L = jωL` — rises with frequency (short at DC, open at high f).

### Q: What is the cutoff frequency of a simple RC network?
**A:** `f_c = 1 / (2π·R·C)`. At this frequency the output is −3 dB (≈ 70.7 %) and the phase shift is 45°.

## Diodes

### Q: What is the forward voltage of a diode?
**A:** About 0.6–0.7 V for a silicon junction diode, 0.2–0.4 V for a Schottky, and 1.8–3.3 V for LEDs depending on colour. It falls by roughly 2 mV/°C.

### Q: What is the Shockley diode equation?
**A:** `I = I_S · (e^(V / (n·V_T)) − 1)`, with `V_T = kT/q ≈ 25.9 mV` at 300 K. Current rises about 10× for every ~60 mV increase in forward voltage.

### Q: What is a Zener diode used for?
**A:** Operating in reverse breakdown, it holds a nearly constant voltage — used as a simple voltage reference or clamp. Zeners around 5–6 V have the lowest temperature coefficient.

## Transistors

### Q: What are the three operating regions of a BJT?
**A:**
| Region | B-E junction | B-C junction | Use |
|--------|--------------|--------------|-----|
| Cutoff | reverse | reverse | switch OFF |
| Active | forward | reverse | amplifier |
| Saturation | forward | forward | switch ON |

In the active region `I_C ≈ β·I_B` and `V_BE ≈ 0.65 V`.

### Q: What is transconductance `g_m` of a BJT?
**A:** `g_m = I_C / V_T`. At `I_C = 1 mA`, `g_m ≈ 40 mS`. It sets small-signal gain — and depends only on collector current, not on β.

### Q: How does a MOSFET differ from a BJT?
**A:** A MOSFET is voltage-controlled with essentially zero DC gate current. In saturation, `I_D = ½·k·(V_GS − V_th)²`. It has lower `g_m` than a BJT at the same current, but no base current, making it ideal for high-impedance inputs and power switching.

### Q: Why bias a transistor at all?
**A:** To set a quiescent operating point (Q-point) in the active region so the signal can swing both up and down without clipping into cutoff or saturation.

---
**Next:** [Amplifiers →](amplifiers.md)
