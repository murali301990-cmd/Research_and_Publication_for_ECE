# Filters — Q&A

[← Back to README](../README.md)

![Signal chain with anti-alias low-pass filter](../../../_Tool_Reference/Analog_QA/diagrams/filter_block.png)

## Fundamentals

### Q: What are the four basic filter types?
**A:**
- **Low-pass:** passes below `f_c`, attenuates above.
- **High-pass:** passes above `f_c`, attenuates below.
- **Band-pass:** passes a band around a centre frequency `f_0`.
- **Band-stop (notch):** rejects a band around `f_0` — e.g. 50/60 Hz hum.

### Q: What does "order" mean and how does it affect roll-off?
**A:** Order = number of reactive poles. Each pole adds −20 dB/decade (−6 dB/octave) of roll-off beyond cutoff. A 4th-order low-pass falls at −80 dB/decade.

### Q: What is the −3 dB point?
**A:** The frequency at which output power is halved, i.e. amplitude falls to `1/√2 ≈ 0.707` of the passband value. It defines `f_c` for most filter types.

### Q: What is Q (quality factor)?
**A:** For a band-pass/resonant section, `Q = f_0 / BW`. For second-order low/high-pass sections it shapes the response near `f_c`: `Q = 0.707` gives a maximally flat (Butterworth) response; higher Q gives peaking.

## Passive filters

### Q: What is the transfer function of an RC low-pass filter?
**A:** `H(jω) = 1 / (1 + jωRC)`, magnitude `|H| = 1 / √(1 + (f/f_c)²)`, phase `−arctan(f/f_c)`.

### Q: What are the limitations of passive RC filters?
**A:** Cascading RC stages interact (loading), Q cannot exceed 0.5 without inductors, and there is no gain. Active filters solve these problems with op-amp buffering.

### Q: What is the resonant frequency of an LC circuit?
**A:** `f_0 = 1 / (2π·√(L·C))`. A series LC is a low impedance at resonance; a parallel LC (tank) is a high impedance.

## Active filters

### Q: What is a Sallen-Key filter?
**A:** A popular second-order active topology using one op-amp, two resistors and two capacitors. For the unity-gain low-pass with equal resistors `R`:
`f_c = 1 / (2π·R·√(C1·C2))`, `Q = ½·√(C1/C2)`.
For Butterworth (Q = 0.707), choose `C1 = 2·C2`.

### Q: When would you use a multiple-feedback (MFB) filter instead?
**A:** MFB is inverting, has lower sensitivity to op-amp output impedance at high frequency, and is better for band-pass sections with moderate-to-high Q. Sallen-Key is simpler and non-inverting, good for low-Q, unity-gain designs.

### Q: Compare Butterworth, Chebyshev and Bessel responses.
**A:**
| Response | Passband | Roll-off | Phase / step response | Use case |
|----------|----------|----------|------------------------|----------|
| Butterworth | Maximally flat | Moderate | Some overshoot | General purpose |
| Chebyshev | Ripple | Steepest | Significant ringing | Sharp selectivity |
| Bessel | Gentle droop | Slowest | Linear phase, minimal overshoot | Pulses, waveforms |

### Q: How do you build a higher-order filter?
**A:** Cascade second-order sections (plus one first-order section for odd orders). Each section has its own `f_c` and Q taken from normalised tables — they are **not** identical copies of one stage. Order stages with increasing Q to minimise clipping risk.

### Q: What is a state-variable filter?
**A:** A three-op-amp (or more) topology that provides simultaneous low-pass, high-pass and band-pass outputs with independently tunable `f_0` and Q. Used where tunability matters.

## Practical concerns

### Q: How does op-amp GBW limit an active filter?
**A:** The op-amp's loop gain must remain high at the filter's frequencies. **Rule of thumb:** GBW ≥ 100 × Q × f_c for Sallen-Key sections.

### Q: Which capacitor types should be used in filters?
**A:** C0G/NP0 ceramic, polypropylene or polystyrene for precision (low tolerance, low drift, low distortion). Avoid high-k ceramics (X7R, Y5V) in signal paths — their value changes with voltage and temperature.

---
**Previous:** [← Amplifiers](amplifiers.md) · **Next:** [Oscillators →](oscillators.md)
