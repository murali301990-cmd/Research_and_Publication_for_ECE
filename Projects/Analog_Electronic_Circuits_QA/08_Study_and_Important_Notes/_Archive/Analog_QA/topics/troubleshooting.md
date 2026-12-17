# Troubleshooting Analog Circuits — Q&A

[← Back to README](../README.md)

## Methodology

### Q: What is a systematic approach to troubleshooting?
**A:**
1. **Observe:** define the symptom precisely — what is expected vs. what is measured.
2. **Check the obvious:** power, ground, connectors, component orientation, solder joints.
3. **Measure DC first:** verify supply rails and bias points before looking at AC signals.
4. **Divide and conquer:** inject or trace a signal stage by stage (half-splitting) to locate the faulty block.
5. **Hypothesise and test:** predict what a fault would cause, then measure to confirm.
6. **Fix, then verify:** confirm the fix and check that nothing else changed.

### Q: Why check DC operating points before AC behaviour?
**A:** An amplifier with a wrong bias point cannot amplify correctly, so AC symptoms (distortion, no gain) are often DC faults in disguise. A transistor with `V_CE ≈ 0` is saturated; `V_CE ≈ V_CC` is cut off.

## Common faults

### Q: An op-amp output is stuck at one supply rail. What could be wrong?
**A:** Likely causes:
- Feedback path open (missing/open resistor, bad solder joint) — the op-amp runs open-loop.
- Positive and negative inputs swapped (positive feedback).
- Input outside the common-mode range, or no DC path for input bias current (e.g. AC-coupled input without a bias resistor).
- A large input offset multiplied by a high gain.

### Q: An amplifier oscillates or rings. What should you check?
**A:** Capacitive loading on the output, missing or distant decoupling capacitors, long input traces adding stray capacitance at the inverting input, insufficient phase margin at low closed-loop gain, or a decompensated op-amp used below its minimum stable gain.

### Q: The output is distorted (clipped or flattened). Causes?
**A:** Signal exceeds supply headroom (check rail-to-rail capability), wrong bias point, slew-rate limiting (triangular-looking sine at high frequency), or crossover distortion in a class-B output stage.

### Q: A circuit shows 50/60 Hz hum. Where does it come from?
**A:** Ground loops, poor supply filtering (ripple at 100/120 Hz suggests the rectifier/reservoir), unshielded high-impedance inputs picking up mains fields, or transformer magnetic coupling. Hum at exactly the line frequency suggests pickup or ground loops; at twice line frequency, power-supply ripple.

### Q: An oscillator will not start. What should you check?
**A:** Loop gain too low (Barkhausen not met), wrong load capacitors on a crystal, excessive drive killing the crystal's Q, or an amplitude-control element (thermistor/lamp) with the wrong value.

## Measurement pitfalls

### Q: How can a measurement instrument disturb the circuit?
**A:** A 10 MΩ DMM loads a high-impedance node; a 1× scope probe adds ~100 pF and can stop an oscillator or detune a filter. Use 10× probes, short ground springs instead of long ground leads, and buffered measurements where needed.

### Q: Why might a scope show ringing that is not really there?
**A:** A long probe ground lead forms an LC resonance with the probe capacitance, producing false ringing on fast edges. Use the short ground spring or a coaxial probe adapter.

### Q: When should you use differential probing?
**A:** When measuring across a component not referenced to ground (e.g. a high-side shunt or a gate driver). Clipping a grounded scope probe onto a floating node can short the circuit through the scope's earth ground.

## Component failures

### Q: Which components fail most often?
**A:**
- **Electrolytic capacitors:** dry out — rising ESR, falling capacitance (check with an ESR meter).
- **Power semiconductors:** fail short from overcurrent/overheating.
- **Connectors and solder joints:** intermittent faults from thermal cycling or vibration.
- **Resistors:** usually open circuit, often from overload (look for discolouration).

### Q: How do you test a diode or transistor in-circuit?
**A:** Use the DMM's diode test: a good silicon junction reads ~0.5–0.7 V forward and open in reverse. A BJT is two back-to-back junctions (B-E and B-C). Parallel components can mask readings — lift one leg if results are ambiguous.

---
**Previous:** [← Signal processing](signal_processing.md) · [Back to README](../README.md)
