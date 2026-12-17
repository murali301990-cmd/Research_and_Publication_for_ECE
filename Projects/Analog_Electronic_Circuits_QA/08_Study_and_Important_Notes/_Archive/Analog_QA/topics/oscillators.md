# Oscillators — Q&A

[← Back to README](../README.md)

![Wien-bridge oscillator start-up waveform](../../../_Tool_Reference/Analog_QA/diagrams/oscillator_waveform.png)

## Principles

### Q: What is the Barkhausen criterion?
**A:** A feedback loop sustains oscillation at frequency `f_0` when:
1. Loop gain magnitude `|A·β| = 1`, and
2. Total loop phase shift = 0° (or a multiple of 360°).

In practice loop gain is made slightly > 1 at start-up so noise grows into oscillation, then an amplitude-limiting mechanism brings it back to exactly 1.

### Q: Why does an oscillator need amplitude control?
**A:** If loop gain stays above 1 the output grows until it clips, producing distortion. If it falls below 1 oscillation dies. Amplitude control (a lamp, thermistor, diodes, JFET AGC, or limiter) holds gain at exactly 1.

### Q: How does an oscillator start with no input?
**A:** Thermal noise and power-up transients contain energy at `f_0`. With loop gain > 1, that component grows exponentially until limiting sets in — visible as the growing envelope in the diagram above.

## RC oscillators

### Q: How does a Wien-bridge oscillator work?
**A:** A series-RC / parallel-RC network gives 0° phase shift and an attenuation of exactly 1/3 at `f_0 = 1 / (2π·R·C)`. A non-inverting amplifier with gain of 3 (`R_f = 2·R_g`) satisfies Barkhausen. It is a classic low-distortion audio sine source.

### Q: What is an RC phase-shift oscillator?
**A:** Three cascaded RC sections provide 180° phase shift, and an inverting amplifier provides the other 180°. For equal R and C: `f_0 = 1 / (2π·R·C·√6)`, and the amplifier needs a gain of at least 29.

## LC oscillators

### Q: Compare Colpitts and Hartley oscillators.
**A:**
- **Colpitts:** tapped capacitive divider (C1, C2) with one inductor. `f_0 = 1 / (2π·√(L·C_series))`, `C_series = C1·C2 / (C1 + C2)`.
- **Hartley:** tapped inductor (L1, L2) with one capacitor. `f_0 = 1 / (2π·√((L1 + L2)·C))`.

Colpitts is more common at RF because capacitors are easier to make precise than tapped inductors.

### Q: Why are LC oscillators used at high frequencies instead of RC types?
**A:** RC oscillators need op-amps with GBW well above `f_0`, which becomes impractical above a few MHz. LC tanks have high Q and work with simple single-transistor amplifiers into the GHz range.

## Crystal oscillators

### Q: Why are crystal oscillators so stable?
**A:** A quartz crystal is a mechanical resonator with extremely high Q (10⁴–10⁶). Its frequency barely changes with load or supply, giving stability of ~10–50 ppm (ordinary), < 1 ppm (TCXO) or ~0.01 ppm (OCXO).

### Q: What is the Pierce oscillator?
**A:** The standard microcontroller clock circuit: an inverting gate across the crystal, with two load capacitors to ground. Choose `C_L1 = C_L2 ≈ 2·(C_load − C_stray)`, using the crystal's specified load capacitance.

## Relaxation oscillators

### Q: What is a relaxation oscillator?
**A:** A non-sinusoidal oscillator that charges a capacitor until a threshold, then rapidly resets — producing square, triangle or sawtooth waves. Examples: 555 astable, Schmitt-trigger RC oscillator, op-amp astable multivibrator.

### Q: What is the frequency of a 555 astable?
**A:** `f ≈ 1.44 / ((R_A + 2·R_B)·C)`, duty cycle `= (R_A + R_B) / (R_A + 2·R_B)`.

## Performance

### Q: What is phase noise?
**A:** Short-term random fluctuation of an oscillator's phase, seen as "skirts" around the carrier in the spectrum, specified in dBc/Hz at an offset (e.g. −130 dBc/Hz at 10 kHz). It degrades receivers, ADC clocking (jitter) and communications systems.

---
**Previous:** [← Filters](filters.md) · **Next:** [Signal processing →](signal_processing.md)
