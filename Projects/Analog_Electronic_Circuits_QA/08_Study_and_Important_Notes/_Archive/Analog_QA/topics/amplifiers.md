# Amplifiers — Q&A

[← Back to README](../README.md)

![Non-inverting op-amp amplifier](../../../_Tool_Reference/Analog_QA/diagrams/amplifier_schematic.png)

## Transistor amplifiers

### Q: What is the voltage gain of a common-emitter amplifier?
**A:** With an unbypassed emitter resistor `R_E`:
`A_v ≈ −R_C / (r_e + R_E)`, where `r_e = 1/g_m ≈ 25 mV / I_C`.
Adding `R_E` trades gain for stability and linearity (local negative feedback / degeneration). With `R_E` fully bypassed, `A_v ≈ −g_m·R_C`.

### Q: Compare common-emitter, common-collector and common-base stages.
**A:**
| Stage | Voltage gain | Current gain | Z_in | Z_out | Typical use |
|-------|--------------|--------------|------|-------|-------------|
| Common emitter | High, inverting | High | Medium | High | Gain stage |
| Common collector (emitter follower) | ≈ 1 | High | High | Low | Buffer |
| Common base | High, non-inverting | ≈ 1 | Low | High | RF, cascode |

### Q: What is a differential pair and why is it important?
**A:** Two matched transistors sharing a tail current source. It amplifies the difference between its inputs and rejects common-mode signals. It is the input stage of almost every op-amp.

## Op-amps

### Q: What are the op-amp "golden rules"?
**A:** With negative feedback in the linear region:
1. The output does whatever is necessary to make the voltage difference between the inputs zero (`V+ ≈ V−`).
2. The inputs draw no current.

### Q: What is the gain of inverting and non-inverting amplifiers?
**A:**
- Inverting: `A_v = −R_f / R_in`, input impedance = `R_in`.
- Non-inverting: `A_v = 1 + R_f / R_g`, input impedance very high.
- Voltage follower: `A_v = 1` (`R_f = 0`, `R_g = ∞`).

### Q: What is gain-bandwidth product (GBW)?
**A:** For a voltage-feedback op-amp, closed-loop gain × bandwidth ≈ constant. An op-amp with 1 MHz GBW gives ~10 kHz bandwidth at a noise gain of 100.
**Rule of thumb:** choose GBW ≥ 10 × (noise gain × highest signal frequency).

### Q: What is slew rate and how does it limit full-power bandwidth?
**A:** The maximum rate of change of the output (V/µs). For a sine wave of peak `V_p`:
`f_max = SR / (2π·V_p)`. A 0.5 V/µs op-amp swinging 10 V peak is limited to ~8 kHz.

### Q: What is CMRR?
**A:** Common-mode rejection ratio — how well the amplifier rejects signals common to both inputs: `CMRR = 20·log10(A_diff / A_cm)`. Typical op-amps: 80–120 dB at DC, falling with frequency.

### Q: What are input offset voltage and bias current, and how do you compensate?
**A:** `V_os` is the differential input voltage needed to get 0 V out; it is multiplied by the noise gain. Bias current `I_B` flows into the inputs and creates errors across source resistances. Match the DC resistance seen by both inputs to cancel `I_B` effects (leaving only offset current `I_os`), or choose a CMOS/JFET-input op-amp.

## Feedback and stability

### Q: What are the benefits of negative feedback?
**A:** It desensitises gain to device variation, extends bandwidth, reduces distortion, and lets you set input/output impedances — at the cost of lower gain. Closed-loop gain: `A_cl = A / (1 + A·β)` → `1/β` when the loop gain `A·β ≫ 1`.

### Q: What is phase margin and why does it matter?
**A:** The difference between the loop's phase shift and −180° at the frequency where loop gain = 1. Less than ~45° causes peaking and ringing; 0° means oscillation. Aim for 45–60°.

### Q: Why do op-amps oscillate when driving capacitive loads?
**A:** The output resistance and load capacitance form an extra pole inside the feedback loop, eroding phase margin. Fix with a small isolation resistor (10–100 Ω) in series with the output, or an in-loop/out-of-loop compensation network.

## Power amplifiers

### Q: Compare amplifier classes A, B, AB and D.
**A:**
| Class | Conduction angle | Max efficiency | Notes |
|-------|------------------|----------------|-------|
| A | 360° | 25–50 % | Lowest distortion, high heat |
| B | 180° | 78.5 % | Crossover distortion |
| AB | 180–360° | ~50–70 % | Small bias removes crossover distortion |
| D | Switching (PWM) | > 90 % | Needs output LC filter |

---
**Previous:** [← Analog basics](analog_basics.md) · **Next:** [Filters →](filters.md)
