# Analog Signal Processing — Q&A

[← Back to README](../README.md)

## Signal conditioning

### Q: What is signal conditioning?
**A:** Preparing a sensor's raw output for measurement: amplification, level shifting, filtering, isolation, linearisation and impedance buffering, so the signal fits the ADC's input range with maximum resolution and minimum noise.

### Q: Why use an instrumentation amplifier instead of a single op-amp difference amplifier?
**A:** An in-amp (e.g. three-op-amp topology) has very high, balanced input impedance on both inputs, high CMRR, and gain set by a single resistor: `G = 1 + 2·R / R_G` (classic 3-op-amp). A simple difference amplifier's CMRR depends on precise resistor matching and it loads the source.

### Q: How do you interface a bridge sensor (strain gauge, load cell)?
**A:** Excite the bridge with a stable reference (ideally ratiometric to the ADC reference), amplify the small differential output with an in-amp, then low-pass filter before the ADC. Ratiometric measurement cancels excitation drift.

### Q: What is a precision rectifier?
**A:** An op-amp circuit with diodes inside the feedback loop, so the op-amp's high gain eliminates the diode's ~0.6 V drop. It rectifies millivolt-level signals accurately — used in AC measurement and envelope detection.

## Sampling and conversion

### Q: What is the Nyquist theorem?
**A:** A band-limited signal can be reconstructed exactly if sampled at more than twice its highest frequency component: `f_s > 2·f_max`.

### Q: What is aliasing and how do you prevent it?
**A:** Signal content above `f_s/2` folds back and appears as false low-frequency components that cannot be removed after sampling. Prevent it with an analog anti-aliasing low-pass filter before the ADC (see [filter_block.png](../../../_Tool_Reference/Analog_QA/diagrams/filter_block.png)) and/or by oversampling.

### Q: What is the ideal SNR of an N-bit ADC?
**A:** `SNR = 6.02·N + 1.76 dB` for a full-scale sine. A 12-bit ADC gives ~74 dB; a 16-bit ADC ~98 dB. ENOB (effective number of bits) = `(SINAD − 1.76) / 6.02`.

### Q: Why do SAR ADC inputs need a driver amplifier and an RC filter?
**A:** The ADC's sampling capacitor draws a charge kick each conversion. A small RC ("charge bucket") at the input supplies that charge, and a fast op-amp recharges it within the acquisition time. The RC also limits wideband noise.

## Noise

### Q: What are the main noise sources in analog circuits?
**A:**
- **Thermal (Johnson) noise:** `v_n = √(4kTRB)` — a 1 kΩ resistor gives ~4 nV/√Hz at room temperature.
- **Shot noise:** `i_n = √(2qIB)` — from current crossing a junction.
- **Flicker (1/f) noise:** dominates at low frequencies, below the "corner frequency".
- **Interference:** mains hum, switching supplies, RF pickup — not random, but often the largest.

### Q: How do you minimise noise in a design?
**A:** Put gain early (first stage dominates noise), keep resistor values low in low-noise paths, limit bandwidth to what is needed, choose op-amps whose `e_n` / `i_n` suit the source impedance, and use differential signalling with good layout.

## Grounding and layout

### Q: What is a ground loop and how do you break it?
**A:** Two ground connections at different potentials form a loop; current flowing in it creates an error voltage (often 50/60 Hz hum). Break it with single-point (star) grounding, differential inputs, or galvanic isolation (transformers, isolation amps, optocouplers).

### Q: Why are decoupling capacitors placed close to IC power pins?
**A:** They supply fast transient current locally, minimising loop inductance. Typical: 100 nF ceramic at each pin plus a 1–10 µF bulk capacitor nearby.

---
**Previous:** [← Oscillators](oscillators.md) · **Next:** [Troubleshooting →](troubleshooting.md)
