# Operational Amplifiers — Q&A

## T4.1 Op-Amp Golden Rules and Feedback

## Question 1: An inverting amplifier uses R₁ = 1 kΩ and R₂ = 10 kΩ. How accurately do the two "golden rules" predict its gain and the voltage at the inverting input if the op-amp's open-loop gain is only 10⁵, 10³ or 100?

* **Source & Skill Tag:** [1] §4.1.2 Operational amplifiers, §4.1.3 The golden rules (Figure 4.5) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The golden rules say: (1) the output does whatever it must to make the two inputs equal, and (2) the inputs draw no current. For an inverting stage with the + input grounded, rule 1 gives a **virtual ground** at the − input and the gain `−R₂/R₁ = −10`. These rules are the limit of infinite open-loop gain. With a real gain A the exact result is `G = −(R₂/R₁)/(1 + (1 + R₂/R₁)/A)`, and the − input sits at `V_out/A` instead of zero. The simulation gives **−9.9988** for A = 10⁵, **−9.891** for A = 10³ and **−9.009** for A = 100, matching the formula to four digits. The summing node moves by only **10 µV**, **0.99 mV** and **9.0 mV** (for 1 V of output). The rules are an excellent approximation whenever `A ≫ 1 + R₂/R₁`.

* **2. Step-by-Step Calculation:**
1. Ideal: `V₋ = V₊ = 0`, `I = V_in/R₁` flows through R₂, so `V_out = −(R₂/R₁)·V_in = −10 V_in`.
2. Real op-amp: `V_out = A(V₊ − V₋) = −A·V₋`, and V₋ is the divider output between V_in and V_out: `V₋ = (R₂V_in + R₁V_out)/(R₁ + R₂)`.
3. Solving: `G = −10/(1 + 11/A)`. A = 10⁵: **−9.9989**; A = 10³: **−9.891**; A = 100: **−9.009** (simulated −9.9988, −9.8911, −9.0089).
4. Summing-node voltage: `V₋ = −V_out/A`: for 1 V pk out, 10⁵ → **10 µV**, 10³ → **1 mV**, 100 → **10 mV** (simulated 10 µV, 0.99 mV, 9.0 mV).
5. Rule-of-thumb check: error ≈ `(1 + R₂/R₁)/A` = 11/A → 0.011 %, 1.1 %, 11 %.

* **3. Tricky Points Top Companies Ask:**
- **The rules describe the loop, not the part:** they hold only with negative feedback, and only while the output isn't saturated or slew-limited.
- **A is not constant:** it falls with frequency (Q4.4) and varies from part to part, with temperature and with load. That is why the closed-loop gain must not depend on it.
- **Input current is not exactly zero:** bipolar inputs draw tens of nA to µA (T4.5), FET inputs pA. Rule 2 fails with very large resistors.
- **"Virtual ground" is not ground:** you can't connect it to a real ground; current flowing into the summing node must all go through R₂.
- **Non-inverting amplifier:** the same rules give `1 + R₂/R₁` and a − input that follows the + input, so the input voltage appears on both pins (common-mode, see T4.5).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Output moves until the inputs agree; the inputs draw nothing.**" Gain error ≈ (noise gain)/A.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_1.svg)
KiCad source: `schematics/kicad/q4_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: inverting amplifier output and summing-node voltage for open-loop gains of 10⁵, 10³ and 100](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_1.png)

**Key points (from the simulation):**

- Closed-loop gain **−9.9988 / −9.891 / −9.009** for A = 10⁵ / 10³ / 100.
- Summing node (the "virtual ground"): **10 µV / 0.99 mV / 9.0 mV** pk.
- The two simulated cases with A ≥ 10³ look identical on the output trace; the difference is in the V₋ trace.

## Question 2: A new prototype's gain-of-2 amplifier output sits at −13.5 V no matter what the input does, and a scope shows that it got there in about 30 µs after power-up. The op-amp is fine. What went wrong?

* **Source & Skill Tag:** [1] §4.1.3 The golden rules (Figure 4.6, noninverting amplifier), §4.1.1 Feedback and op-amps | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The op-amp's inputs are swapped: the feedback divider is connected to the **non-inverting** input and the signal to the inverting one. That turns negative feedback into **positive feedback**. Any output change is fed back in the direction that increases it, so the loop gain is above 1 and the output runs away to a supply rail, **−13.5 V** here (reached in **29 µs**), and stays there. It is a latch (a Schmitt-trigger type circuit): with `V₊ = V_out/2` it only flips back when the input exceeds half the saturation voltage, about **±6.7 V**, so a 1 V signal does nothing. The correctly wired circuit (signal on +, divider to −) gives exactly **2.00 V** peak for 1 V in. When an op-amp output is stuck at a rail, first check that the feedback goes to the **inverting** input, and that this input actually follows the other one.

* **2. Step-by-Step Calculation:**
1. Divider: R₁ = R₂ = 10 kΩ, so the feedback fraction `β = 1/2`.
2. Negative feedback (correct): `V_out = A(V₊ − βV_out)` → `V_out = V_in·A/(1 + βA) ≈ V_in/β = 2 V_in` (simulated **2.00 V** pk for 1 V pk).
3. Positive feedback (swapped): `V_out = A(βV_out − V_in)` → `V_out(1 − βA) = −A·V_in`, which has no stable linear solution for `βA > 1`: the output grows exponentially with time constant `τ ≈ 1/(2π·GBW·β) ≈ 0.3 µs` and saturates.
4. Latch levels: `±V_sat = ±13.5 V`; the flip threshold at the − input is `V_sat·β = 6.7 V`, much larger than the 1 V input.
5. Simulated: the output reaches **−13.47 V** after **0.029 ms** (the initial offset of the model decides the sign).

* **3. Tricky Points Top Companies Ask:**
- **Same symptom from other causes:** a broken or missing feedback connection (open loop gives a rail-to-rail output), an input pulled beyond the common-mode range, or a floating input.
- **Quick bench test:** probe both inputs: with negative feedback they track within a few mV; a 1 V difference with a saturated output is the signature of a latch or open loop.
- **Phase reversal** in some op-amps (input beyond its common-mode range) can also make the loop positive and latch the output.
- **Layout and schematic symbols:** inverting and non-inverting inputs are swapped between op-amp footprints and pinouts more often than you'd think; check the datasheet pin numbers against the symbol.
- **Intentional positive feedback** is a comparator with hysteresis (Schmitt trigger); the same circuit as above is useful once you drive the input past ±V_sat/2.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Feedback goes to the minus input.**" If the output is stuck at a rail, check the feedback polarity first.

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_2.svg)
KiCad source: `schematics/kicad/q4_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain-of-2 amplifier output with correct wiring versus swapped inputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_2.png)

**Key points (from the simulation):**

- Correct wiring: **2.00 V** pk output for 1 V pk input.
- Swapped inputs: output stuck at **−13.5 V** from **29 µs** on, for the whole 20 ms record.
- To flip the latch the input must exceed ≈ **±6.7 V**.

## Question 3: A 5 V rail made from 12 V with a MOSFET pass element sags from 5.04 V to 4.55 V when the load goes from 0.1 A to 1 A. Putting an op-amp around the same MOSFET fixes it. How, and what does the step response look like?

* **Source & Skill Tag:** [1] §4.1.1 Feedback and op-amps (Figures 4.1–4.2, negative feedback principle), §4.2.5 Current sources | Power Electronics & BMS
* **1. Direct Answer:**
A MOSFET source follower with a fixed gate voltage has an output impedance of `1/g_m`: as the load rises, `V_GS` must rise, so the output falls (**5.04 V → 4.55 V, −484 mV** here). Negative feedback measures the output through a 10 k/10 k divider, compares it with a 2.5 V reference, and lets the op-amp adjust the gate voltage until the output is exactly `2.5 V × (1 + R₁/R₂) = 5 V`. The output now stays at **4.9999 V** at both loads: the closed-loop output resistance is `(1/g_m)/(1 + loop gain)`, microohms instead of 0.5 Ω. Feedback isn't instant: on a 0.1 → 1 A step the output dips to **4.63 V** briefly (tens of µs), and rises by 0.3 V when the load is removed, until the loop catches up. The 1 kΩ gate resistor and 1 nF capacitor keep the loop stable despite the MOSFET's gate capacitance.

* **2. Step-by-Step Calculation:**
1. No feedback: k = 2 A/V², V_th = 2 V, V_G = 7.26 V: at 0.1 A `V_GS = 2 + √(0.1/2) = 2.22 V` → **5.04 V**; at 1 A `V_GS = 2 + 0.71 = 2.71 V` → **4.55 V** (simulated 5.0364 V, 4.5528 V).
2. Output resistance: `1/g_m = 1/(2√(k·I)) ≈ 0.54 Ω` at 0.1 A and 0.35 Ω at 1 A, so `ΔV ≈ 0.9 A × 0.5 Ω ≈ 0.45 V`.
3. With feedback: loop gain `A_OL·g_m·R_L`-type products of order 10⁴–10⁵, so the error is `ΔV/(1 + T)`: below 0.1 mV (simulated **−0.0 mV**, 4.9999 V both).
4. Setpoint: `V_out = V_ref(1 + R₁/R₂) = 2.5 × 2 = 5.0 V`.
5. Transient: the 10 µF output capacitor supplies the 0.9 A step while the loop slews the gate: `ΔV ≈ I·t/C = 0.9 A × 4 µs/10 µF ≈ 0.4 V` (simulated dip to **4.63 V**).

* **3. Tricky Points Top Companies Ask:**
- **Stability:** a MOSFET gate is a capacitive load for the op-amp output. The small series resistor and a feedback capacitor (here 1 kΩ and 1 nF) restore phase margin; without them the loop rings or oscillates (T4.10).
- **Dropout and headroom:** an n-channel follower needs its gate above the output by V_GS, which in this case needs the op-amp to reach about 7.3 V from a 12 V supply; low-dropout regulators use a p-channel pass element for this reason.
- **Load-transient response** is set by the output capacitor and loop bandwidth, not by the DC accuracy; a quick check on the bench is a 0.1 → 1 A load step.
- **Reference and divider accuracy** now set the output accuracy; use 0.1 % resistors if the rail must be within 0.5 %.
- **Power in the pass device** is (12 − 5) V × 1 A = 7 W at full load; the feedback doesn't reduce it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Feedback divides the output resistance by (1 + loop gain).**" Put the loop around whatever is non-ideal, including the pass transistor.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_3.svg)
KiCad source: `schematics/kicad/q4_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 5 V output for a 0.1 A to 1 A load step with a fixed MOSFET gate voltage and with an op-amp feedback loop](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_3.png)

**Key points (from the simulation):**

- Fixed gate: **5.036 V** at 0.1 A, **4.553 V** at 1 A (−484 mV).
- With the op-amp loop: **4.9999 V** at both currents.
- Load-step transient with feedback: dip to **4.63 V**; +0.3 V overshoot when the load is removed.

## Question 4: An inverting amplifier with gain −10 uses an op-amp with a 1 MHz gain-bandwidth product. A scope on the "virtual ground" shows a clean 0 V at 100 Hz, but a visible signal at 100 kHz, where the gain is also falling. Explain, and where on the PCB does it matter?

* **Source & Skill Tag:** [1] §4.1.3 The golden rules, §4.4.1 Departure from ideal op-amp performance (Figure 4.47, gain versus frequency) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The open-loop gain falls with frequency as `A(f) = GBW/f` above the op-amp's dominant pole. The summing node sits at `V₋ = V_out/A`, so it is a good "virtual ground" only while A is large. The simulation gives `|V₋/V_in|` = **0.001 at 100 Hz**, **0.10 at 10 kHz** and **0.67 at 100 kHz**, rising to about 0.9 at 1 MHz where the op-amp has no gain left. The closed-loop gain stays at 10 until the loop gain `A/(1 + R₂/R₁) = A/11` falls near 1: the −3 dB point is at **84 kHz** (GBW/11 = 91 kHz). So the summing node is a much worse ground than it looks at signal frequencies, which matters on the board: any stray capacitance at that node (a long trace, a connector, a photodiode) acts against a non-zero impedance and forms a noise-gain peak and phase shift (T4.10). Keep the summing node short and compact, and keep it away from digital lines.

* **2. Step-by-Step Calculation:**
1. Noise gain `1 + R₂/R₁ = 11`; loop gain `T(f) = A(f)/11 = GBW/(11 f)`.
2. Summing-node ratio `|V₋/V_in| = |G|/A(f)`: at 100 Hz, `10/10⁴ = 1.0 × 10⁻³` (simulated **1.0 × 10⁻³**); at 10 kHz, `10/100 = 0.10` (simulated **0.100**); at 100 kHz, `|A| = 10` and `|G|` is 6.7 → **0.673** (simulated).
3. Closed-loop −3 dB frequency: `GBW/(1 + R₂/R₁) = 1 MHz/11 = 91 kHz` (simulated **84 kHz**, the extra drop is the output resistance and a second pole in the model).
4. Gain at 10 kHz: 9.94 (−0.6 %); at 100 kHz 6.73.

* **3. Tricky Points Top Companies Ask:**
- **The virtual ground is only as good as the loop gain at that frequency:** high-speed signals (photodiode amplifiers, ADC drivers) see a non-zero impedance at the summing node of `R_f/(1 + A)`.
- **Gain-bandwidth tradeoff:** halving the closed-loop gain doubles the bandwidth; a gain of 10 with a 1 MHz op-amp is limited to about 100 kHz, regardless of the resistor values.
- **Summing-node capacitance (C_in + stray)** with R₂ creates a zero in the noise gain; if not compensated by a feedback capacitor, the amplifier peaks or rings (T4.10).
- **PCB guidance:** put R₁ and R₂ right at the op-amp pins, route the summing-node trace over a clear area of ground plane that has been cut away under it (to lower stray C), and guard it if it is high impedance.
- **Probing the node** with a 10 pF scope probe adds capacitance exactly where you don't want it; observe it with a high-impedance active probe or look at the output instead.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Closed-loop bandwidth ≈ GBW/noise gain.**" Virtual ground error = V_out/A(f): good at DC, poor near the bandwidth.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_4.svg)
KiCad source: `schematics/kicad/q4_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: closed-loop gain and summing-node voltage versus frequency for a gain of −10 with a 1 MHz GBW op-amp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_4.png)

**Key points (from the simulation):**

- Summing node |V₋/V_in|: **1.0 × 10⁻³** at 100 Hz, **0.100** at 10 kHz, **0.673** at 100 kHz.
- Closed-loop gain: **9.999 / 9.939 / 6.725** at the same frequencies; −3 dB at **84 kHz**.

## Question 5: A non-inverting amplifier uses R₂ = 9 kΩ and R₁ = 1 kΩ. The datasheet says the op-amp's open-loop gain may be anywhere from 10³ to 10⁶. How much can the closed-loop gain change, and why is that useful?

* **Source & Skill Tag:** [1] §4.1.1 Feedback and op-amps (Figure 4.1, gain desensitisation), §4.2.2 Noninverting amplifier (Figure 4.6) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The closed-loop gain is `G = (1 + R₂/R₁)/(1 + (1 + R₂/R₁)/A)`: it depends on the resistor ratio and only weakly on A. With an ideal gain of 10, the simulated gain is **9.901** for A = 10³, **9.990** for 10⁴, **9.999** for 10⁵ and **9.9999** for 10⁶. A 1000× spread in open-loop gain changes the result by only **1 %**, and a 10× change (10⁴ to 10⁵) by 0.09 %. This is the essence of negative feedback: trade a huge, unreliable gain for a smaller, precise one. The accuracy is then set by the **resistors** (0.1 % parts give 0.2 % gain error) rather than by the transistors inside the op-amp. The price is the gain-bandwidth tradeoff (Q4.4).

* **2. Step-by-Step Calculation:**
1. Ideal gain: `1 + R₂/R₁ = 1 + 9 k/1 k = 10`.
2. Feedback factor `β = R₁/(R₁ + R₂) = 0.1`, so loop gain `T = Aβ`.
3. `G = A/(1 + Aβ) = (1/β)·T/(1 + T)`: A = 10³ → `T = 100` → `10 × 100/101 = 9.901` (simulated **9.90098**).
4. A = 10⁴: `T = 1000` → **9.990**; 10⁵: **9.999**; 10⁶: **9.99990** (simulated 9.99001, 9.99900, 9.99990).
5. Error ≈ `1/T = 1/(Aβ)` = 1 %, 0.1 %, 0.01 %, 0.001 % (simulated −0.990 %, −0.0999 %, −0.0100 %, −0.0010 %).

* **3. Tricky Points Top Companies Ask:**
- **"Desensitisation" applies to anything inside the loop:** gain variation, distortion and output-stage nonlinearity are all reduced by `1 + T`. Things outside the loop (resistor tolerance, the input offset) are not.
- **DC gain is not the whole story:** at 10 kHz the op-amp's A may be only 100 (GBW 1 MHz), so the real accuracy there is 10 %, not 0.01 % (Q4.4).
- **Resistor tolerance sets the floor:** 1 % resistors in a gain of 10 give about ±1.8 % gain error, far above what A contributes.
- **A can also vary with load and supply:** the datasheet's "A_VOL minimum" is specified at a given load; heavy load reduces it.
- **Feedback can't fix what the loop can't see:** errors at the input (offset voltage, bias current) and at the sense point (the resistor divider) pass through.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Closed-loop gain ≈ 1/β, error ≈ 1/(A·β).**" Gain error is the reciprocal of the loop gain.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_5.svg)
KiCad source: `schematics/kicad/q4_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: closed-loop gain of a gain-of-10 non-inverting amplifier versus open-loop gain from 10³ to 10⁶](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_5.png)

**Key points (from the simulation):**

- Closed-loop gain **9.901 / 9.990 / 9.999 / 9.9999** for A = 10³ / 10⁴ / 10⁵ / 10⁶.
- A 1000× change in A changes the gain by only **0.99 %**.

## Topic reference — T4.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.1.1 | Feedback and op-amps | 223–224 | Q4.3, Q4.5 |
| §4.1.2 | Operational amplifiers | 224–225 | Q4.1 |
| §4.1.3 | The golden rules | 225 | Q4.1, Q4.2, Q4.4 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.2 Basic Op-Amp Circuits: Inverting, Non-Inverting, Follower, Difference Amplifier

## Question 6: An inverting amplifier with R₁ = 10 kΩ and R₂ = 100 kΩ should have a gain of −10, but when fed from a 10 kΩ sensor it measures −5. Where did half the signal go, and what is the input impedance of this stage?

* **Source & Skill Tag:** [1] §4.2.1 Inverting amplifier (Figure 4.5, input impedance) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The input impedance of an inverting amplifier is simply **R₁**, because the summing node is held at a virtual ground and R₁ is therefore connected between the source and ground. A source with its own 10 kΩ output resistance forms a divider with R₁: only **half** of the source voltage appears across R₁ (**0.050 V pk of 0.1 V** in the simulation), so the gain from the open-circuit source voltage is `−R₂/(R_s + R₁) =` **−5.00**, not −10. The op-amp is behaving perfectly; the sensor is being loaded. The cure is a source resistance that is small compared with R₁, or a **buffer** (a follower) between the source and the amplifier, or a **non-inverting** stage, whose input impedance is enormous.

* **2. Step-by-Step Calculation:**
1. Virtual ground: `V₋ ≈ 0`, so `I_in = V_s/(R_s + R₁)` regardless of the feedback network.
2. Voltage at R₁: `V_s·R₁/(R_s + R₁) = 0.1 × 10/20 = 0.050 V` pk (simulated **0.0500 V**).
3. Gain from the open-circuit source voltage: `−R₂/(R_s + R₁) = −100 k/20 k = −5` (simulated **5.000**, inverted output).
4. With an ideal source (R_s ≈ 0) the same circuit gives −10, as expected.
5. To get −10 from this sensor: choose `R₁ = R_s·k` large (e.g. 1 MΩ, R₂ = 10 MΩ), at the cost of more noise and more bias-current error; or buffer it.

* **3. Tricky Points Top Companies Ask:**
- **Source impedance is part of R₁:** audio inputs, sensors and potentiometers all have output resistances; include them in the gain calculation, and watch for the gain changing when the source changes (a pot wiper moving).
- **Noise gain is not signal gain:** the source resistance doesn't change the loop's noise gain `1 + R₂/R₁`; the op-amp sees `1 + R₂/(R_s + R₁)` here, which affects noise and bandwidth.
- **Inverting amplifiers are not high-Z:** for a high-impedance source (piezo, photodiode, pH electrode) use a non-inverting stage or a transimpedance stage with a current input.
- **AC coupling at the input** adds a high-pass with R₁, so `R₁C_in` also sets the low-frequency corner.
- **Check on the bench** by measuring the voltage at the R₁ input with the amplifier connected and disconnected: a drop means loading.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Inverting amp: Z_in = R₁. Non-inverting amp: Z_in ≈ ∞.**" The source sees R_s + R₁ in series.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_6.svg)
KiCad source: `schematics/kicad/q4_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: inverting amplifier fed from a 10 kΩ source, showing the loaded input and the output](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_6.png)

**Key points (from the simulation):**

- Only **0.050 V pk** of the 0.1 V source reaches R₁.
- Closed-loop gain from the source: **−5.00** instead of −10.

## Question 7: A unity-gain follower must pass a ±14 V signal into a 1 kΩ load. With ±15 V supplies, it clips at about ±13.1 V; with ±5 V supplies at ±3.8 V. Why, and what should you check on the datasheet?

* **Source & Skill Tag:** [1] §4.2.3 Follower (Figure 4.8), §4.4.1 Departure from ideal op-amp performance (output swing, Figures 4.44–4.46) | Power Electronics & BMS
* **1. Direct Answer:**
A follower has a gain of exactly 1 and its output equals its input, so you might expect it to work up to the supply voltage. But the output stage can't reach the rails: a bipolar or CMOS output needs some **headroom** (here 1.6 V below the 15 V supply with a light load; 1.1 V with the 5 V supplies), and the headroom grows with load current. In the simulation the output follows the input exactly (gain **1.0000**) until it clips at **+13.1 V / −13.1 V** with ±15 V supplies (limit 13.4 V minus 25 Ω × 13 mA) and **+3.8 V / −3.9 V** with ±5 V supplies. Datasheets give the "output voltage swing" at a specified load; "rail-to-rail" parts come within millivolts at light load, but still lose I·R_out at heavy load (see §4.6).

* **2. Step-by-Step Calculation:**
1. Output swing limit with ±15 V: `V_sat ≈ 15 − 1.6 = 13.4 V` (model).
2. With a 1 kΩ load: `I_L = 13 mA` flows through the 25 Ω output resistance, which costs `13 mA × 25 Ω ≈ 0.3 V`: output clips at **13.1 V** (simulated +13.07 / −13.10 V).
3. With ±5 V supplies: limit 3.9 V, with the load drop **3.8 V** (simulated +3.80 / −3.91 V).
4. Gain inside the linear range: `V_out/V_in = 1.0000` at 2 V (simulated).
5. Common-mode range: the input also has limits, which are often 1–2 V inside the supplies for a classic op-amp; a follower sees the whole signal on both inputs, so its input range matters just as much as its output range.

* **3. Tricky Points Top Companies Ask:**
- **Single-supply, low-voltage systems** (3.3 V, 5 V) need rail-to-rail input *and* output parts for a follower to use the full range; check both specs.
- **Load changes the swing:** a datasheet's ±13.5 V swing at 10 kΩ can become ±10 V at 600 Ω (headphone and line drivers).
- **Phase reversal:** some op-amps flip the output when the input exceeds the common-mode range, which can latch an amplifier; the follower is the circuit most exposed to it.
- **Supply sag:** on a battery, the usable swing shrinks as the cells discharge; design for the end-of-discharge voltage.
- **Slew and bandwidth** also limit a follower at large signals (T4.5), so a clipped waveform that looks "rounded" can be slew-limited, not saturated.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain 1 doesn't mean no limits: the output stays 1–2 V inside the rails unless the part is rail-to-rail, and sags further under load.**" Check swing at your load.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_7.svg)
KiCad source: `schematics/kicad/q4_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: transfer curve of a unity-gain follower into 1 kΩ with ±15 V and ±5 V supplies](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_7.png)

**Key points (from the simulation):**

- Follower gain **1.0000** inside the linear range.
- ±15 V supplies: clips at **±13.1 V**; ±5 V supplies: clips at **+3.8 / −3.9 V**.

## Question 8: A difference amplifier with a gain of 10 (10 kΩ/100 kΩ) amplifies the small voltage across a current-sense shunt that sits on a 5 V common-mode level. With 1 % resistors the output shows a −46 mV offset that depends on the common-mode voltage. Why, and what CMRR do you get?

* **Source & Skill Tag:** [1] §4.2.4 Difference amplifier (Figure 4.9, matched resistors and CMRR) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A difference amplifier subtracts its two inputs: `V_out = (R₂/R₁)(V₊ − V₋)` *only if* the two resistor ratios are equal, `R₄/R₃ = R₂/R₁`. Any mismatch converts a common-mode signal into a differential error. With R₄ low by **0.1 %** the common-mode gain is **−9.1 × 10⁻⁴**, so the CMRR is `20 log(10/9.1×10⁻⁴) =` **81 dB** (−4.5 mV at 4.9 V common mode); with **1 %** it is **−9.2 × 10⁻³**, i.e. **61 dB** and **−46 mV** at 4.9 V. The op-amp's own CMRR (100+ dB) is irrelevant here: **resistor matching sets the CMRR** (four worst-case 1 % resistors limit it to about 49 dB at a gain of 10). For good CMRR use resistor networks with ratio-matched tracking (0.01 %), a laser-trimmed difference-amplifier IC, or an instrumentation amplifier; on the PCB keep both input traces identical in length, routing and impedance.

* **2. Step-by-Step Calculation:**
1. Ideal gain `R₂/R₁ = 100 k/10 k = 10` (both inputs get the same divider ratio).
2. Common-mode gain with R₄ low by δ: `A_cm ≈ −δ·R₂/(R₁ + R₂) ≈ −δ × 0.91`.
3. δ = 0.1 %: `A_cm = −9.1 × 10⁻⁴` (simulated **−9.10 × 10⁻⁴**); CMRR `= 20 log(10/9.1×10⁻⁴) = 80.8 dB` (simulated **80.8 dB**).
4. δ = 1 %: `A_cm = −9.1 × 10⁻³` (simulated **−9.17 × 10⁻³**); CMRR **60.7 dB**; at 4.9 V common mode the output error is `−9.17 mV/V × 4.9 V ≈` **−45 mV** (simulated −46 mV).
5. Worst case with four resistors at ±1 %: `CMRR ≈ (1 + G)/(4 × tolerance) = 11/0.04 = 275` → about **49 dB**.

* **3. Tricky Points Top Companies Ask:**
- **Input impedance is low and unequal:** the + input sees `R₃ + R₄`, the − input sees `R₁` (plus the source); an unbalanced source impedance also degrades CMRR, since it adds in series with R₁ or R₃.
- **CMRR falls with frequency** (resistor capacitance, op-amp loop gain), so a 100 Hz CMRR spec says little about 100 kHz switching noise.
- **High-side shunt sensing** needs a gain of 20–100 and the shunt's common-mode level can reach tens of volts: use a part rated for that common-mode range (current-sense amplifiers).
- **Layout:** a Kelvin connection at the shunt (two separate sense traces), routed as a pair with a ground guard; unequal trace resistance or a stray thermocouple at a solder joint adds directly to the error.
- **Instrumentation amplifiers** buffer both inputs, which restores high impedance and equal source loading, at the cost of two extra op-amps (T4.9 area).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Diff-amp CMRR ≈ 1/(resistor mismatch): 0.1 % → 60 dB for unity gain, ~80 dB at gain 10.**" Match the ratios, not the values.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_8.svg)
KiCad source: `schematics/kicad/q4_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: difference-amplifier output versus common-mode input voltage for matched and mismatched resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_8.png)

**Key points (from the simulation):**

- Matched resistors: **0 mV** error for any common-mode level (ideal op-amp).
- R₄ low by 0.1 %: A_cm **−9.1 × 10⁻⁴**, CMRR **81 dB**; low by 1 %: A_cm **−9.2 × 10⁻³**, CMRR **61 dB** (**−46 mV** at 4.9 V).

## Question 9: You need to mix three audio-band signals (0.5 V at 1 kHz, 0.25 V at 3 kHz, 0.125 V at 7 kHz) with weights 1, 1 and ½ using one op-amp. How do you build it, and why don't the sources load each other?

* **Source & Skill Tag:** [1] §4.3.1 Linear circuits (Figure 4.24, summing amplifier), §4.2.1 Inverting amplifier | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Connect each source through its own resistor to the inverting input of an inverting amplifier: `V_out = −R_f(V_A/R_A + V_B/R_B + V_C/R_C)`. With R_f = 10 kΩ, R_A = R_B = 10 kΩ and R_C = 20 kΩ the weights are 1, 1 and ½. Because the summing node is a **virtual ground** (it moves only **1.8 µV pk** in the simulation), each resistor sees a 0 V node: the current from each source depends only on its own voltage and resistor, so the sources do not interact. The simulated output matches the ideal sum to **28 µV**, and the three tones appear with amplitudes **0.500 V, 0.250 V and 0.0625 V**. This is how mixers, DAC output stages (R-2R and weighted-resistor DACs) and offset-trim circuits work. On the bench, if one channel's level changes when another is plugged in, the summing node isn't a virtual ground, so check for saturation, a missing feedback path or a slow op-amp.

* **2. Step-by-Step Calculation:**
1. Currents into the node: `i_A = V_A/10 k`, `i_B = V_B/10 k`, `i_C = V_C/20 k`; all flow through R_f.
2. `V_out = −10 k × (V_A/10 k + V_B/10 k + V_C/20 k) = −(V_A + V_B + V_C/2)`.
3. Tone amplitudes: 1 kHz `1 × 0.5 = 0.500 V`, 3 kHz `1 × 0.25 = 0.250 V`, 7 kHz `0.5 × 0.125 = 0.0625 V` (simulated **0.5000, 0.2500, 0.0625 V**).
4. Peak output about 0.5 V; error vs the ideal sum **2.8 × 10⁻⁵ V**.
5. Noise gain `1 + R_f/(R_A ∥ R_B ∥ R_C) = 1 + 10 k/4 k = 3.5`: each added input raises the noise gain.

* **3. Tricky Points Top Companies Ask:**
- **Each input's gain is set independently** by its own resistor, which is why weighted summers are used in DAC circuits and in trimming offsets.
- **Output is inverted:** add a second inverting stage (or sum the inverted signals) if polarity matters.
- **Noise gain grows with the number of inputs,** so bandwidth falls as you add channels: a 1 MHz op-amp with a noise gain of 3.5 has about 290 kHz of closed-loop bandwidth.
- **Source impedance adds to each input resistor,** changing that channel's weight (Q4.6).
- **Crosstalk in practice** comes from the op-amp at high frequency (when the virtual ground degrades, Q4.4) and from PCB coupling between the input traces, not from the summing principle.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The summing node is ground, so every input resistor works alone.**" V_out = −R_f·Σ(V_i/R_i).

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_9.svg)
KiCad source: `schematics/kicad/q4_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: summing-amplifier output for three tones compared with the ideal sum, and the three tone amplitudes](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_9.png)

**Key points (from the simulation):**

- Output equals the ideal `−(V_A + V_B + V_C/2)` to within **28 µV**.
- Tone amplitudes **0.500 / 0.250 / 0.0625 V** at 1 / 3 / 7 kHz.
- The summing node moves only **1.8 µV pk**.

## Question 10: An op-amp follower drives a long cable or a large capacitor (modelled as 10 nF) and its step response rings with 64 % overshoot. What is wrong, and how do you fix it without changing the op-amp?

* **Source & Skill Tag:** [1] §4.2.3 Follower, §4.6.2 Capacitive loads (Figures 4.78–4.79) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An op-amp's output has a resistance (here 100 Ω). With a capacitive load it forms a low-pass `1/(2π·R_out·C_L) =` **160 kHz** *inside the feedback loop*, on top of the amplifier's own response, and adds phase lag near the unity-gain frequency (2 MHz here). The phase margin collapses: the simulated 0 → 1 V step overshoots by **64 %** and rings for **7.4 µs**. The fix is to **isolate the load**: put a small resistor (here **50 Ω**) in series with the output, and close the loop around the op-amp at high frequency (a 4.7 nF capacitor from the output pin back to the inverting input) while DC and low-frequency feedback are taken from the load itself through a 1 kΩ resistor (dual-path feedback). Overshoot falls to **10 %**. Datasheets for op-amps that drive capacitive loads specify a safe C_L (e.g. 100 pF for many parts); for bigger loads use an isolation resistor, a buffer, or a part rated for it.

* **2. Step-by-Step Calculation:**
1. Pole from the output resistance and load: `f_p = 1/(2π × 100 Ω × 10 nF) = 159 kHz`.
2. Loop gain of a follower: `T(f) = GBW/f` with GBW = 2 MHz → crossover at 2 MHz, where the extra pole contributes `atan(2 MHz/159 kHz) ≈ 85°` of lag: phase margin ≈ `90° − 85° ≈ 5°`, i.e. severe ringing (simulated overshoot **63.9 %**, settling **7.4 µs**).
3. With the isolation resistor and the HF path through C₂: the loop sees the op-amp pin driving only a small capacitive divider at high frequency, so the load pole no longer sits in the loop (simulated overshoot **9.6 %**, settling **8.6 µs** to 2 %: the slow tail is the isolation resistor charging the cable capacitance).
4. DC accuracy: the 1 kΩ resistor senses the load voltage, so the 50 Ω series resistor causes no DC error (the amplifier output is exactly 1.0000 V at DC).
5. Price: the 50 Ω resistor and the load capacitor now form a 320 kHz low-pass for fast signals at the load (`1/(2π × 50 Ω × 10 nF)`).

* **3. Tricky Points Top Companies Ask:**
- **A bare series resistor** (no feedback from the load) makes the output voltage depend on the load current: fine for a capacitive load at DC, but not for a resistive load.
- **Datasheet Figure "Overshoot versus capacitive load"** tells you the safe C_L for the part; typical values range from 20 pF (fast parts) to 1 nF or more (ones designed for it).
- **Symptoms on the bench:** a clean step at the op-amp pin but ringing at the load, or an oscillation of tens of kHz–MHz that disappears when you unplug the cable.
- **Rail-splitter and reference buffers** are classic victims: a decoupling capacitor on the output (T4.8) can make the buffer oscillate.
- **Output filters and ADC drivers** use the same trick on purpose: an RC isolation network between a driver op-amp and the ADC sampling capacitor.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**R_out × C_L is a pole in your loop: isolate it with a series R and a high-frequency feedback path.**" Keep C_L under the datasheet limit.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_10.svg)
KiCad source: `schematics/kicad/q4_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step response of a follower driving 10 nF directly and with an isolation resistor and dual-path feedback](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_10.png)

**Key points (from the simulation):**

- Direct drive of 10 nF: **64 %** overshoot, rings for **7.4 µs**.
- 50 Ω isolation with dual-path feedback (1 kΩ + 4.7 nF): **10 %** overshoot, settles in **8.6 µs**.

## Topic reference — T4.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.2.1 | Inverting amplifier | 225–226 | Q4.6, Q4.9 |
| §4.2.2 | Noninverting amplifier | 226–227 | background |
| §4.2.3 | Follower | 227 | Q4.7, Q4.10 |
| §4.2.4 | Difference amplifier | 227–228 | Q4.8 |
| §4.3.1 | Linear circuits (summing amplifier) | 232–236 | Q4.9 |
| §4.4.1 | Departure from ideal op-amp performance | 243–249 | Q4.7 |
| §4.6.2 | Capacitive loads | 264–265 | Q4.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.3 Op-Amp Current Sources and Integrators; Basic Cautions

## Question 11: You need a precise 1 mA current through a load that can't be grounded (a floating sensor or LED string), with a 1 V control voltage. How do you build it with one op-amp, and what limits the load range?

* **Source & Skill Tag:** [1] §4.2.5 Current sources (Figure 4.12, floating load) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Put the load between the op-amp output and its **inverting** input, and a sense resistor R from the inverting input to ground. Negative feedback forces `V₋ = V_in`, so the current through R is `V_in/R`; the (almost) zero input current means that all of it flows through the load. With V_in = 1 V and R = 1 kΩ the simulated current is **1.0000 mA** for loads from **10 Ω to 12 kΩ**, constant to 0.01 %. The output voltage is `I(R_L + R)`, so it rises from 1.0 V to 13.0 V; at R_L = 15 kΩ it would need 16 V, the output stops at its **13.4 V** limit and the current drops to **0.84 mA** (0.64 mA at 20 kΩ). The *compliance* (the largest load the source can drive) is set by the supply, not by the feedback.

* **2. Step-by-Step Calculation:**
1. Golden rule 1: `V₋ = V₊ = V_in = 1 V`.
2. Golden rule 2: the − input draws no current, so `I_load = V₋/R = 1 V/1 kΩ = 1.000 mA`, independent of R_L (simulated **1.0000 mA**).
3. Output voltage: `V_out = I(R_L + R) = 1 mA × (R_L + 1 kΩ)`: 1.01 V at 10 Ω, 6.0 V at 5 kΩ, **11.0 V at 10 kΩ**, 13.0 V at 12 kΩ (all simulated).
4. Compliance: `R_L,max = (V_out,max − V_in)/I = (13.4 − 1)/1 mA ≈ 12.4 kΩ`; beyond that the current is `13.4 V/(R_L + R)`: 15 kΩ → 0.84 mA (simulated **0.84 mA**).
5. Resolution: the accuracy is set by R and V_in (0.1 % parts → 0.1 %), plus the op-amp's V_os/V_in and bias current.

* **3. Tricky Points Top Companies Ask:**
- **The load floats:** neither terminal is at ground. If the load must be grounded, a Howland current source (a bridge with positive feedback) or a transistor-based source is needed.
- **Input-current error:** the op-amp's bias current adds to or subtracts from the load current. For µA-level currents use a FET-input op-amp.
- **Stability:** a reactive load (inductor, capacitor) can add phase shift in the loop; a series resistor or a small feedback capacitor may be needed (T4.10).
- **Power dissipation and thermal drift in R:** the sense resistor drifts with temperature, so use a low-TCR part for a precision current.
- **Current range:** an op-amp output can only deliver 10–40 mA; for amps use a transistor in the loop (Q4.12).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**I = V_in/R, whatever the load, until the output runs out of volts.**" Compliance = rail − V_in − headroom.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_11.svg)
KiCad source: `schematics/kicad/q4_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load current and op-amp output voltage versus load resistance for the floating-load current source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_11.png)

**Key points (from the simulation):**

- **1.0000 mA** for R_L from 10 Ω to 12 kΩ; output voltage rises from 1.0 V to **13.0 V**.
- At 15 kΩ the output saturates at **13.4 V** and the current falls to **0.84 mA**.

## Question 12: A battery tester must pull a constant 1 A from sources of 12 V into loads from 0.5 Ω to 10.5 Ω. An op-amp alone can't deliver 1 A. How do you add a power MOSFET, and where does the heat go?

* **Source & Skill Tag:** [1] §4.2.5 Current sources (Figure 4.13, transistor in the loop), §3.3 Field-effect transistors | Power Electronics & BMS
* **1. Direct Answer:**
Put an n-channel power MOSFET in series with the load and a 1 Ω sense resistor from its source to ground; the op-amp compares the sense-resistor voltage with the 1 V control input and drives the **gate** so they are equal. The current is `V_in/R_S = 1 A` and the MOSFET passes whatever drain voltage it has to drop. The simulation holds **1.0000 A** for every load from 0.5 Ω to 10.5 Ω, while the MOSFET absorbs `(V_supply − V_in − I·R_L)·I`: **10.5 W** with a 0.5 Ω load, **7.0 W** at 4 Ω, **1.0 W** at 10 Ω. A MOSFET gate draws no DC current, unlike a bipolar base, so there is no base-current error. The price is heat: the pass device must be on a heat sink sized for the worst-case drop. The same circuit with a PWM or DAC-controlled V_in is an electronic load.

* **2. Step-by-Step Calculation:**
1. Loop: `V_in = I·R_S` → `I = 1 V/1 Ω = 1.000 A` (simulated **1.0000 A** for all loads).
2. Drain voltage: `V_D = V_supply − I·R_L` = 11.5 V at 0.5 Ω, 8.0 V at 4 Ω, 2.0 V at 10 Ω (simulated 11.50, 8.00, 2.00 V).
3. MOSFET power: `P = (V_D − I·R_S)·I`: 10.5 W (0.5 Ω), 7.0 W (4 Ω), 1.0 W (10 Ω) (simulated 10.50, 7.00, 1.00 W).
4. Compliance: the sink works while `V_D ≥ V_DS,min + I·R_S`; with `R_L,max = (12 − 1.0 − V_DS,min)/1 A ≈ 10.5 Ω` for ~0.5 V of drain–source headroom.
5. Thermal: `θ_JA·P < T_J,max − T_amb`: 10.5 W needs a heat sink of under about 5 °C/W for a 70 °C rise.

* **3. Tricky Points Top Companies Ask:**
- **Gate capacitance** is a capacitive load for the op-amp: a series gate resistor (and a feedback compensation capacitor) are needed for stability (T4.8).
- **Safe operating area:** a MOSFET at high V_DS and high current can suffer thermal runaway or second breakdown in linear mode; check the datasheet's SOA curve, since many switching MOSFETs are not rated for linear operation.
- **Sense-resistor power and layout:** 1 W at 1 A in the 1 Ω resistor; use a 4-wire connection so the op-amp sees only the sense-resistor drop, not the ground return.
- **Dropout:** the op-amp output must reach `V_th + I·R_S` (about 3–4 V here); on a low rail use a logic-level MOSFET.
- **Source above ground:** for a high-side or floating sink, move the sense resistor and use a difference amplifier (Q4.8).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sense voltage = V_in, so I = V_in/R_S; the pass transistor burns the rest.**" P_FET = (V_supply − I·(R_L + R_S))·I.

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_12.svg)
KiCad source: `schematics/kicad/q4_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: constant 1 A sink current and MOSFET power dissipation for loads of 0.5 to 10.5 ohms](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_12.png)

**Key points (from the simulation):**

- Sink current **1.0000 A** for R_L = 0.5, 2, 4, 6, 8, 10 and 10.5 Ω.
- MOSFET dissipation **10.5 W** at 0.5 Ω falling to **0.5 W** at 10.5 Ω.

## Question 13: An inverting integrator uses R = 10 kΩ and C = 10 nF. What is the output for a 0.5 V input step, what does it do when the input returns to zero, and how do you reset it?

* **Source & Skill Tag:** [1] §4.2.6 Integrators (Figure 4.14) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
With the + input at ground, the summing node is a virtual ground, so the input current `V_in/R` flows into the feedback capacitor: `V_out = −(1/RC)∫V_in dt`. With RC = 0.1 ms and V_in = 0.5 V the output ramps at **−5.0 V/ms** (simulated **−4.99 V/ms**). When the input returns to 0 V no current flows, so the output **holds** its value (−4.99 V in the simulation) indefinitely: the capacitor is a memory. A switch across C (closed from 1.8 to 2.2 ms) discharges it and **resets** the output to **0.000 V**; when the input returns, the ramp starts again, and without a reset it continues until the op-amp reaches its output limit (**−13.4 V** here). Integrators are used for ramp generators, ADCs (dual slope) and PID controllers; the switch is a MOSFET or an analog switch.

* **2. Step-by-Step Calculation:**
1. `I = V_in/R = 0.5 V/10 kΩ = 50 µA`.
2. `dV_out/dt = −I/C = −50 µA/10 nF = −5.0 V/ms` (simulated **−4.99 V/ms**, the 0.2 % error is the finite open-loop gain).
3. Output after 1 ms: `−5 V`; at the end of the first step (0.5 ms to 1.5 ms) **−4.99 V** (simulated); held during 1.5–1.8 ms.
4. Reset: the switch closes, discharging C through its on-resistance (10 Ω here) in about `10 Ω × 10 nF = 0.1 µs`; the output returns to **0.000 V**.
5. Time to the −13.4 V limit after the second step: `13.4 V/5 V/ms = 2.7 ms`, so the output reaches it at about 5.2 ms (simulated limit −13.40 V).

* **3. Tricky Points Top Companies Ask:**
- **Initial condition:** the capacitor's initial voltage is the output's starting value: a reset circuit or a sample-and-hold decides it.
- **Choose capacitors for low leakage and dielectric absorption:** polypropylene or C0G; electrolytics and X7R leak or retain charge and produce errors, especially in sample-and-hold style circuits (T4.7).
- **Reset switch leakage** and charge injection add to the error: a JFET or a low-leakage analog switch.
- **Frequency response:** an integrator has gain `1/(2πfRC)`, unity at `1/(2πRC) = 1.6 kHz`; above the op-amp's GBW it fails as the virtual ground weakens.
- **Polarity:** the output is the *negative* integral; add an inverter or use a different topology if sign matters.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Slope = V_in/RC; no input, no change; a switch across C resets.**" Unity-gain frequency = 1/(2πRC).

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_13.svg)
KiCad source: `schematics/kicad/q4_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: integrator output for an input step, hold, reset switch and ramp to the output limit](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_13.png)

**Key points (from the simulation):**

- Ramp **−4.99 V/ms** for 0.5 V in (RC = 0.1 ms); holds **−4.99 V** when the input is 0.
- Reset: **0.000 V** after the switch closes; the second ramp ends at the **−13.4 V** output limit.

## Question 14: An integrator with its input grounded drifts to a supply rail within a fraction of a second. The op-amp's offset voltage is only 5 mV. Why, and how does a resistor across the capacitor fix it?

* **Source & Skill Tag:** [1] §4.2.6 Integrators, §4.2.7 Basic cautions for op-amp circuits (DC feedback) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An integrator has **infinite DC gain**: it integrates any DC error, including its own input offset voltage and bias current. A 5 mV offset across R = 10 kΩ drives `V_os/R = 0.5 µA` into C = 10 nF, so the output ramps at `V_os/RC = 50 V/s` (simulated **49.7 V/s**) and is at the 13.4 V rail after **262 ms** even though the input is grounded. A resistor R_f across the capacitor gives the stage a finite DC gain `1 + R_f/R`; with 1 MΩ the DC gain is 101 and the output settles at **0.505 V** (`V_os(1 + R_f/R)`) with a time constant `R_f·C =` **10 ms**. The price: below `1/(2πR_fC) = 16 Hz` the stage no longer integrates. Practical integrators therefore need either DC feedback, a reset, or a servo loop that removes the offset; precision circuits also use low-V_os, FET-input op-amps.

* **2. Step-by-Step Calculation:**
1. Offset appears at the + input; the − input is held to the same voltage, so `I_R = V_os/R = 5 mV/10 kΩ = 0.5 µA` flows through R into the capacitor.
2. Ramp rate: `dV/dt = I/C = 0.5 µA/10 nF = 50 V/s` (simulated **49.7 V/s**).
3. Time to the rail: `13.4 V/50 V/s ≈ 270 ms` (simulated at 13.0 V after **262 ms**, limit **13.4 V**).
4. With R_f = 1 MΩ: DC gain `1 + R_f/R = 101`, so `V_out,DC = 5 mV × 101 = 0.505 V` (simulated **0.505 V**).
5. Time constant: `τ = R_f·C = 1 MΩ × 10 nF = 10 ms`; settling in about 5τ = 50 ms (as in the plot).

* **3. Tricky Points Top Companies Ask:**
- **Bias current is a second error source:** `I_B` flows into the integrating capacitor too; a resistor equal to R from the + input to ground cancels its first-order effect (for matched bias currents).
- **Offset and bias drift with temperature**, so a one-time trim doesn't hold; this is why DC-coupled integrators use a servo or a reset.
- **Why not a bigger R_f?** It lowers the lower corner `1/(2πR_fC)` but raises the DC error; pick the corner to be 10–100× below the lowest frequency of interest.
- **Real-world cases:** a PID controller's integrator saturates (wind-up) in the same way when the error doesn't average to zero.
- **Chopper-stabilised op-amps** reduce V_os to µV, extending the usable integration time.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Infinite DC gain means any offset runs away at V_os/RC.**" Add R_f for finite gain, or reset.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_14.svg)
KiCad source: `schematics/kicad/q4_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: integrator output with a 5 mV offset, with and without a 1 megohm resistor across the capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_14.png)

**Key points (from the simulation):**

- Pure integrator: ramp **49.7 V/s**, at the rail after **262 ms**.
- With 1 MΩ across C: the output settles at **0.505 V** with a **10 ms** time constant.

## Question 15: A gain-of-11 amplifier is AC-coupled through a 10 nF capacitor, and the op-amp input bias current is 1 µA. The output sits at the rail in 12 ms. What is missing?

* **Source & Skill Tag:** [1] §4.2.7 Basic cautions for op-amp circuits (Figure 4.15, input bias current), §4.4.1 Departure from ideal op-amp performance | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Every op-amp input needs a **DC path to ground** (or to a defined voltage) for its bias current. Here the + input sees only the coupling capacitor, so the 1 µA bias current has nowhere to go but into the capacitor: it charges C like an integrator, the + input drifts, and the output (gain 1 + R₂/R₁ = 11) ramps at `11 × I_B/C =` **1100 V/s** (simulated **1100 V/s**) and reaches the rail after **12 ms**. Adding a **100 kΩ** resistor R_B from the + input to ground gives the bias current its return path: the output then settles at `(1 + R₂/R₁)·I_B·R_B =` **1.10 V**, a DC offset that is small compared with the signal range and can be reduced further by choosing R_B smaller or using a FET-input op-amp. The same rule applies to floating sources, transformers with isolated secondaries and capacitor-coupled sensors.

* **2. Step-by-Step Calculation:**
1. Without R_B: `dV₊/dt = I_B/C = 1 µA/10 nF = 100 V/s`.
2. Gain of the stage: `1 + R₂/R₁ = 1 + 10 k/1 k = 11`, so `dV_out/dt = 1100 V/s` (simulated **1100 V/s**).
3. Time to the 13.4 V limit: `13.4/1100 ≈ 12 ms` (simulated **12 ms** to 13.0 V).
4. With R_B = 100 kΩ: `V₊ = I_B·R_B = 1 µA × 100 kΩ = 0.1 V`, so `V_out = 11 × 0.1 V = 1.10 V` (simulated **1.10 V**).
5. High-pass corner from the coupling network: `1/(2π R_B C) = 160 Hz` (the 1 kHz signal passes).

* **3. Tricky Points Top Companies Ask:**
- **Choosing R_B:** a smaller R_B gives less DC offset but loads the source and moves the corner up; a larger R_B gives lower noise-limiting corner but more bias error. A resistor of the same value in the other input path (for the inverting input, the parallel combination of R₁ and R₂) cancels the first-order bias effect.
- **Bias current can be positive or negative** (PNP or NPN input stages), but its magnitude drives the error; the datasheet gives a maximum value plus an offset current.
- **Leakage and PCB contamination** add nA-level currents at the high-impedance node: use guard rings and clean boards.
- **Floating inputs oscillate or drift** in practice because of pickup; tie unused op-amp inputs to a defined voltage.
- **FET-input parts** need the path too (their leakage is pA, so the drift takes seconds, which hides the issue during a quick bench test).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every op-amp input needs a DC path.**" Offset from bias current = I_B × R_path × stage gain.

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_15.svg)
KiCad source: `schematics/kicad/q4_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: AC-coupled gain-of-11 amplifier output with and without a DC return resistor for the bias current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_15.png)

**Key points (from the simulation):**

- No DC return: output ramps at **1100 V/s** and reaches the rail after **12 ms**.
- With 100 kΩ to ground: output offset **1.10 V** (11 × 1 µA × 100 kΩ).

## Topic reference — T4.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.2.5 | Current sources | 228–230 | Q4.11, Q4.12 |
| §4.2.6 | Integrators | 230–231 | Q4.13, Q4.14 |
| §4.2.7 | Basic cautions for op-amp circuits | 231–232 | Q4.14, Q4.15 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.4 Op-Amp Smorgasbord: Comparators, Rectifiers, Oscillators and Active Filters

## Question 16: A slow signal with a little noise on it drives a comparator, and the output chatters between the rails for a millisecond or more around the threshold. How does hysteresis fix it, and how do you set the thresholds?

* **Source & Skill Tag:** [1] §4.3.2 Nonlinear circuits (Figures 4.30–4.34, comparators and Schmitt trigger) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An op-amp without feedback is a **comparator**: the output goes to one rail or the other depending on the sign of `V₊ − V₋`. A slowly crossing signal with noise on it crosses the threshold many times, and each crossing flips the output: in the simulation a ramp of 0.3 V/ms with 0.4 V of 3 kHz "noise" gives **15 output transitions** from a single true crossing. Positive feedback fixes this: feed a fraction of the output back to the + input (R₁ = 1 kΩ from the signal, R₂ = 10 kΩ from the output) and the threshold moves with the output state, to `±V_sat·R₁/R₂ =` **±1.34 V**. Once the output has switched, the input must move back by 2.68 V (more than the 0.8 V peak-to-peak noise) before it flips again: the simulated Schmitt trigger switches **once**, at **1.34 V**. Choose the total hysteresis larger than the peak-to-peak noise, but smaller than the signal swing.

* **2. Step-by-Step Calculation:**
1. No feedback: threshold 0 V; noise amplitude 0.4 V pk with ramp slope 0.3 V/ms (0.3 V per 1 ms, the noise period is 0.33 ms): crossings continue until the ramp exceeds the noise, 1.3 ms later. Simulated: **15 transitions**.
2. With feedback: `V₊ = V_in·R₂/(R₁+R₂) + V_out·R₁/(R₁+R₂)`; V₊ = 0 when `V_in = −V_out·R₁/R₂ = ∓13.4 V × 0.1`.
3. Thresholds: **±1.34 V**; hysteresis `ΔV = 2 V_sat R₁/R₂ = 2.68 V`.
4. Noise margin: `0.4 V pk` (0.8 V pp) `< 1.34 V` on either side, so no re-triggering.
5. Simulated switching: Schmitt output changes once, at **V_in = 1.34 V** (the input reaches it at 14 ms plus noise).

* **3. Tricky Points Top Companies Ask:**
- **Inverting vs non-inverting Schmitt:** the circuit above is non-inverting (the output follows the input); feed the signal to the − input and the divider to the + input for an inverting trigger.
- **Real comparators** (LM393, LMV7xx, TLV3xx) are faster than op-amps, have open-collector or push-pull outputs, and often have built-in hysteresis; op-amps are slow to recover from saturation.
- **Threshold accuracy** depends on the output swing (rail-to-rail or not) and resistor tolerance; with an open-collector comparator the high level is set by a pull-up resistor, so include it in the divider calculation.
- **Don't use hysteresis from layout accidents:** unintended coupling from output to input can cause oscillation; add a small capacitor or decouple the supply.
- **Slow signals through the input stage** can make a comparator oscillate in the linear region (a plain op-amp comparator with no hysteresis can ring at the transition); another reason to add hysteresis.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hysteresis = 2 × V_swing × R₁/R₂: larger than the noise, smaller than the signal.**" A comparator without it chatters.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_16.svg)
KiCad source: `schematics/kicad/q4_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: noisy ramp input and the outputs of a plain comparator and a Schmitt trigger](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_16.png)

**Key points (from the simulation):**

- Plain comparator: **15** output transitions around the 0 V threshold.
- Schmitt trigger (R₁ = 1 kΩ, R₂ = 10 kΩ): **1** transition, at **V_in = 1.34 V**.

## Question 17: A simple "active diode" half-wave rectifier (the diode inside the op-amp feedback loop) works at 100 Hz but gets a gap at the start of each half-cycle at 5 kHz. What happens, and how do you avoid it?

* **Source & Skill Tag:** [1] §4.3.2 Nonlinear circuits (Figures 4.36–4.38, active rectifier), §4.4.2 Effects of op-amp limitations on circuit performance (slew rate) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
In the simple circuit the diode lies between the op-amp output and the load, and the feedback is taken from the load. During the half-cycle in which the input is negative the diode is off, the loop is open, and the op-amp output saturates at the negative rail (**−13.4 V** in the simulation). When the input turns positive again the output must **slew** all the way from −13.4 V to about +0.6 V before the diode conducts. At the op-amp's 0.5 V/µs slew rate this takes **28 µs**, which is more than half of a 100 µs half-cycle at 5 kHz: the simulated output has a notch at the start of each pulse (rms error **0.170 V** on a 1 V signal). The improved circuit is an inverting rectifier with a second diode D₂ that conducts when the input is positive, keeping the op-amp output within one diode drop (**−0.60 V to +1.6 V**) so it never saturates; the error falls to **0.010 V rms**. Alternative cures: a faster op-amp, a lower frequency, or a Schottky clamp. Precision rectifiers are only as fast as their slew rate allows.

* **2. Step-by-Step Calculation:**
1. Negative half-cycle (simple circuit): the diode is off, there is no feedback, and `V_out(op-amp) → −V_sat = −13.4 V`.
2. Recovery time: `Δt = ΔV/SR = (13.4 + 0.6) V/0.5 V/µs = 28 µs` (simulated: notch of about 28 µs, visible as a delayed rise in the output).
3. At 5 kHz a half-cycle is 100 µs: the output misses `28 µs/100 µs` of each pulse and the amplitude lost at the start of the rise is `1 V × sin(2π·5 kHz·28 µs) ≈ 0.77 V`.
4. Improved circuit: the op-amp swings only `±0.6 V` (the diode drops), so recovery takes `1.2 V/0.5 V/µs = 2.4 µs` (simulated clamp range **−0.60..+1.60 V**).
5. rms error: simple **0.170 V**, improved **0.010 V** (over four cycles).

* **3. Tricky Points Top Companies Ask:**
- **Slew rate and gain-bandwidth both matter:** at high frequencies the small-signal bandwidth also limits the rectifier (the loop gain around the diode falls with frequency).
- **The improved circuit inverts** (and has gain set by R₂/R₁); add a second stage for a full-wave or an averaging output.
- **Output impedance:** the active rectifier's output is low-impedance only while the diode conducts; with a load that has a high-impedance state the output droops.
- **Diode choice:** a small-signal Schottky has a lower drop and capacitance, so the clamp range shrinks and recovery gets faster.
- **Instead of a rectifier IC:** for RMS or precision AC measurement use a dedicated RMS-to-DC converter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Never let the op-amp saturate: recovery time = ΔV/slew rate.**" Clamp its output with a diode.

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_17.svg)
KiCad source: `schematics/kicad/q4_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: simple and clamped active half-wave rectifier outputs at 5 kHz with a 0.5 V per microsecond slew rate](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_17.png)

**Key points (from the simulation):**

- Simple rectifier: op-amp output reaches **−13.4 V** while the diode is off; rms error **0.170 V**.
- Clamped inverting rectifier: op-amp output stays within **−0.60..+1.60 V**; rms error **0.010 V**.

## Question 18: A half-wave rectifier made from a single diode loses about 0.6 V. A design needs to rectify a 0.1 V peak signal. What does a plain diode output, and how does putting the diode inside the op-amp loop change that?

* **Source & Skill Tag:** [1] §4.3.2 Nonlinear circuits (Figure 4.36, "super diode") | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A silicon diode doesn't conduct until about 0.6 V is across it, so a 0.1 V peak signal gives **0.000 V** out, and a 1 V peak signal gives only **0.400 V** (the simulated peak, 0.6 V lost). If the diode is placed inside the feedback loop of an op-amp follower, the op-amp supplies whatever output voltage is needed to bring the load voltage to the input: the diode's forward drop is divided by the open-loop gain (about 10⁵), becoming microvolts. The simulated active rectifier gives **0.100 V** for the 0.1 V input and **1.000 V** for 1 V input. This "super diode" is the basis of precision rectifiers, peak detectors and clamp circuits. The price is speed (Q4.17): the loop has to cross the gap where the diode is off.

* **2. Step-by-Step Calculation:**
1. Plain diode: `V_out = max(V_in − V_F, 0)` with V_F = 0.6 V: 0.1 V → **0 V**, 1 V → **0.4 V** (simulated 0.000 V and 0.400 V).
2. Op-amp loop: `V_out = V_in` as long as the op-amp can supply `V_in + V_F` at its output (here 0.7 V and 1.6 V, well within the ±13.4 V swing).
3. Residual error: `V_F/A = 0.6 V/2×10⁵ = 3 µV`.
4. Simulated active rectifier: **0.100 V** and **1.000 V**.
5. The cost: during the off half-cycle the op-amp output sits at −13.4 V and has to return (Q4.17).

* **3. Tricky Points Top Companies Ask:**
- **The load must be a ground-referenced path:** the op-amp rectifier works only if the feedback is taken after the diode, directly at the load.
- **Op-amp output must not be loaded by the diode's leakage** when the diode is off; check with a high-impedance load or a sample-and-hold stage.
- **Precision AC measurement** adds a full-wave circuit (and averaging) because a half-wave measurement is more sensitive to offsets.
- **Offset voltage** of the op-amp appears directly as a threshold error: a 5 mV offset gives a 5 mV dead zone.
- **Thermal tracking:** no help from the loop for the diode's temperature coefficient (−2 mV/°C), as long as the loop gain is high.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Put the diode inside the loop: its drop is divided by the loop gain.**" A plain diode needs at least 0.6 V of signal.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_18.svg)
KiCad source: `schematics/kicad/q4_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: half-wave rectified output of a plain diode and an op-amp active rectifier for 0.1 V and 1 V inputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_18.png)

**Key points (from the simulation):**

- 0.1 V peak input: plain diode **0.000 V**, active rectifier **0.100 V**.
- 1 V peak input: plain diode **0.400 V**, active rectifier **1.000 V**.

## Question 19: Build a triangle- and square-wave generator from two op-amps and a few resistors and a capacitor. Where does the frequency come from, and what sets the triangle amplitude?

* **Source & Skill Tag:** [1] §4.3.3 Op-amp application: triangle-wave oscillator (Figure 4.39) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Connect a Schmitt trigger (U1, with positive feedback through R₃ and R₄) to an integrator (U2, R₁ and C₁), and feed the integrator output back to the Schmitt trigger. The integrator ramps in one direction while the square wave is high; when the triangle reaches the trigger's threshold the square wave flips and the ramp reverses. The comparator switches when its + input is at 0 V, i.e. when the triangle equals `−V_sq·R₃/R₄`, so the triangle has peaks of **±V_sat·R₃/R₄ = ±5.0 V** (simulated **±5.01 V**); the slope is `V_sat/(R₁C₁) = 134 V/ms`, so `f = R₄/(4R₃R₁C₁) = 6750 Hz` (simulated **6681 Hz**; the 1 % difference is the finite slew time and the comparator's transitions). The amplitude is set by the resistor ratio and the supply, the frequency by R₁, C₁ and the ratio; change R₁ to tune the frequency without changing the amplitude.

* **2. Step-by-Step Calculation:**
1. Comparator threshold: `V₊ = 0` when `V_tri/R₃ + V_sq/R₄ = 0` → `V_tri = −V_sq·R₃/R₄ = ∓13.4 V × 10/27 = ∓4.96 V` (simulated **±5.01 V**).
2. Integrator slope: `dV/dt = ±V_sq/(R₁C₁) = 13.4 V/(10 kΩ × 10 nF) = 134 V/ms`.
3. Half period: `T/2 = peak-to-peak/slope = 9.93 V/134 V/ms = 74 µs`.
4. Frequency: `f = 1/(2 × 74 µs) = 6750 Hz` (formula `R₄/(4R₃R₁C₁) = 27/(4 × 10 × 10 kΩ × 10 nF)`; simulated **6681 Hz**).
5. Square wave: ±13.4 V (op-amp limits); triangle ±5.01 V.

* **3. Tricky Points Top Companies Ask:**
- **Start-up:** the circuit is bistable-looking at power-up, but any imbalance starts oscillation; in a simulation an initial capacitor voltage or a small offset starts it.
- **Frequency stability** depends on C₁ (use C0G or film), R₁, R₃ and R₄. In the formula V_sat cancels, because the ramp slope and the threshold both scale with it, so supply variation matters little; the real drift comes from the comparator levels differing from the supply, and from the op-amp delays.
- **Limits:** the op-amps' slew rate and GBW limit f; above 100 kHz the triangle rounds off, and the edges slow.
- **Amplitude and frequency can be controlled independently** by replacing R₃/R₄ with a potentiometer, and R₁ with a voltage-controlled current source for a voltage-controlled oscillator.
- **Compare with the relaxation oscillator** (one op-amp, R and C feedback): the triangle here is linear, not exponential.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Peaks = V_sat·R₃/R₄, f = R₄/(4R₃R₁C₁).**" Schmitt trigger + integrator = triangle generator.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_19.svg)
KiCad source: `schematics/kicad/q4_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: square and triangle waves from a comparator and integrator oscillator](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_19.png)

**Key points (from the simulation):**

- Triangle peaks **±5.01 V** (theory ±4.96 V); square wave ±13.4 V.
- Frequency **6681 Hz** (theory 6750 Hz).

## Question 20: A unity-gain Sallen-Key low-pass filter with R = 10 kΩ and C₂ = 10 nF is built with C₁ = 20 nF. Changing C₁ to 160 nF produces a bump in the response. What are f₀ and Q, and why does Q matter?

* **Source & Skill Tag:** [1] §4.3.6 Active lowpass filter (Figure 4.42, Sallen-and-Key), §4.4.2 Effects of op-amp limitations on circuit performance | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A unity-gain Sallen-Key low-pass uses two equal resistors R, a capacitor C₂ to ground and a capacitor C₁ from the middle node to the output. Its cutoff and quality factor are `f₀ = 1/(2πR√(C₁C₂))` and `Q = ½√(C₁/C₂)`. With C₁ = 20 nF, C₂ = 10 nF the filter has **Q = 0.71** (Butterworth, maximally flat) and f₀ = **1125 Hz**: the simulated response is flat and falls to −3 dB at **1076 Hz**. With C₁ = 160 nF, **Q = 2.0** and f₀ = 398 Hz: the response peaks by **+5.8 dB** at 355 Hz (theory `20 log Q = 6.0 dB`) before falling at 40 dB/decade. Q sets the shape: low Q rolls off early, Q = 0.71 is flat, high Q peaks (and rings in the time domain). The roll-off is 12 dB/octave (−38 dB at 10 kHz for the Butterworth case); cascade stages for higher order.

* **2. Step-by-Step Calculation:**
1. `f₀ = 1/(2π × 10 kΩ × √(20 nF × 10 nF)) = 1/(2π × 10 kΩ × 14.1 nF) = 1125 Hz` (Butterworth case).
2. `Q = ½√(20/10) = 0.707`; the −3 dB frequency equals f₀ for Q = 0.707 (simulated **1076 Hz**, within 4 %: finite GBW and the op-amp's output resistance).
3. Second filter: `Q = ½√(160/10) = 2.0`, `f₀ = 1/(2π × 10 kΩ × √(160 nF × 10 nF)) = 398 Hz`.
4. Peak gain at about f₀: `≈ Q` → `20 log 2.0 = 6.0 dB` (simulated **+5.8 dB** at 355 Hz).
5. Stopband: −40 dB per decade beyond f₀ (simulated −38.0 dB at 10 kHz for the first filter, −55.3 dB for the second).

* **3. Tricky Points Top Companies Ask:**
- **Op-amp GBW needs to be well above f₀** (at least 20–50 × f₀·Q): at high frequency the finite output impedance and gain make the filter pass signals through the feedback capacitor (the stopband flattens out).
- **Component tolerance:** Q depends on the ratio C₁/C₂, so use 1 % or better capacitors; a 10 % change in C₁ changes Q by 5 %.
- **Scaling:** to change f₀, scale R or both capacitors together; to keep Q, keep C₁/C₂ fixed.
- **Higher order:** cascade biquads with different Q (Butterworth fourth order: Q = 0.54 and 1.31); the stages with high Q are the noise and sensitivity bottlenecks.
- **Single-supply design** needs a bias network and AC coupling at the input.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sallen-Key unity gain: Q = ½√(C₁/C₂), and the response peaks by about Q for Q > 1.**" Q = 0.707 for flat.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_20.svg)
KiCad source: `schematics/kicad/q4_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain versus frequency of a unity-gain Sallen-Key low-pass filter with Q of 0.71 and 2.0](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_20.png)

**Key points (from the simulation):**

- Q = 0.71: flat, −3 dB at **1076 Hz**; **−38 dB** at 10 kHz.
- Q = 2.0: peak **+5.8 dB** at 355 Hz.

## Topic reference — T4.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.3.1 | Linear circuits | 232–236 | background |
| §4.3.2 | Nonlinear circuits | 236–239 | Q4.16, Q4.17, Q4.18 |
| §4.3.3 | Op-amp application: triangle-wave oscillator | 239–240 | Q4.19 |
| §4.3.4 | Op-amp application: pinch-off voltage tester | 240–241 | background |
| §4.3.5 | Programmable pulse-width generator | 241 | background |
| §4.3.6 | Active lowpass filter | 241–242 | Q4.20 |
| §4.4.2 | Effects of op-amp limitations on circuit performance | 249–253 | Q4.17, Q4.20 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.5 Non-Ideal Op-Amps: Offset, Bias Current, Gain-Bandwidth, Slew Rate

## Question 21: An amplifier has a 1 mV input offset voltage. What output offset appears at gains of 1, 10, 100 and 1000, and why does the offset limit high-gain DC designs?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance (input offset voltage) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Input offset voltage V_os acts like a small battery in series with one input. The circuit amplifies it by the **noise gain** `1 + R₂/R₁`, exactly as it amplifies the signal, so the output offset is `G × V_os`. The simulation gives **1.0 mV, 10.0 mV, 100 mV and 995 mV** for gains of 1, 10, 100 and 1000. At a gain of 1000 a single millivolt already puts almost 1 V on the output, 7 % of the 13.4 V swing, and the offset drifts with temperature. Hence high-gain DC amplifiers use low-V_os or chopper-stabilised parts, trim the offset, or AC-couple the gain stage.

* **2. Step-by-Step Calculation:**
1. Model V_os as a 1 mV source in series with the + input.
2. Noise gain `G = 1 + R₂/R₁` with R₁ = 1 kΩ and R₂ = (G − 1) kΩ.
3. `V_out,os = G × 1 mV`: 1, 10, 100, 1000 mV.
4. Finite open-loop gain trims the last point slightly: `G/(1 + G/A) = 1000/(1 + 1000/2×10⁵) ≈ 995`.
5. Simulated: 1.0, 10.0, 100.0, **995 mV**.

* **3. Tricky Points Top Companies Ask:**
- **Offset is a DC error only:** it adds a constant to the output and doesn't change the AC gain; coupling capacitors or a servo remove it.
- **Noise gain matters, not signal gain:** an inverting amplifier of gain −10 has noise gain 11, so V_os is amplified 11 times.
- **Drift** (µV/°C) is usually the real limit, because a trim only removes the offset at one temperature.
- **Bipolar and JFET parts differ:** a bipolar op-amp has an offset of about 0.1–1 mV, CMOS autozero parts of a few µV.
- **Trim pins** on single op-amps let you null V_os; dual and quad parts usually have none.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Output offset = V_os × noise gain.**" 1 mV at a gain of 1000 is 1 V.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_21.svg)
KiCad source: `schematics/kicad/q4_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output offset versus closed-loop gain for a 1 mV input offset voltage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_21.png)

**Key points (from the simulation):**

- Output offset: **1.0, 10.0, 100.0, 995 mV** for G = 1, 10, 100, 1000.
- A gain of 1000 turns 1 mV into about 1 V.

## Question 22: An op-amp draws 100 nA of bias current at each input. A unity inverting amplifier is built from 10 kΩ up to 10 MΩ resistors. What output error appears, and how does a resistor on the + input remove it?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance (input bias current) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Bias current has to come from somewhere. With the + input grounded, the − input current flows through the feedback resistor, so the output shifts by **I_B × R₂**: **1 mV, 10 mV, 100 mV and 1.0 V** for R = 10 kΩ, 100 kΩ, 1 MΩ and 10 MΩ at I_B = 100 nA. Adding a resistor of `R₁ ∥ R₂` from the + input to ground makes the + input drop by the same amount, so the two errors cancel: the simulated residual is **5×10⁻¹² V**. In a real part only the offset current I_os (typically 10–30 % of I_B) is left. The equalising resistor is only useful for bipolar parts; with FET or CMOS inputs the bias current is tiny and the resistor mainly adds noise.

* **2. Step-by-Step Calculation:**
1. The − input draws 100 nA through R₂ (the source is 0 V, so R₁ carries none): `V_out = I_B × R₂`.
2. R = 10 kΩ: 1 mV; 100 kΩ: 10 mV; 1 MΩ: 100 mV; 10 MΩ: **1.0 V** (simulated exactly these).
3. With `R₃ = R₁ ∥ R₂ = R/2` at the + input: `V₊ = −I_B·R₃`, and the output error becomes `I_B(R₃(1 + R₂/R₁) − R₂) = 0`.
4. Simulated residual: **5×10⁻¹² V**.
5. Real parts: the leftover is `I_os × R₂`.

* **3. Tricky Points Top Companies Ask:**
- **Bias current in a DC-coupled stage can't be ignored:** a capacitor in series with the + input leaves no DC path, and the output drifts to a rail; always provide a resistor to ground.
- **Bias current varies with temperature:** bipolar parts roughly halve every 10 °C downwards, but FET-input bias current doubles every 10 °C upwards (it becomes a problem at 85 °C).
- **Current-feedback and fast parts** have larger bias currents of several µA.
- **Choose a small resistor value** where you can: a 1 MΩ feedback resistor with a 50 nA part gives 50 mV of error.
- **A T-network feedback** is often a poor remedy for large resistors because of noise and stray capacitance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Error = I_B × R; put R₁ ∥ R₂ in the other input to cancel.**" It only works for bipolar inputs.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_22.svg)
KiCad source: `schematics/kicad/q4_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output error from 100 nA bias current as a function of resistor value](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_22.png)

**Key points (from the simulation):**

- Error without compensation: **1 mV, 10 mV, 100 mV, 1000 mV** for R = 10 kΩ to 10 MΩ.
- With R/2 on the + input: residual **5×10⁻¹² V** (zero).

## Question 23: A unity-gain follower with a slew rate of 1 V/µs is driven by a 100 kHz sine of 1 V and then 8 V peak. What happens to the output in each case, and what is the full-power bandwidth?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance (slew rate, full-power bandwidth) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The output of an op-amp cannot change faster than its slew rate, because the internal compensation capacitor is charged by a limited current. A sine of peak `V_p` and frequency f needs a slope of `2π f V_p`. For 1 V at 100 kHz that is **0.63 V/µs**, below the limit, and the output follows the input (error 0.010 V). For 8 V at 100 kHz the signal needs **5.0 V/µs**, so the output ramps at its limit of **1.00 V/µs** and turns into a **triangle of 4.1 V peak**, which is badly distorted and smaller than it should be. The **full-power bandwidth** `f_max = SR/(2π V_p)` is **19.9 kHz** for an 8 V peak signal. Small-signal bandwidth (set by GBW) is a separate limit, and slew limiting is what causes large-signal distortion.

* **2. Step-by-Step Calculation:**
1. Required slope of a sine: `max(dV/dt) = 2π f V_p`.
2. 1 V pk: `2π × 10⁵ × 1 = 0.63 V/µs < 1 V/µs`: simulated maximum slope 0.628 V/µs, error 0.010 V.
3. 8 V pk: `2π × 10⁵ × 8 = 5.03 V/µs > 1 V/µs`: simulated slope **1.00 V/µs**.
4. The ramp reverses each time it catches the input, giving a triangle of **4.1 V pk** (the output peaks where the ramp meets the sine).
5. Full-power bandwidth: `1 V/µs/(2π × 8 V) = 19.9 kHz`.

* **3. Tricky Points Top Companies Ask:**
- **Slew rate differs for rising and falling edges,** and depends on the circuit (an inverting stage sees the input step differently).
- **Slew limiting is nonlinear:** unlike the GBW limit it creates harmonics and intermodulation, so it can't be filtered away afterwards.
- **Pulse edges:** a 10 V step needs 10 µs with a 1 V/µs op-amp, whatever the closed-loop bandwidth.
- **Load capacitance** adds to the load the output stage must charge; the slew rate falls when `I_out(max)/C_L` is the limit (Q4.43).
- **Faster is not always better:** high slew rate op-amps are noisier, draw more current, and are harder to stabilise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sine needs 2π·f·V_p of slew rate; f_max = SR/(2π·V_p).**" 1 V/µs gives 160 kHz for 1 V, 20 kHz for 8 V.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_23.svg)
KiCad source: `schematics/kicad/q4_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: slew-rate limited follower output for 1 V and 8 V peak at 100 kHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_23.png)

**Key points (from the simulation):**

- 1 V pk: slope 0.628 V/µs (needed 0.628), error **0.010 V**.
- 8 V pk: slope limited to **1.00 V/µs** (needed 5.03), output **4.1 V pk** triangle; full-power bandwidth **19.9 kHz**.

## Question 24: An op-amp has a gain-bandwidth product of 1 MHz. What is the closed-loop bandwidth of non-inverting amplifiers with gains of 1, 10, 100 and 1000?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance (finite gain-bandwidth) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
For a voltage-feedback op-amp the open-loop gain falls at 20 dB/decade from a low corner frequency, so the product of gain and bandwidth is constant (GBW). Closed-loop bandwidth is therefore **GBW/G**. With GBW = 1 MHz the simulated −3 dB frequencies are **984 kHz, 100 kHz, 10.0 kHz and 1.0 kHz** for gains of 1, 10, 100 and 1000 (the lowest-gain figure is 1.6 % under 1 MHz due to the finite output resistance and the model's second pole). Gain and bandwidth are traded against each other; if a design needs a gain of 100 at 100 kHz, it needs an op-amp with 10 MHz or more of GBW, and plenty of margin for the gain error at the band edge.

* **2. Step-by-Step Calculation:**
1. `f_(−3 dB) = GBW/G` with `G = 1 + R₂/R₁`.
2. G = 1: 1 MHz; G = 10: 100 kHz; G = 100: 10 kHz; G = 1000: 1 kHz.
3. Simulated: **984 kHz, 100 kHz, 10.0 kHz, 1.0 kHz**; the DC gains are 0.0, 20.0, 40.0 and 59.9 dB.
4. The curves merge into the single open-loop line of −20 dB/decade above their corners (all four reach 0 dB at 1 MHz).

* **3. Tricky Points Top Companies Ask:**
- **GBW only applies to voltage-feedback op-amps;** current-feedback amplifiers hold bandwidth nearly constant as gain changes, mostly set by the feedback resistor.
- **Accuracy needs more bandwidth:** at f = GBW/(10G) the gain is already about 0.5 % low, so for 0.1 % accuracy use at least 20 to 50 times G·f of bandwidth.
- **Phase shift appears early:** a first-order roll-off gives 45° at the −3 dB frequency, and 5.7° at one tenth of it.
- **Multi-stage amplification:** two stages of gain 31 each have 32 times the combined bandwidth of one stage of gain 1000 (although the bandwidth of the cascade shrinks by about 0.64 for two identical stages).
- **Output noise** also rises with gain, so a high-gain amplifier is limited by both.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bandwidth = GBW/gain.**" Gain of 100 with a 1 MHz op-amp gives 10 kHz.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_24.svg)
KiCad source: `schematics/kicad/q4_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: closed-loop frequency response for gains of 1, 10, 100 and 1000 with a 1 MHz gain-bandwidth product](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_24.png)

**Key points (from the simulation):**

- −3 dB bandwidth: **984 kHz, 100 kHz, 10.0 kHz, 1.0 kHz** for G = 1, 10, 100, 1000.
- All curves join the same −20 dB/decade open-loop line and cross 0 dB at 1 MHz.

## Question 25: A sensor amplifier has a gain of 1001, a 1 kΩ source resistance, 100 Ω and 100 kΩ gain resistors, 0.5 mV of offset and 50 nA of bias current. What is the output DC error, and how would you reduce it?

* **Source & Skill Tag:** [1] §4.4.1 Departure from ideal op-amp performance, §4.4.2 Effects of op-amp limitations on circuit performance | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Add the DC errors at the output. The offset alone gives `G × V_os = 1001 × 0.5 mV =` **498 mV**. Bias current alone gives `G(−I_B R_s) + I_B R₂ =` **−44.8 mV** (the source resistance drop at the + input is amplified, while the current through R₂ at the − input is not amplified further). Both together give **453 mV**, which is **0.45 mV referred to the input**: probably larger than the signal being measured. The cures are an offset-trimmed or chopper-stabilised op-amp (µV offset), reducing the resistances (lower R₂ with a smaller R₁ for the same gain), matching the resistance seen from both inputs to cancel the bias-current effect, and AC-coupling or a servo to remove the DC error altogether.

* **2. Step-by-Step Calculation:**
1. Noise gain: `G = 1 + R₂/R₁ = 1 + 100 kΩ/100 Ω = 1001`.
2. Offset: `1001 × 0.5 mV = 500 mV` (simulated **498 mV**, the finite open-loop gain accounts for the 0.4 % difference).
3. Bias current: `I_B(−R_s)(G) = −50 nA × 1 kΩ × 1001 = −50 mV` and `+I_B R₂ = +5 mV`; sum **−45 mV** (simulated −44.8 mV).
4. Total: `500 − 45 ≈ 455 mV` (theory 455.5, simulated **453 mV**).
5. Referred to input: `453 mV/1001 = 0.45 mV`.

* **3. Tricky Points Top Companies Ask:**
- **Offsets add as worst-case sums** in a datasheet budget (V_os, I_B × R, drift, supply rejection); statistical sums use root-sum-square.
- **Source resistance** couples bias current into the + input: a 1 kΩ sensor and 50 nA already produce 50 µV.
- **Bias current error can have either sign,** so it may partly cancel the offset in one unit and add in another; never rely on this.
- **Reduce the gain-setting resistors** where noise and loading allow (100 Ω and 100 kΩ are an extreme ratio; two stages of 32 each have lower error and more bandwidth).
- **Measure it:** short the input through the source resistance, read the output, and compare with the budget.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Output error = G·V_os + G·I_B·R_s − I_B·R₂; refer it back by dividing by G.**" Compare it with the smallest signal.

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_25.svg)
KiCad source: `schematics/kicad/q4_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output DC error from offset voltage, bias current and both together](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_25.png)

**Key points (from the simulation):**

- Offset only **498 mV**; bias current only **−44.8 mV**; both **453 mV** (0.45 mV at the input).
- The error is larger than a small sensor signal: trim, chop or AC-couple.

## Topic reference — T4.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.4 | A detailed look at op-amp behavior (overview) | 242–243 | background |
| §4.4.1 | Departure from ideal op-amp performance | 243–249 | Q4.21, Q4.22, Q4.23, Q4.24, Q4.25 |
| §4.4.2 | Effects of op-amp limitations on circuit performance | 249–253 | Q4.25 |
| §4.4.3 | Example: sensitive millivoltmeter | 253–254 | background |
| §4.4.4 | Bandwidth and the op-amp current source | 254 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.6 Peak Detectors, Sample-and-Hold, Clamps and Absolute-Value Circuits

## Question 26: How does an op-amp peak detector work, what limits how long it can hold the value, and how do you reset it?

* **Source & Skill Tag:** [1] §4.5.1 Active peak detector (and §4.5.2 sample-and-hold) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Put a diode in series with the op-amp output, charge a capacitor through it, and feed the capacitor voltage back to the − input. Whenever the input exceeds the capacitor voltage the op-amp drives the diode and charges the capacitor until the two are equal; when the input falls, the diode turns off and the capacitor keeps the highest value. The loop cancels the diode drop. In the simulation (10 nF, 1 µA of leakage) the detector holds **0.98 V** after a 1 V burst, steps to **1.93 V** after a 2 V burst, and then ignores the 0.5 V bursts. The hold is not perfect: leakage (reverse diode current, op-amp bias current, board leakage) discharges the capacitor at `I/C` = **0.10 V/ms** (simulated 0.102). A bigger capacitor droops less but takes longer to charge; a switch across it (closed 8.0–8.4 ms) resets the detector, returning the output to **−0.010 V**.

* **2. Step-by-Step Calculation:**
1. Input above the held value: op-amp output goes high, the diode conducts, `C` charges, and `V_C → V_in` (the loop gain removes the 0.6 V drop).
2. Input below the held value: the diode is reverse biased, the loop is open, and `V_C` is constant apart from leakage.
3. Droop rate: `dV/dt = I_leak/C = 1 µA/10 nF = 0.10 V/ms` (simulated **0.102 V/ms** between 6 and 7.5 ms).
4. Peaks: 0.98 V after the 1 V burst (a few millivolts of droop and the tracking error at the sampling instant), 1.93 V after the 2 V burst, unchanged by the 0.5 V burst.
5. Reset: the switch discharges C: **−0.010 V** (the series switch resistance and residual leakage); afterwards the detector follows the 0.5 V bursts again.

* **3. Tricky Points Top Companies Ask:**
- **Choose the hold capacitor** for the droop you can tolerate: `C = I_leak × t_hold/ΔV`; 1 nA over 1 s with 1 mV allowed needs 1 µF.
- **Use a low-leakage op-amp and diode:** a JFET-input or CMOS op-amp has pA bias current, and a diode-connected JFET or low-leakage diode is better than a signal diode at high temperature.
- **Guard the node:** surface leakage on the board is often the real limit, so guard rings and clean boards matter.
- **Charge time:** the op-amp must supply `C dV/dt` through the diode, so a large capacitor needs a high-current output stage; the simulated detector takes the first quarter-cycle to catch a peak.
- **Speed:** a diode inside the loop leaves the op-amp saturated between peaks (see Q4.30); fast signals need a fast op-amp or a clamp.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Peak detector = diode + capacitor in the loop; droop = I_leak/C.**" Charge is held, not created.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_26.svg)
KiCad source: `schematics/kicad/q4_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: peak detector output for 1 V, 2 V and 0.5 V bursts, with leakage droop and a reset](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_26.png)

**Key points (from the simulation):**

- Holds **0.98 V** after the 1 V burst and **1.93 V** after the 2 V burst; the 0.5 V bursts are ignored.
- Droop **0.102 V/ms** = 1 µA/10 nF; the reset switch returns the output to **−0.010 V**.

## Question 27: Explain a sample-and-hold circuit. What sets how accurately it follows the input during sampling and how fast the held value droops?

* **Source & Skill Tag:** [1] §4.5.2 Sample-and-hold | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A sample-and-hold has a switch, a hold capacitor and a high-input-impedance buffer. While the switch is closed the capacitor follows the input (through the switch resistance, time constant `R_on·C`); when the switch opens the buffer reads the capacitor voltage without loading it. In the simulation a 100 Hz, 1 V sine is sampled for 0.3 ms every 4 ms with a 1 kΩ switch and a 1 nF capacitor: the held values are **0.186, 0.427 and −0.877 V** against inputs of **0.187, 0.426 and −0.876 V** at the sampling instants. During the hold the voltage droops at `I/C` = 50 nA/1 nF = **0.050 V/ms** (simulated 0.050 V/ms in both holds). Acquisition accuracy needs several time constants (here 1 µs, so 0.3 ms is plenty); droop and charge injection from the switch set the hold accuracy.

* **2. Step-by-Step Calculation:**
1. Acquisition time constant: `τ = R_on·C = 1 kΩ × 1 nF = 1 µs`; 0.3 ms is 300 τ, so the error is negligible (even a fast 0.63 V/ms signal changes only 0.6 µV in τ).
2. Sampled values: 0.186, 0.427, −0.877 V versus the inputs 0.187, 0.426, −0.876 V (differences about 1 mV).
3. Hold droop: `I/C = 50 nA/1 nF = 50 V/s = 0.050 V/ms` (simulated **0.050 V/ms** in the 3.7 ms holds, a 185 mV change).
4. Choose C larger for a smaller droop, but then `τ` and the required drive increase.
5. The buffer's input bias current counts as leakage as well as the switch's off-leakage.

* **3. Tricky Points Top Companies Ask:**
- **Pedestal error / charge injection:** when the switch opens, its gate charge couples onto C and shifts the held value by `Q/C`; use bigger C, a smaller switch, or a compensation (dummy) switch.
- **Aperture time and jitter:** the sample instant uncertainty times the signal slew rate is a voltage error, which limits the resolution for fast signals.
- **Feedthrough:** the open switch's capacitance passes a fraction of the input to the held node.
- **Dielectric absorption:** a capacitor "remembers" part of its previous charge; use polypropylene, polystyrene or C0G dielectrics.
- **Droop of the *held value* matters to the ADC:** a converter taking 100 µs to convert needs the droop below a fraction of an LSB in that time.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sample fast (R_on·C), hold slow (I/C).**" Big C holds better; small C tracks faster.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_27.svg)
KiCad source: `schematics/kicad/q4_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: sample-and-hold output and input with the sampling pulses](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_27.png)

**Key points (from the simulation):**

- Samples **0.186, 0.427, −0.877 V** for inputs **0.187, 0.426, −0.876 V**.
- Droop **0.050 V/ms** = 50 nA/1 nF during each hold.

## Question 28: What does a diode clamp do to an AC signal, why does the output stop at −0.6 V, and how does an op-amp improve it?

* **Source & Skill Tag:** [1] §4.5.3 Active clamp | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A clamp (DC restorer) shifts a waveform so that one extreme sits at a fixed level. The signal passes through a series capacitor, and a diode from the output to ground conducts on the negative peaks, charging the capacitor so that the output never goes below one diode drop under ground. For a 1 V sine the simulated output (1 µF, 100 kΩ load) swings from **−0.600 V to +1.398 V**: the whole waveform is shifted up by 0.4 V, not 1 V, because of the diode drop. With an op-amp driving the diode from the output and sensing the capacitor node at the − input, the drop is divided by the loop gain: the output swings from **−0.009 V to +2.006 V**, with the negative peaks sitting at ground. A brief ringing appears at the first clamping instant because the op-amp is driving a capacitor load (see T4.8).

* **2. Step-by-Step Calculation:**
1. The capacitor charges through the diode on negative peaks until `V_C + (−1 V) = −V_F`, i.e. the output minimum is **−0.6 V**.
2. The positive peak is then `−0.6 + 2 V (peak-to-peak) = +1.4 V` (simulated **1.398 V**).
3. Op-amp version: the loop forces the − input to equal the + input (0 V): the minimum is `−V_F/A ≈ −3 µV` in theory (the simulation settles to **−9 mV** with the slew-limited op-amp), the maximum `2 V − 0 =` **2.006 V**.
4. The 100 kΩ load slowly discharges the capacitor (τ = 100 ms), and the clamp restores it each cycle.
5. A reference voltage on the + input moves the clamp level.

* **3. Tricky Points Top Companies Ask:**
- **The output is DC-shifted, not rectified:** the clamp keeps the waveform shape; it only sets the DC level (video clamp, sync-tip clamp).
- **The diode direction sets which peak is clamped,** and reversing it clamps the positive peaks.
- **Time constant:** `R_load·C` has to be much longer than the signal period for a flat top, but short enough to follow a changing input level.
- **A bias-current or leakage path** to ground makes the clamped level droop between cycles.
- **Op-amp capacitor loading:** driving the capacitor directly through the diode can ring or oscillate; add a small series resistor or use a robust op-amp (see Q4.43).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Clamp = capacitor + diode: the peak sits one diode drop from the rail; an op-amp makes the drop vanish.**" It restores DC, not the signal's shape.

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_28.svg)
KiCad source: `schematics/kicad/q4_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: clamped 1 V sine with a diode clamp and an op-amp clamp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_28.png)

**Key points (from the simulation):**

- Diode clamp: **−0.600 V to +1.398 V**.
- Op-amp clamp: **−0.009 V to +2.006 V**; the negative peaks sit at ground.

## Question 29: Build a precision absolute-value (full-wave rectifier) circuit from two op-amps. How does it work, and where does the error come from?

* **Source & Skill Tag:** [1] §4.5.4 Absolute-value circuit (precision full-wave rectifier) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The first op-amp is an inverting half-wave rectifier built from two diodes: for a positive input it produces `H = −V_in`, for a negative input `H = 0`. The second op-amp is an inverting summer that combines the input and twice H: `V_out = −(V_in + 2H)`. For `V_in > 0` that is `−(V_in − 2V_in) = V_in`, for `V_in < 0` it is `−V_in`, so `V_out = |V_in|`. The diode drops sit inside the feedback loops, so they don't appear in the output: simulated, a 1 V peak input gives a **1.000 V** peak output with an error of **15.6 mV rms**, and a 0.1 V peak input gives **0.100 V** peak with **5.6 mV rms** error. The error is concentrated at the zero crossings, where the first stage has to slew across the diode drop; it limits the circuit to a fraction of the op-amp's bandwidth.

* **2. Step-by-Step Calculation:**
1. Stage 1 (R₁ = R₂ = 10 kΩ): for `V_in > 0` the output goes negative and conducts through D₂ and R₂: `H = −(R₂/R₁)V_in = −V_in`; for `V_in < 0` the output goes positive, D₁ shorts the loop and `H = 0`.
2. Stage 2: `V_out = −R₅(V_in/R₃ + H/R₄)` with R₃ = R₅ = 10 kΩ and R₄ = 5 kΩ: `V_out = −(V_in + 2H)`.
3. `V_in > 0`: `−(V_in − 2V_in) = V_in`. `V_in < 0`: `−V_in = |V_in|`.
4. Simulated: peak 1.000 V (error 15.6 mV rms) and 0.100 V (error 5.6 mV rms).
5. Matching the resistors (R₄ = R₃/2) sets the symmetry, so use 0.1 % parts for good accuracy.

* **3. Tricky Points Top Companies Ask:**
- **Resistor ratios decide the accuracy:** a 1 % mismatch of R₄ gives a 2 % error on one half-cycle and 0 on the other, so full-wave symmetry needs 0.1 % resistors or a trim.
- **Zero-crossing glitch:** at each crossing the first op-amp's output swings from one diode drop to the other, limited by slew rate: the error grows with frequency (Q4.17, Q4.30).
- **Output impedance** is low only because stage 2 is an op-amp: you can drive an RC averager directly.
- **Rectifying a bipolar signal into an average (|V| DC) reading** needs a low-pass filter after this circuit; for true RMS use a dedicated converter.
- **Single-supply versions** need an elevated ground and rail-to-rail op-amps (T4.8).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**H = half-wave of −V_in; V_out = −(V_in + 2H) = |V_in|.**" The diodes live inside the loops.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_29.svg)
KiCad source: `schematics/kicad/q4_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: precision full-wave rectifier output for 1 V and 0.1 V peak sine inputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_29.png)

**Key points (from the simulation):**

- 1 V peak: output peak **1.000 V**, error **15.6 mV rms**.
- 0.1 V peak: output peak **0.100 V**, error **5.6 mV rms**; no dead zone at small signals.

## Question 30: A peak detector works at 1 kHz but at 20 kHz it misses peaks when the input amplitude grows from 0.5 V to 1 V. Why, and what fixes it?

* **Source & Skill Tag:** [1] §4.5.1 Active peak detector (speed limits), §4.4.2 Effects of op-amp limitations on circuit performance | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Between peaks the diode is off, the loop is open and the op-amp output saturates at the negative rail (**−13.4 V** in the simulation). To catch the next peak the output must slew from the rail back up through the held value, which takes `ΔV/SR`. With a 0.5 V/µs op-amp that is about **28 µs**, longer than the 25 µs positive half-cycle of a 20 kHz signal, so when the input steps from 0.5 V to 1 V the detector never sees the larger peaks and holds only **0.496 V**. With a 20 V/µs op-amp the recovery takes 0.7 µs and the detector holds **0.997 V**. The remedies are a faster op-amp, a lower signal frequency, or a clamp that stops the output from running to the rail (a diode from the − input to the output, with the loop buffered).

* **2. Step-by-Step Calculation:**
1. Between peaks the output sits at −13.4 V (simulated, for both op-amps).
2. Recovery time to reach the held 0.5 V: `(13.4 + 0.5 + 0.6)/0.5 V/µs ≈ 28 µs`; for the fast part `14.5/20 = 0.7 µs`.
3. Positive half-cycle at 20 kHz: `25 µs`. The slow op-amp is still slewing up when the input peak has passed, so its output never reaches the 1 V peaks.
4. Simulated: slow op-amp holds **0.496 V**, fast op-amp holds **0.997 V**.
5. The slow detector still works for peaks that arrive after a long enough positive half-cycle: at 1 kHz (500 µs) the recovery is only a few percent of the half-cycle.

* **3. Tricky Points Top Companies Ask:**
- **Small-signal bandwidth is not enough:** the limit here is slew rate and saturation recovery, not GBW.
- **Clamp diode helps in a real part** by keeping the output within a diode drop of the held value; it needs a buffer so the clamp doesn't discharge the capacitor (the clamp current must not flow through the hold capacitor).
- **A faster op-amp costs noise, current and stability margin;** check capacitive-load stability when it is driving the hold capacitor.
- **Low-level peaks need care:** the offset voltage sets the smallest detectable peak.
- **A similar limitation applies to the active rectifier** of Q4.17 (the same mechanism, the same cure).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Recovery time = (rail swing)/(slew rate) must be shorter than the half-cycle.**" Else the detector goes blind.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_30.svg)
KiCad source: `schematics/kicad/q4_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: peak detector with 0.5 V per microsecond and 20 V per microsecond op-amps at 20 kHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_30.png)

**Key points (from the simulation):**

- Slow op-amp (0.5 V/µs): holds only **0.496 V** after the input steps to 1 V; its output swings to **−13.4 V** between peaks.
- Fast op-amp (20 V/µs): holds **0.997 V**.

## Topic reference — T4.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.5 | A detailed look at selected op-amp circuits (overview) | 254 | background |
| §4.5.1 | Active peak detector | 254–256 | Q4.26, Q4.30 |
| §4.5.2 | Sample-and-hold | 256–257 | Q4.27 |
| §4.5.3 | Active clamp | 257 | Q4.28 |
| §4.5.4 | Absolute-value circuit | 257 | Q4.29 |
| §4.4.2 | Effects of op-amp limitations on circuit performance | 249–253 | Q4.30 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.7 The Integrator and Differentiator in Detail

## Question 31: A current-input integrator (for example, after a photodiode) has no signal at all, yet its output ramps away. What causes the ramp, how fast is it, and which op-amp parameter matters most?

* **Source & Skill Tag:** [1] §4.5.5 A closer look at the integrator (bias current) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An integrator has no feedback at DC, so whatever current flows into the summing junction is integrated. With no signal that current is the op-amp's **input bias current** `I_B`, and the output ramps at **dV/dt = I_B/C**. With C = 0.1 µF the simulation gives **0.400 V/s, 0.040 V/s and 0.0040 V/s** for I_B = 40 nA, 4 nA and 0.4 nA (a precision bipolar op-amp is in the first class, a CMOS part with 4 pA would give only 40 µV/s). In a current-input integrator the best op-amp is therefore the one with the smallest bias current; low-offset bipolar parts are poor here. Larger C reduces the ramp (and the signal gain) proportionally, and a reset switch limits the time over which the drift accumulates.

* **2. Step-by-Step Calculation:**
1. No input: the bias current `I_B` flows through the feedback capacitor, so `C dV/dt = I_B`.
2. `dV/dt = I_B/C`: 40 nA/0.1 µF = **0.40 V/s**; 4 nA/0.1 µF = **0.040 V/s**; 0.4 nA/0.1 µF = **0.0040 V/s**.
3. Simulated slopes (fitted between 1 s and 4 s): **0.4000, 0.0400, 0.0040 V/s**, ramping towards the negative rail for the sign chosen.
4. Time to saturate (13.4 V): 33 s, 335 s, 3350 s respectively.
5. For comparison, the signal ramp for 1 µA in is `1 µA/0.1 µF = 10 V/s`.

* **3. Tricky Points Top Companies Ask:**
- **Bias current rises with temperature** for FET-input parts (it doubles about every 10 °C), so a part that is excellent at 25 °C can be worse than a bipolar op-amp at 85 °C.
- **Leakage elsewhere counts too:** capacitor leakage, board leakage and switch leakage add to `I_B`; use a film or Teflon capacitor, guard rings and clean boards.
- **Reset periodically:** a switch across the capacitor discards the accumulated error, so only the drift between resets matters (§4.5.5).
- **The ramp direction** depends on the sign of the bias current (NPN input stages draw current, PNP and FET stages can source it).
- **Choose the capacitor for the signal first:** a smaller C gives more output swing per coulomb but more drift per ampere.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Drift rate = I_B/C.**" For a current-input integrator choose the lowest-bias-current op-amp.

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_31.svg)
KiCad source: `schematics/kicad/q4_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current-input integrator output ramp for three bias currents](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_31.png)

**Key points (from the simulation):**

- Ramp rate **0.400, 0.040, 0.0040 V/s** for I_B = 40 nA, 4 nA, 0.4 nA.
- Drift rate is exactly I_B/C with C = 0.1 µF.

## Question 32: In a voltage-input integrator with R = 1 MΩ, compare three op-amps: a bipolar one (I_B = 40 nA, V_os = 25 µV), a CMOS one (I_B = 4 pA, V_os = 3 mV) and a bias-cancelled one (I_B = 0.1 nA, V_os = 25 µV). Which drifts least?

* **Source & Skill Tag:** [1] §4.5.5 A closer look at the integrator (Figure 4.65, total error current) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
With a series resistor R at the input, the offset voltage also drives a current `V_os/R` into the summing junction, so the drift is set by the total error current **I_E = I_B + V_os/R**, and the ramp is `I_E/C`. For R = 1 MΩ and C = 0.1 µF the simulated ramps are **0.400 V/s** for the bipolar part (I_E = 40.0 nA), **0.030 V/s** for the CMOS part (I_E = 3.0 nA, almost all from its 3 mV offset) and **0.0013 V/s** for the bias-cancelled part (I_E = 0.125 nA). So the lowest bias current does not win: the CMOS part's offset makes it 24 times worse than the bias-cancelled part. Moreover the offset contribution scales with R, so a larger R reduces it (but raises the noise and the leakage sensitivity).

* **2. Step-by-Step Calculation:**
1. Error current `I_E = I_B + V_os/R`.
2. Bipolar: `40 nA + 25 µV/1 MΩ = 40.025 nA`: ramp `I_E/C = 0.400 V/s` (simulated **0.4002 V/s**).
3. CMOS: `4 pA + 3 mV/1 MΩ = 3.004 nA`: **0.0300 V/s** (simulated 0.03004).
4. Bias-cancelled: `0.1 nA + 25 µV/1 MΩ = 0.125 nA`: **0.00125 V/s** (simulated 0.00125).
5. Worst case adds the two terms (signs unknown): use `|I_B| + |V_os|/R`.

* **3. Tricky Points Top Companies Ask:**
- **Choosing R:** a larger R divides the offset's contribution, but a current source of low impedance (a photodiode) cannot use R at all; then only I_B matters (Q4.31).
- **V_os also offsets the reset level:** closing the reset switch leaves the output at V_os, not at zero.
- **Trim the offset** and use an op-amp with a bias-cancellation stage if you need minimum drift.
- **Add a large resistor across C** (in Fig. 4.18D style) if the long-term accuracy is unimportant: it gives DC feedback and an output offset of `V_os(1 + R₂/R) + I_B R₂`, and the integrator stops integrating below `1/(2πR₂C)`.
- **Datasheet "typical" vs "maximum"** for bias current can differ by orders of magnitude for CMOS parts: design with the maximum.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Drift = (I_B + V_os/R)/C.**" Minimise the sum, not just I_B.

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_32.svg)
KiCad source: `schematics/kicad/q4_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage-input integrator drift for three op-amp error specifications](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_32.png)

**Key points (from the simulation):**

- Drift **0.400, 0.030 and 0.0013 V/s** for I_E = 40.0, 3.0 and 0.125 nA.
- The CMOS part with the smallest I_B still drifts 24 times faster than the bias-cancelled part, because of its offset.

## Question 33: How can a "T-network" imitate a 10 MΩ feedback resistor from small resistors, and what price do you pay in offset?

* **Source & Skill Tag:** [1] §4.5.5 A closer look at the integrator (Figure 4.66, T-network) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A T-network (R₁ and R₂ in series, with R₃ from their junction to ground) has an equivalent resistance `R₁ + R₂ + R₁R₂/R₃`. With 100 kΩ, 100 kΩ and 1.02 kΩ it equals **10.004 MΩ**, so a transresistance stage gives −10 V for 1 µA in (simulated **−9.900 V** with the offset included; **−9.999 V** for a real 10 MΩ resistor), but with parts of convenient value and without the stray capacitance and leakage of a huge resistor. The price is the offset: the junction divider means the op-amp's V_os appears amplified at the output by `1 + R₂/R₃ ≈ 99`, so with V_os = 1 mV the T-network output offset is **99 mV**, compared with **1.0 mV** for a single 10 MΩ resistor. This penalty occurs when the input has no series resistor (transresistance/current input); with a series input resistor the noise gain is similar for both.

* **2. Step-by-Step Calculation:**
1. Equivalent resistance: `R_eq = R₁ + R₂ + R₁R₂/R₃ = 100 k + 100 k + (100 k × 100 k)/1.02 k = 10.004 MΩ`.
2. 1 µA into the summing junction: `V_out = −I × R_eq = −10.0 V` (simulated −9.900 V: the second term below subtracts from it).
3. Offset: with no input current, the + and − inputs are at V_os, so the junction node is also at V_os and the current `V_os/R₃` has to come from the output through R₂: `V_out = V_os(1 + R₂/R₃) = 1 mV × 99.0 = 99 mV` (simulated **99.0 mV**).
4. A single 10 MΩ resistor: output offset `= V_os = 1.0 mV` (simulated 1.0 mV).
5. Total with signal: `−10.004 + 0.099 = −9.905 V`, matching the simulation.

* **3. Tricky Points Top Companies Ask:**
- **Resistor noise and offset in a T-network:** the 1.02 kΩ resistor sets the noise gain, so the output noise of the stage rises about 100 times against a single large resistor.
- **Where it works well:** in a voltage amplifier with an input resistor, where the noise gain is the signal gain anyway; the circuit can replace a 10 MΩ resistor of poor stability.
- **Bias current error:** with a single resistor R_f the bias-current error is `I_B R_f`; with the T-network it is similar for the amplifier's own current, but it too is magnified by the divider for the offset-current terms.
- **Frequency response:** the T-network's parasitic capacitances are small (low-value resistors), which is the main reason to use it.
- **Alternative:** use a large resistor made from several series parts, or a low-leakage capacitor-based (switched) feedback.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**T-network: R_eq = R₁ + R₂ + R₁R₂/R₃, and offset gain = 1 + R₂/R₃.**" Big resistance, bigger offset.

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_33.svg)
KiCad source: `schematics/kicad/q4_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output offset of a 10 megohm feedback resistor and of a T-network with a 1 mV input offset](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_33.png)

**Key points (from the simulation):**

- With 1 µA in: **−9.999 V** (10 MΩ) and **−9.900 V** (T-network, R_eq = 10.004 MΩ).
- Output offset for V_os = 1 mV: **1.0 mV** (10 MΩ) against **99.0 mV** (T-network).

## Question 34: An integrator is charged to 5 V and then held, but the reset FET across the capacitor leaks. How large is the droop, and how does a two-switch circuit remove it?

* **Source & Skill Tag:** [1] §4.5.6 A circuit cure for FET leakage (Figure 4.67) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A MOSFET used as a reset switch across the integrating capacitor has an off-state leakage that can reach nanoamperes (the book quotes 10 nA at 10 V for a common small MOSFET), up to 10 000 times the bias current of an electrometer op-amp. Modelled as a 1 GΩ off-state resistance in parallel with a 0.1 µF capacitor held at −5 V, it droops the output from **−4.983 V to −4.865 V, a change of 0.118 V in 2.4 s**. The cure uses two switches in series, switched together, with the junction between them returned to ground through a resistor R₂: when both are off, Q₁ has the summing junction and the node X at (virtual) ground on both sides so no voltage, hence no leakage, appears across it, and Q₂'s leakage runs to ground through R₂ with a negligible drop. The simulated droop of the two-switch circuit is **0.0000 V** over the same 2.4 s. What remains is the op-amp's bias current and the capacitor's own leakage.

* **2. Step-by-Step Calculation:**
1. Charge: 1 µA for 0.5 s into 0.1 µF gives `ΔV = 1 µA × 0.5 s/0.1 µF = −5 V` (simulated **−5.0005 V** for the ideal and the cured circuit).
2. Single leaky FET: `R_off = 1 GΩ` across `C = 0.1 µF` gives `τ = 100 s`; the held value decays as `V·e^(−t/τ)`, initial droop rate `5 V/100 s = 0.05 V/s`.
3. Droop in 2.4 s: `≈ 5 × 2.4/100 = 0.12 V`; simulated **0.118 V**.
4. Two-switch circuit: the leakage of Q₁ is zero because it sees 0 V (same potential at its source, drain and substrate), and Q₂'s flows through R₂ (10 kΩ): negligible drop; simulated droop **0.0000 V**.
5. In the ON state both switches conduct, so the reset resistance is `2 R_ON`: a small price.

* **3. Tricky Points Top Companies Ask:**
- **Gate leakage is eliminated too:** Q₁'s gate is switched between 0 V and the supply, so with zero gate voltage the gate leakage is zero as well.
- **The virtual ground is not perfect:** the summing junction sits at `V_os` from ground, so a small offset still puts a voltage across Q₁; trim the offset to null it.
- **Real limits:** op-amp bias current (25 fA maximum for the electrometer op-amp the book uses) and capacitor self-discharge; use polypropylene or Teflon capacitors.
- **Temperature:** FET leakage roughly doubles every 10 °C, so a part that works at 25 °C can fail at 85 °C.
- **Substrate-pin parts:** the circuit needs MOSFETs with a separate substrate connection; JFET versions are an alternative.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Leakage needs voltage: make both ends of the off switch sit at the same voltage.**" Ground the middle of two series switches.

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_34.svg)
KiCad source: `schematics/kicad/q4_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: integrator held after charging for an ideal switch, a leaky FET and the two-switch cure](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_34.png)

**Key points (from the simulation):**

- Single leaky FET (1 GΩ): the −5 V hold droops by **0.118 V** in 2.4 s.
- Two-switch cure: droop **0.0000 V**, the same as an ideal switch.

## Question 35: A basic op-amp differentiator (C₁ = 10 nF, R₂ = 10 kΩ) rings badly on a triangle wave. Why, and how do R₁ and C₂ fix it?

* **Source & Skill Tag:** [1] §4.5.7 Differentiators (Figures 4.68 and 4.69), §4.9.3 Frequency response of the feedback network | Lab Debugging & Bring-Up
* **1. Direct Answer:**
An ideal differentiator has output `V_out = −R₂C₁ dV_in/dt`: here a 4 V/ms triangle should give a square wave of **±0.40 V**. But a differentiator's gain rises with frequency, and the capacitor's impedance combined with the op-amp's falling open-loop gain puts a second pole inside the loop, so the loop crosses 0 dB with almost no phase margin. The simulated basic circuit rings at tens of kHz after every edge, with a peak of **1.10 V** (nearly three times the ideal 0.40 V) and a 1.57 V peak-to-peak ripple on the flat sections. Adding a series resistor R₁ in front of C₁ and a capacitor C₂ across R₂ rolls the differentiating action off at `1/(2πR₁C₁)` (16 kHz) and turns the stage into an integrator above that, restoring the phase margin: with R₁ = 1 kΩ and C₂ = 1 nF the output is a clean **±0.40 V** square wave with rounded edges and peak **0.40 V**.

* **2. Step-by-Step Calculation:**
1. Triangle: ±1 V at 1 kHz, slope `2 V/0.5 ms = 4 V/ms`.
2. Ideal output: `−R₂C₁ × slope = −10 kΩ × 10 nF × 4 V/ms = −0.40 V` (and +0.40 V on the falling edge).
3. Basic circuit: loop gain `A(s)/(1 + sR₂C₁)`; with GBW = 1 MHz the two poles (op-amp and R₂C₁ at 1.6 kHz) leave almost no phase margin: ringing at about `√(GBW/(2πR₂C₁))`, i.e. 40 kHz (the simulation shows the ring at that rate).
4. Stabilised: choose `R₁ ≥ 0.5√(R₂/(C₁ f_T)) = 0.5√(10 kΩ/(10 nF × 1 MHz)) = 500 Ω` (used 1 kΩ) and `C₂ ≈ C₁R₁/R₂ = 1 nF`.
5. Result: peak **0.40 V**, flat sections at ±0.40 V; differentiating bandwidth `1/(2πR₁C₁) = 16 kHz`.

* **3. Tricky Points Top Companies Ask:**
- **Differentiators amplify noise:** the gain rises 20 dB per decade, so the roll-off (R₁, C₂) must be set from the signal bandwidth, not just for stability.
- **A real op-amp has additional poles,** so the basic circuit may oscillate continuously, not just ring.
- **Bias stable:** unlike the integrator, the differentiator has feedback at DC through R₂, so its offset is only `V_os` (plus `I_B R₂`).
- **Above 1/(2πR₁C₁) it integrates,** so the stabilised circuit differentiates only well below that frequency.
- **Capacitive input load:** the source sees `C₁` as a load, so a differentiator needs a low-impedance driver.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Add R₁ ≥ 0.5√(R₂/(C₁f_T)) in series and C₂ ≈ C₁R₁/R₂ across the feedback resistor.**" Roll the differentiator off before the loop runs out of phase.

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_35.svg)
KiCad source: `schematics/kicad/q4_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: differentiator output for a 1 kHz triangle input with and without the stabilising R1 and C2](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_35.png)

**Key points (from the simulation):**

- Basic differentiator: rings with a **1.10 V** peak and **1.57 V** peak-to-peak ripple (ideal ±0.40 V).
- With R₁ = 1 kΩ, C₂ = 1 nF: clean **±0.40 V** square wave, peak **0.40 V**.

## Topic reference — T4.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.5.5 | A closer look at the integrator | 257–259 | Q4.31, Q4.32, Q4.33 |
| §4.5.6 | A circuit cure for FET leakage | 259–260 | Q4.34 |
| §4.5.7 | Differentiators | 260–261 | Q4.35 |
| §4.9.3 | Frequency response of the feedback network | 283–285 | Q4.35 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.8 Single-Supply Operation, Capacitive Loads and Rail-to-Rail Op-Amps

## Question 36: A microphone amplifier (gain 101, 10 mV peak signal) runs from a single +12 V supply with the input centred on ground and gives no output. Why, and how does biasing the input at half the supply fix it, even with an ordinary 411-type op-amp?

* **Source & Skill Tag:** [1] §4.6.1 Biasing single-supply ac amplifiers (Figures 4.70, 4.71) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An op-amp cannot make an output swing beyond its own supply rails. With V⁻ tied to ground, a general-purpose op-amp (the 411 type) can drive its output only to about 1.5 V above ground and 1.5 V below V⁺, and its inputs have the same limits. An ac-coupled microphone is centred on 0 V, so the amplified signal would also have to be centred on 0 V and half of it would need negative values. With 10 mV peak and a gain of 101 (1.0 V peak) the simulated output of the defective circuit sits at **1.50 V and does not move at all**; even an op-amp with rail-to-rail output would only give the positive half-waves (simulated **0.02 V to 1.01 V**). The cure is a **bias reference** at about V⁺/2: two 220 kΩ resistors hold the input at 6 V, the dc gain is made 1 by a series capacitor (15 µF) in the gain-setting leg, and ac coupling at input and output removes the dc level. The simulated output is then a complete sine, **4.98 V to 7.00 V around 5.99 V**, i.e. the full gain of 101 (about 40 dB), with room for about 9 V peak-to-peak before clipping.

* **2. Step-by-Step Calculation:**
1. Gain: `1 + R_f/R_g = 1 + 100 kΩ/1 kΩ = 101` (40.1 dB); signal 10 mV peak gives `1.01 V` peak at the output.
2. Defective circuit: the output cannot go below the lower limit `V_min = 1.5 V`; with the input centred at 0 V the amplified signal (±1.01 V) never rises above the 1.5 V limit, so the output stays at **1.500 V**.
3. Rail-to-rail output: lower limit 0.02 V: negative half-cycles are cut off, positive half-cycles reach `101 × 10 mV = 1.01 V` (simulated 0.02–1.01 V).
4. Biased circuit: `V_ref = 12 V × 220 k/(220 k + 220 k) = 6 V`; capacitor C₃ makes the dc gain unity, so the output rests at the same 6 V.
5. Simulated output swing: `6 V ± 1.01 V` = 4.98 V to 7.00 V (mean 5.99 V). Maximum undistorted swing: `V⁺ − 3 V = 9 V` peak-to-peak for 1.5 V headroom on each side.
6. Corner frequencies: input `1/(2π × 110 kΩ × 0.22 µF) = 6.6 Hz`; gain leg `1/(2π × 1 kΩ × 15 µF) = 10.6 Hz`.

* **3. Tricky Points Top Companies Ask:**
- **Rail-to-rail does not rescue the ground-centred design:** the output still cannot go below the lower rail (see the half-wave result), so the signal has to be moved to a level inside the supply.
- **Make the dc gain 1:** if the gain-setting leg were not decoupled by a capacitor, the 6 V bias would be amplified by 101 and the output would saturate immediately.
- **Bypass the reference** (and use a follower if the bias also supplies the load): the divider's output impedance is 110 kΩ, and any supply ripple coupled into it is amplified by the full gain.
- **The optional resistors at the connectors** keep dc off the external cables so that no click is heard when the amplifier is connected.
- **Use low-voltage op-amps below ±5 V:** a 411-type op-amp is not even specified for a total supply below about 10 V.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One supply means the signal sits on a bias level (≈ V⁺/2); an op-amp can never swing past its rails.**" Bias the input, coupling capacitors block the dc.

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_36.svg)
KiCad source: `schematics/kicad/q4_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 kHz microphone amplifier on a single 12 V supply, with the input centred on ground and with the input biased at half supply](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_36.png)

**Key points (from the simulation):**

- Ground-centred input, 411-type: output stuck at **1.50 V**; rail-to-rail output: half-wave **0.02 to 1.01 V**.
- Input biased at V⁺/2: full sine **4.98 to 7.00 V** around **5.99 V**.

## Question 37: A gain-of-4 amplifier on a single +5 V supply is driven by a 0 to 1.5 V triangle. How far does the output swing with a general-purpose op-amp and with a ground-sensing, rail-to-rail-output op-amp?

* **Source & Skill Tag:** [1] §4.6.3 "Single-supply" op-amps | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
"Single-supply" (ground-sensing) op-amps are designed so that the input range includes the negative rail (usually down to about −0.3 V) and, in the rail-to-rail-output versions, the output can swing close to both rails. A general-purpose op-amp keeps about 1.5 V away from each rail, so with a 5 V supply it has only a 2 V output window. In the simulation the general-purpose amplifier output stays at **1.50 V** while the input is below 0.375 V, follows `4 × V_in` only between 1.5 V and 3.5 V (inputs of 0.375 to 0.875 V) and clips at **3.50 V** for larger inputs, a total linear span of 2.0 V. The ground-sensing, rail-to-rail part follows `4 × V_in` from **0.02 V up to 4.98 V**, a span of 4.96 V, and is linear for inputs up to 1.245 V. This is why low-voltage designs use these parts. A restriction remains: the output can never go below ground, so an ac signal centred on ground (Q4.36) still needs a bias level.

* **2. Step-by-Step Calculation:**
1. Gain: `1 + R₂/R₁ = 1 + 30 kΩ/10 kΩ = 4`.
2. General-purpose output window: `1.5 V` to `5 V − 1.5 V = 3.5 V`; input range that stays linear: `1.5/4 = 0.375 V` to `3.5/4 = 0.875 V` (a window of only 0.5 V of input).
3. Output swing of the general-purpose part: 3.5 V − 1.5 V = **2.0 V**.
4. Rail-to-rail part: limits `0.02 V` and `4.98 V`: swing `4.98 − 0.02 = 4.96 V`; largest input `4.98/4 = 1.245 V`.
5. For a 1.5 V peak input the output wants 6 V: both circuits clip, the rail-to-rail part at 4.98 V from `V_in = 1.245 V` until `V_in` falls again (simulated clipping plateau from about 0.83 to 1.17 ms).

* **3. Tricky Points Top Companies Ask:**
- **"Ground-sensing" is an input and output statement:** the common-mode range typically extends 0.2–0.3 V below ground, and the output reaches ground only to within a few millivolts (CMOS) or about 0.1 V (bipolar) with a load.
- **Rail-to-rail output swing depends on the load:** it is specified for a given load current; heavy loads reduce the usable swing.
- **Rail-to-rail inputs are a separate feature:** some parts have rail-to-rail outputs but their inputs stop 1–1.5 V short of the positive rail; check the common-mode range for followers and non-inverting stages.
- **"Over-the-top" parts** accept inputs even beyond the positive rail, useful for high-side current sensing.
- **Model note:** the simulation applies the output limits only; real parts additionally limit the input range, which this model does not reproduce.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A 411-type loses 1.5 V at each rail; a rail-to-rail op-amp loses about 20 mV.**" On 5 V the difference is 2 V against 5 V of swing.

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_37.svg)
KiCad source: `schematics/kicad/q4_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output of a gain-of-4 amplifier on a 5 V supply for a general-purpose and a ground-sensing rail-to-rail op-amp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_37.png)

**Key points (from the simulation):**

- General-purpose op-amp: output limited to **1.50 V to 3.50 V** (span 2.0 V); linear for 0.375 to 0.875 V input.
- Ground-sensing rail-to-rail op-amp: **0.02 V to 4.98 V** (span 4.96 V); linear up to 1.245 V input.

## Question 38: In a single-supply photometer (10 MΩ feedback, full scale 5 V for 0.5 µA) the op-amp has a ±10 mV offset. What error does it cause, and why is no offset trim needed?

* **Source & Skill Tag:** [1] §4.6.3A Example: single-supply photometer (Figure 4.80) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A photodiode current is converted to voltage by a transimpedance stage with `R_f = 10 MΩ` (output `V = I × R_f`, so 0.5 µA gives 5 V). The 10 pF capacitor across R_f rolls the response off above `1/(2π × 10 MΩ × 10 pF) = 1.6 kHz` and keeps the stage stable (§4.9.3). Because the output is known to be positive, the circuit suits a single supply and a ground-sensing op-amp. The offset voltage appears directly at the output (the input is a current source, so the noise gain is 1 at dc): a ±10 mV offset adds ±10 mV, which is **0.2 % of the 5 V full scale**; the simulation shows **+9.5 mV and −10.5 mV** (the extra −0.5 mV is the dynamic lag of the 10 MΩ·10 pF filter behind the 5 V/s ramp used in the simulation). No offset trim is needed: the error is below the resolution of a typical meter. The full-scale output of the ideal case simulates as **4.9995 V**. A negative offset makes the output want to go below ground: a real ground-sensing output stops near 0 V, so the first `10 mV/10 MΩ = 1 nA` of photocurrent (0.2 % of range) is simply hidden.

* **2. Step-by-Step Calculation:**
1. Transimpedance: `V_out = I × R_f = 0.5 µA × 10 MΩ = 5.0 V` (simulated 4.9995 V for V_os = 0).
2. Bandwidth: `f = 1/(2π R_f C_f) = 1/(2π × 10 MΩ × 10 pF) = 1.59 kHz`.
3. Offset: with the input node sitting at the offset voltage and no input current, `V_out = V_os` ⇒ ±10 mV; in percent of full scale `10 mV/5 V = 0.2 %`.
4. Simulated error against `R_f × I`: **+9.5 mV** (V_os = +10 mV) and **−10.5 mV** (V_os = −10 mV), with the ideal case at −0.5 mV (all values include the 0.5 mV dynamic lag).
5. Dead zone for negative offset: `|V_os|/R_f = 10 mV/10 MΩ = 1 nA`.
6. Bias current: the 0.6 pA of a micropower CMOS part is `0.6 pA × 10 MΩ = 6 µV` at the output, negligible.

* **3. Tricky Points Top Companies Ask:**
- **Use a CMOS/FET op-amp here:** a bipolar part with an input bias current of 10–100 nA would create 0.1–1 V of error across 10 MΩ.
- **The feedback capacitor is not optional:** it cancels the pole formed by the photodiode capacitance with R_f, which otherwise causes ringing or oscillation (§4.9.3).
- **Output near ground:** the output of the ground-sensing op-amp does not reach 0 V exactly; at zero light the meter reads the output offset or the output's low-level limit.
- **Leakage:** board leakage across a 10 MΩ resistor matters; keep the node clean, or guard it.
- **Higher supply voltages (up to 15 V) work too,** but the full-scale output must stay inside the output range of the op-amp.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**V = I × R_f; offset adds directly to the output.**" For a 5 V full scale, 10 mV is only 0.2 %: a trim is not needed.

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_38.svg)
KiCad source: `schematics/kicad/q4_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: photometer output against photocurrent and error against 10 megohm times current for offsets of 0 and plus or minus 10 mV](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_38.png)

**Key points (from the simulation):**

- Full-scale output **4.9995 V** at 500 nA; error against `R_f × I`: **+9.5 mV** (V_os = +10 mV), **−10.5 mV** (−10 mV), −0.5 mV (V_os = 0, lag only).
- The offset is a constant error, independent of the photocurrent; it is 0.2 % of full scale.

## Question 39: A rail-splitter follower (mid-supply at 4.5 V, 1 µF to each rail) rings when the load current steps by 4.5 mA. How does a small series resistor cure the ringing, and what does it cost?

* **Source & Skill Tag:** [1] §4.6.1B Supply splitter (Figures 4.73–4.76), §4.6.2 Capacitive loads | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A follower connected to a resistive divider (100 kΩ/100 kΩ across a 9 V battery) produces a low-impedance mid-battery point that can be used as circuit "ground", with two 1 µF capacitors to the rails so the new ground is a good signal common. The output resistance of the op-amp together with these capacitors forms a lagging phase shift inside the feedback loop; the simulated response to a 4.5 mA load step shows a dip of **4.4 mV followed by ringing** (oscillation near the loop-gain crossover, a few µs per cycle). A small damping resistor in series with the output **removes the ringing**: `R_s = 5 Ω` gives a smooth response, but the dc output impedance has increased, so the output settles **22.5 mV lower** (= 4.5 mA × 5 Ω); `R_s = 15 Ω` shifts it by **67.5 mV**. The better remedy (Q4.10) is to take the dc feedback from the load side and a fast path from the op-amp's pin; ready-made rail-splitter ICs (stable into any capacitance above about 0.33 µF) exist too.

* **2. Step-by-Step Calculation:**
1. Divider: `9 V × 100 k/(100 k + 100 k) = 4.5 V` (simulated rest level 4.500 V); the 0.1 µF capacitor filters the divider noise.
2. Effective load capacitance: two 1 µF capacitors from the output to V⁺ and V⁻ (ac-wise in parallel): **2 µF**.
3. Loop: with `R_out = 10 Ω`, `f_p = 1/(2π × 10 Ω × 2 µF) = 8 kHz`; for GBW = 0.7 MHz the crossover is near `√(GBW × f_p) = 75 kHz`, where the phase lag of the load pole is about 83°: phase margin of only a few degrees, hence ringing (period ≈ 13 µs).
4. Damping resistor: the dc error equals the load current times the resistor: `4.5 mA × 5 Ω = 22.5 mV` and `4.5 mA × 15 Ω = 67.5 mV` (simulated **−22.5 mV** and **−67.5 mV**).
5. Settling time constant with R_s: `R_s × C ≈ 5 Ω × 2 µF = 10 µs` (about 4.6 time constants to 1 %).

* **3. Tricky Points Top Companies Ask:**
- **The ringing is the "ghost" of an oscillation:** a different op-amp or a larger capacitor can turn it into a sustained oscillation, not just ringing.
- **Resistor value:** a few ohms are enough; the larger the resistor, the larger the dc error and the slower the recovery from a load step.
- **Split feedback** (slow dc feedback from downstream of the resistor, fast feedback from the op-amp pin) preserves both stability and dc accuracy, at the cost of one more resistor and capacitor.
- **Do not rely on a "stable with any capacitive load" claim alone:** even such an op-amp has a peak in its output impedance, which is the ringing seen here.
- **Overcompensation pins:** some op-amps allow a capacitor to ground to move the dominant pole lower and gain phase margin (§4.9).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Op-amp R_out × a big bypass capacitor = a pole inside your loop.**" A few ohms in series, or split feedback, buys phase margin.

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_39.svg)
KiCad source: `schematics/kicad/q4_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: rail-splitter output after a 4.5 mA load step for series damping resistors of 0, 5 and 15 ohms](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_39.png)

**Key points (from the simulation):**

- R_s = 0: dip **4.4 mV** and ringing, no dc shift; R_s = 5 Ω: no ringing, **−22.5 mV** dc shift.
- R_s = 15 Ω: monotonic, **−67.5 mV** dc shift (dc output resistance).

## Question 40: A zero-crossing detector must work from a +5 V logic supply but accept inputs of up to 150 V rms. How do R₁, two small diodes and a divider protect the comparator, and what does the circuit dissipate?

* **Source & Skill Tag:** [1] §4.6.6 Zero-crossing detector (Figure 4.85) | Hardware Interview Skills
* **1. Direct Answer:**
The input resistor `R₁ = 47 kΩ` limits the current into a clamp: D₁ (to +5 V) and D₂ (to ground) limit the node after R₁ to about **−0.6 V and +5.6 V** (simulated for a 100 V peak, 50 Hz input: **−0.602 V and +5.602 V**). A divider R₂/R₃ (7.5 kΩ/6.2 kΩ) then limits the comparator input to **−0.27 V**, safely above the −0.3 V negative limit of a comparator such as the LM393, which can sense inputs down to its negative rail (ground) but not below. Positive feedback (R₄/R₅, about 50 mV of hysteresis in this model) gives clean switching: the simulated output is a **0 to 5.0 V square wave with exactly 4 edges in 40 ms** (two cycles at 50 Hz) for the sine input. The power in R₁ is the limiting factor: `V_rms²/R₁ = (150 V)²/47 kΩ = 0.48 W`, which is why a 3 W resistor is chosen (rated well above the operating dissipation; it must also withstand the transient overvoltage).

* **2. Step-by-Step Calculation:**
1. Clamp levels: `−V_F(D₂) = −0.60 V` and `+5 V + V_F(D₁) = +5.60 V` (simulated −0.602 V and +5.602 V).
2. Current into the clamp at 100 V peak: `(100 V − 5.6 V)/47 kΩ ≈ 2.0 mA` through D₁ (and 2.1 mA through D₂ on the negative half), within a 1N914's ratings.
3. Divider: `0.6 V × 6.2 k/(7.5 k + 6.2 k) = 0.27 V` ⇒ comparator input minimum `−0.27 V` (simulated −0.272 V); the positive clamp level gives `5.6 × 6.2/13.7 = 2.5 V` at the comparator input (simulated 2.543 V).
4. Dissipation in R₁ at 150 V rms: `150² / 47 000 = 0.48 W` (about 0.11 W at the 70.7 V rms of the simulation).
5. Edges: the output toggles when the divided input crosses the thresholds: **4 transitions in 40 ms** (two full 50 Hz cycles).

* **3. Tricky Points Top Companies Ask:**
- **Comparators are not op-amps:** the LM393 has no frequency compensation (it oscillates with linear feedback) and an open-collector output that needs a pull-up resistor.
- **Hysteresis prevents chatter:** without it, noise near the zero crossing produces a burst of output transitions (see Q4.16).
- **Input resistor rating:** power and voltage rating matter; an ordinary ¼ W resistor would fail at the full 150 V rms (and the ratings for surge/transient must be checked).
- **High input impedance** is retained: R₁ is large compared with the rest of the divider, so the input impedance is nearly constant, about 47 kΩ + the divider.
- **Model note:** the simulation uses a ground-sensing op-amp with positive feedback (±5 V swing, thresholds 0 and −50 mV) in place of a comparator; it demonstrates the clamp and switching, not the open-collector output.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Big series resistor + two diodes to the rails clamps any input; the divider keeps the pin above −0.3 V.**" Rate the resistor for V²/R.

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_40.svg)
KiCad source: `schematics/kicad/q4_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 100 volt peak sine input, clamped node voltages and logic output of a zero-crossing detector](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_40.png)

**Key points (from the simulation):**

- Node after R₁: **−0.602 V to +5.602 V** for a ±100 V input; comparator input minimum **−0.272 V**.
- Output **0 / 5.0 V**, **4 edges** in 40 ms.

## Topic reference — T4.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.6.1 | Biasing single-supply ac amplifiers (A. reference voltage; B. supply splitter) | 261–263 | Q4.36, Q4.39 |
| §4.6.2 | Capacitive loads | 264–265 | Q4.39 |
| §4.6.3 | "Single-supply" op-amps (A. example: single-supply photometer) | 265–267 | Q4.37, Q4.38 |
| §4.6.6 | Zero-crossing detector | 269–270 | Q4.40 |
| §4.6.4–§4.6.5 | Example: voltage-controlled oscillator; VCO implementation: through-hole versus surface-mount | 267–269 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.9 Other Amplifier Types and Typical Op-Amp Circuits

## Question 41: A 0.5 mΩ shunt carries 0–100 A and a differential amplifier of gain 200 turns it into 0–10 V. What do 1 % resistors and a 1 V common-mode voltage do to the reading?

* **Source & Skill Tag:** [1] §4.8.3 Load-current-sensing circuit (Figure 4.91) | Hardware Interview Skills
* **1. Direct Answer:**
The shunt voltage (0–50 mV) rides on a common-mode voltage of about a volt (the ground-lead drop), so the op-amp is wired as a differential amplifier with gain `R₂/R₁ = 200`. Two errors come from the resistors: the gain error (the ratio of the pair R₂/R₁ is off) and the common-mode error (the two ratios R₂/R₁ and R₄/R₃ differ). With ideal resistors the simulated full-scale output is 9.978 V (−21.7 mV, 0.2 %, from the finite open-loop gain of 10⁵). With R₂ = 19.8 kΩ and R₄ = 20.2 kΩ (both 1 % off in the worst direction) the full-scale error becomes −121 mV (gain 198, −1 %), and the 1 V common-mode voltage adds about **+20 mV** (simulated +16.9 mV at 0 A against −2.8 mV without common mode). That is the equivalent of 0.2 A at the input, i.e. about 80 dB of common-mode rejection. Tying the op-amp's negative supply to the low end of the shunt keeps the common-mode voltage above the negative rail of a single-supply part.

* **2. Step-by-Step Calculation:**
1. Gain `R₂/R₁ = 20 kΩ/100 Ω = 200`; 100 A × 0.5 mΩ = 50 mV → 10 V.
2. Common-mode gain `A_cm = (R₄/(R₃+R₄))(1+R₂/R₁) − R₂/R₁ ≈ (R₄/R₃ − R₂/R₁)/(1+R₄/R₃)`; with ratios 202 and 198 this is about 0.02, so 1 V gives +20 mV.
3. Common-mode rejection `200/0.02 = 10 000` (80 dB) for 1 % resistors.
4. Gain error for R₂ = 19.8 kΩ: `−1 %` of 10 V = −100 mV; simulated −101 mV with common mode, −121 mV without it (the extra −21.7 mV is the finite open-loop gain).
5. Input-referred, the +20 mV is `20 mV/200 = 100 µV` = 0.2 A of shunt current.

* **3. Tricky Points Top Companies Ask:**
- **Match the resistor ratios, not the values:** use 0.1 % parts or an integrated difference amplifier with laser-trimmed resistors.
- **Kelvin (4-terminal) shunt:** the sense leads carry no current, so lead resistance adds no error.
- **Rail limits:** a single-supply op-amp must keep the common-mode voltage within its input range (§4.6).
- **Power:** 100 A through 0.5 mΩ dissipates 5 W in the shunt; a trade-off between signal size and loss.
- **Heating of the shunt** changes its resistance; use a low-temperature-coefficient alloy (manganin).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Differential gain = R₂/R₁; CMRR ≈ gain / (4 × tolerance).**" Resistor tolerance sets the common-mode error.

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_41.svg)
KiCad source: `schematics/kicad/q4_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output and error of a current-sense differential amplifier for matched and 1 percent mismatched resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_41.png)

**Key points (from the simulation):**

- Matched resistors: full-scale output **9.978 V** (−0.2 % finite gain).
- 1 % mismatch: common-mode error about **+20 mV**, gain error **−1 %** (−101 mV at 100 A).

## Question 42: At 10 A (5 mV across the shunt) the sensor must be accurate to 1 %. How much offset voltage can the op-amp have, and how do an LM358A, a trimmable precision part and a zero-drift part compare?

* **Source & Skill Tag:** [1] §4.8.3 Load-current-sensing circuit (offset discussion) | Hardware Interview Skills
* **1. Direct Answer:**
The offset voltage is amplified by the same gain of 200 as the signal. At 10 A the shunt gives 5 mV, so 1 % accuracy needs `V_os ≤ 1 % × 5 mV = 50 µV`. The simulated output at 10 A (ideal 1.000 V) is **1.600 V** for a 3 mV offset (60 % error, the untrimmed LM358A), **1.016 V** for 80 µV (1.6 %), **1.008 V** for 40 µV (0.8 %) and **1.001 V** for 5 µV (0.1 %, a chopper-stabilised part). A cheap part therefore needs an external trim (and a production step), a precision part with a small untrimmed offset avoids it, and a zero-drift part removes both the trim and the drift with temperature.

* **2. Step-by-Step Calculation:**
1. Signal at 10 A: `10 A × 0.5 mΩ = 5 mV`; output `5 mV × 200 = 1.000 V`.
2. Offset error at the output: `200 × V_os`: 3 mV → 0.600 V; 80 µV → 16 mV; 40 µV → 8 mV; 5 µV → 1 mV.
3. Percent error: 60 %, 1.6 %, 0.8 %, 0.1 % (simulated 60.00 %, 1.60 %, 0.80 %, 0.10 %).
4. Requirement: `V_os,max = 0.01 × 5 mV = 50 µV`; only the last two parts meet it untrimmed.

* **3. Tricky Points Top Companies Ask:**
- **Offset drifts with temperature:** a one-time trim does not cure the drift, so a zero-drift part is better for long-term accuracy.
- **Percent error rises at low current:** at 1 A the same offset gives ten times the percentage error.
- **Cost is more than the part:** trimming needs test equipment, time and inventory.
- **Add the other errors:** common-mode (Q4.41), bias current and the shunt's temperature coefficient.
- **Single-supply parts** cannot show negative offset errors near zero because the output stops at ground.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Output error = gain × V_os; 1 % at 10 % of full scale needs V_os < 1 µV per 100 µV of signal.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_42.svg)
KiCad source: `schematics/kicad/q4_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output error at 10 amperes for four op-amp offset voltages](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_42.png)

**Key points (from the simulation):**

- Error at 10 A: **60.0 %**, **1.6 %**, **0.8 %**, **0.1 %** for offsets of 3 mV, 80 µV, 40 µV and 5 µV.
- Only offsets below 50 µV reach the 1 % target.

## Question 43: How does a stuck-node tracer (inverting gain 100 with back-to-back Schottky diodes in the feedback) keep a zero-centre meter on scale from 100 µV to 1 V?

* **Source & Skill Tag:** [1] §4.8.2 Stuck-node tracer (Figures 4.89, 4.90) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The tracer measures the tiny voltage drops (about 530 µV per inch for a 10 mA test current in a typical 10-mil trace) along a trace that is shorted to ground. It is a battery-powered inverting amplifier of gain 100 (100 kΩ/1 kΩ) driving a zero-centre meter of about ±0.4 V full scale. Without diodes any input above 4 mV would push the meter off scale (250 % at 10 mV in the simulation). Back-to-back Schottky diodes in parallel with the feedback resistor conduct at about 0.25 V, so at large outputs the gain falls: the simulated deflection is **2.5 %** at 100 µV, **25 %** at 1 mV, **62.5 %** at 10 mV, **63 %** at 100 mV and **67 %** at 1 V. Small inputs still get the full gain, large ones are compressed, which gives a nonlinear scale with a dynamic range of 10⁴.

* **2. Step-by-Step Calculation:**
1. Gain: `R₂/R₁ = 100 kΩ/1 kΩ = 100`; full scale 0.4 V corresponds to 4 mV input.
2. Small signal (diodes off): `|V_out| = 100 × V_in`: 100 µV → 10 mV = 2.5 % of 0.4 V; 1 mV → 100 mV = 25 %.
3. Diode knee: Schottky forward voltage ≈ 0.25 V (20 Ω): the output cannot exceed about `0.25 V + I × 20 Ω`; at 1 V in, `I = 1 mA` → 0.27 V = 67 %.
4. Without diodes: 10 mV in → 1 V out = 250 % (the model's rails limit it at 350 %).
5. Trace resistance 53 mΩ/in × 10 mA = 530 µV/in, i.e. a 100 µV resolution is about 0.2 inch.

* **3. Tricky Points Top Companies Ask:**
- **Why Schottky diodes:** their low forward voltage starts the compression early, within the meter range.
- **The input offset must be below 100 µV** while the supply current stays in the microampere range (an OP193-type part).
- **No on/off switch** is needed if the drain is below about 20 µA (battery life of years).
- **Diodes also leak:** at the small-signal end their leakage must stay far below the 4 mV/100 kΩ = 40 nA through the resistor.
- **Floating supply:** batteries let the tracer float on the circuit under test without a ground reference.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Diodes across the feedback resistor turn a linear amplifier into a compressor.**" The gain is 100 for small signals and falls for large ones.

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_43.svg)
KiCad source: `schematics/kicad/q4_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: meter deflection against input voltage for a gain-of-100 amplifier with and without feedback diodes](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_43.png)

**Key points (from the simulation):**

- Deflection with diodes: **2.5 %**, **25 %**, **62.5 %**, **63 %**, **67 %** at 100 µV, 1 mV, 10 mV, 100 mV, 1 V.
- Without diodes the meter would peg beyond full scale above about 4 mV.

## Question 44: A suntan monitor integrates a 1 nA photodiode current on 2 µF and sounds an alarm at a set dose. What is the ramp rate and when does the alarm sound if the sun gets hazy for a while?

* **Source & Skill Tag:** [1] §4.8.4 Integrating suntan monitor (Figure 4.92) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An op-amp integrator accumulates the photocurrent: `dV/dt = I/C`, so 1 nA on 2 µF gives **0.5 mV/s** (simulated 0.500 mV/s) and 0.1 nA in haze gives 0.05 mV/s. The output is the dose (current × time), so the alarm moment depends on the history, not on the instantaneous light. A Schmitt trigger set at 2.5 V (rising threshold about 2.525 V because of the hysteresis) corresponds to a dose of about 5000 nA·s, i.e. 5000 s of full sun. For a profile of 2000 s of sun, 2000 s of haze and sun again, the integrator reaches 1.000 V at 2000 s, 1.100 V at 4000 s and the alarm fires at **6850 s**, as predicted from the dose (2000 + 200 + 2850 nA·s = 5050 nA·s).

* **2. Step-by-Step Calculation:**
1. Ramp: `I/C = 1 nA/2 µF = 0.5 mV/s`.
2. Dose to alarm: `C × V = 2 µF × 2.525 V = 5050 nA·s`.
3. First 2000 s at 1 nA: 2000 nA·s (1.000 V); next 2000 s at 0.1 nA: 200 nA·s (1.100 V at 4000 s).
4. Remaining dose `5050 − 2200 = 2850 nA·s` at 1 nA takes 2850 s: alarm at `4000 + 2850 = 6850 s` (simulated 6850 s).
5. Hysteresis: `9 V × 100 k/10 M = 90 mV` between the switching levels (2.525 V rising, 2.435 V falling).

* **3. Tricky Points Top Companies Ask:**
- **Leakage and bias current:** a CMOS micropower op-amp with pA-level bias current is mandatory when the signal is 1 nA; the drift of 1 pA is 0.1 % of the signal.
- **Capacitor choice:** film capacitors have low leakage and low dielectric absorption.
- **Reset button** discharges C₁; the Schmitt trigger prevents chatter at the threshold.
- **Offset of the op-amp** also integrates (V_os/R is zero here, but bias current is not) and sets the accuracy at low light.
- **Better solutions** use an A/D converter and a microcontroller (later chapters).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Integrator output = (1/C) ∫ I dt.**" Dose is charge; the alarm is a charge threshold.

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_44.svg)
KiCad source: `schematics/kicad/q4_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: photocurrent, integrator output and alarm output of the suntan monitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_44.png)

**Key points (from the simulation):**

- Ramp **0.500 mV/s** in full sun, **0.050 mV/s** in haze.
- Alarm at **6850 s** for the sun-haze-sun profile.

## Question 45: A decade amplifier with settable gain 1, 10, 100 must keep its gain up to 100 kHz. What op-amp fT and slew rate do you need, and what does the 40 dB setting give at 100 kHz?

* **Source & Skill Tag:** [1] §4.8.1 General-purpose lab amplifier (Figure 4.87) | Hardware Interview Skills
* **1. Direct Answer:**
For a non-inverting amplifier the closed-loop bandwidth is about `f_T/G`. With an op-amp of `f_T = 16 MHz` the gain-of-100 setting has its −3 dB point near 160 kHz, so at the instrument's top frequency of 100 kHz the loop gain is only `f_T/(G·f) = 1.6`. The simulated gains at 100 kHz are **0.00 dB**, **19.98 dB** and **38.57 dB** (the 40 dB setting is 1.4 dB, 15 %, low) against 1 kHz values of 0, 20 and 40 dB. Fast slewing is needed too: a ±15 V sine at 100 kHz needs `2π · 100 kHz · 15 V = 9.4 V/µs`, far below the 55 V/µs of the op-amp. Protection (a 10 MΩ input resistor with clamp diodes) and a power buffer inside the loop complete the instrument.

* **2. Step-by-Step Calculation:**
1. Bandwidth: `f_−3dB ≈ f_T/G = 16 MHz/100 = 160 kHz` for gain 100; 1.6 MHz for gain 10.
2. Gain at 100 kHz: `|A| = G/√(1 + (G·f/f_T)²)`: for G = 100: `100/√(1 + 0.39) = 84.8 = 38.57 dB` (simulated 38.57 dB).
3. For G = 10: `10/√(1 + 0.0039) = 9.98` = 19.98 dB (simulated).
4. Slew-rate requirement: `2π f V_p = 2π × 100 kHz × 15 V = 9.4 V/µs`.
5. Input bias: `10 MΩ × 10 pA = 0.1 mV` error with an open input.

* **3. Tricky Points Top Companies Ask:**
- **Gain accuracy needs loop gain:** at 40 dB and 100 kHz the loop gain of 1.6 is too low for a precise gain; the book relies on its 16 MHz op-amp for "some" loop gain.
- **Bandwidth switches (C₃–C₅)** reduce unwanted bandwidth and noise.
- **Power buffer in the loop** needs a much higher bandwidth than the op-amp, or the extra pole spoils the phase margin.
- **Input protection:** R₂ and clamp diodes limit the op-amp input to the rails ±0.6 V, surviving ±150 V.
- **Offset adjust** (a second inverting amplifier injecting current into the summing node) lets the output be offset by ±10 V.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Closed-loop bandwidth = f_T / gain.**" At 40 dB you need f_T ≥ 100 × (the bandwidth you want to keep accurate).

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_45.svg)
KiCad source: `schematics/kicad/q4_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: closed-loop gain against frequency for gains of 0, 20 and 40 dB with a 16 megahertz fT op-amp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_45.png)

**Key points (from the simulation):**

- Gain at 100 kHz: **0.00**, **19.98**, **38.57 dB**.
- Slew-rate need at 100 kHz and 15 V peak: **9.4 V/µs**.

## Topic reference — T4.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.7 | Other amplifiers and op-amp types | 270–274 | background |
| §4.8.1 | General-purpose lab amplifier | 274–275 | Q4.45 |
| §4.8.2 | Stuck-node tracer | 275–277 | Q4.43 |
| §4.8.3 | Load-current-sensing circuit | 277–278 | Q4.41, Q4.42 |
| §4.8.4 | Integrating suntan monitor | 278–280 | Q4.44 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T4.10 Frequency Compensation, Phase Margin and Stability

## Question 46: State the stability criterion for a feedback amplifier. How do the phase margin of a unity-gain follower, its step overshoot and its closed-loop peaking change when the op-amp's second pole moves from 3 MHz to 1 MHz to 400 kHz?

* **Source & Skill Tag:** [1] §4.9 and §4.9.1 Gain and phase shift versus frequency (A. Stability criterion), Figures 4.96–4.98 | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Every stage inside an op-amp adds a low-pass pole, and each pole adds up to 90° of lag. The amplifier is stable when its open-loop phase shift is **less than 180° at the frequency where the loop gain falls to 1**; the distance to 180° is the **phase margin (PM)**. The follower is the worst case, because its feedback factor is 1 and the loop gain equals the open-loop gain. With a dominant pole that gives `f_T = 1 MHz` and a second pole `f₂`, the simulated follower has PM = **72°, 52° and 35°** for `f₂ = 3 MHz, 1 MHz, 400 kHz`. The step response overshoots by **0.4 %, 16 % and 35 %**, and the closed-loop gain peaks by 0, **+1.1 dB** and **+4.3 dB**. A phase margin near 60° or more gives a clean response; below about 45° the amplifier rings, and at 0° it oscillates.

* **2. Step-by-Step Calculation:**
1. Loop gain of the follower: `L = A(jf)·1 = A₀/[(1 + jf/f₁)(1 + jf/f₂)]`, with `f₁ = f_T/A₀ = 10 Hz`.
2. Crossover `f_c` from `|L| = 1`: `(f_T/f)/√(1 + (f/f₂)²) = 1`. For `f₂ = 3 MHz`: `f_c = 0.95 MHz`; for 1 MHz: 0.79 MHz; for 400 kHz: 0.57 MHz.
3. Phase margin `PM = 90° − arctan(f_c/f₂)`: 90° − 17.6° = **72°**; 90° − 38.2° = **52°**; 90° − 55.1° = **35°**.
4. Damping ratio from the loop `ζ = ½√(f₂/f_T)`: 0.32 for `f₂ = 400 kHz` → overshoot `exp(−πζ/√(1 − ζ²)) = 35 %` (simulated 35.1 %) and closed-loop peak `1/(2ζ√(1 − ζ²)) = 1.67 = 4.4 dB` (simulated +4.3 dB).
5. Rule of thumb PM ≈ 100·ζ: 52° → ζ ≈ 0.5 → overshoot about 16 % (simulated 16.3 %), peak 1.25 dB (simulated 1.1 dB).

* **3. Tricky Points Top Companies Ask:**
- **The criterion is about the loop gain,** not the open-loop gain: the Bode plot of loop gain versus frequency is what matters.
- **Gain peaking in the closed-loop response** is the frequency-domain symptom of low phase margin; overshoot and ringing in the step response is the time-domain symptom.
- **Followers are hardest:** feedback factor `β = 1` keeps the loop gain as high as it can be, so the crossover frequency (and the phase lag) is the highest.
- **Parasitics erode the margin:** a capacitive load, a long cable or stray capacitance at the inverting input each add a pole (the second pole here is `R_out·C_L`).
- **Phase margin is also needed over temperature and supply spread,** so designs target 60° or more instead of the 45° that would just work.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Loop gain = 1 at a phase shift of −180° means oscillation; keep 60° of margin.**" The step response rings by roughly `100 − PM` percent when PM is between 30° and 70°.

* **5. Circuit Diagram:** ![KiCad schematic for Question 46](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_46.svg)
KiCad source: `schematics/kicad/q4_46.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step response and closed-loop gain of a follower for three values of the second pole](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_46.png)

**Key points (from the simulation):**

- Phase margin **72°, 52°, 35°** (second pole 3 MHz, 1 MHz, 400 kHz): overshoot **0.4 %, 16 %, 35 %**.
- Closed-loop gain peaking **+1.1 dB** and **+4.3 dB** for the two lower margins, none for 72°.

## Question 47: Why do manufacturers compensate op-amps with a low-frequency dominant pole, and what do you gain from a decompensated version (for example fT = 5 MHz instead of 1 MHz) if the circuit never runs at unity gain?

* **Source & Skill Tag:** [1] §4.9.1 Gain and phase shift versus frequency; §4.9.2 Amplifier compensation methods (A. Dominant-pole compensation, B. Decompensated and uncompensated op-amps, C. Pole-zero compensation), Figures 4.99–4.103 | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Without compensation the open-loop gain of a multistage amplifier would fall at 6, then 12, then 18 dB per octave and reach unity gain with more than 180° of phase shift. **Dominant-pole compensation** moves the first pole down (typically to 1–20 Hz) so that the gain crosses unity while the phase is still near −90°, because the next pole is still above the crossover; you give up open-loop gain to buy stability, and the unity-gain frequency becomes `f_T = g_m/(2π C_c)`. A **decompensated** op-amp (such as the OP37, stable for `A_V ≥ 5`) has a smaller compensation capacitor and thus a higher `f_T`; in the simulation with the same 3 MHz second pole, `f_T` 1 MHz → 5 MHz gives the follower PM **72° → 42°** and a step overshoot of **0.4 % → 27 %**, but at a gain of 10 the amplifier is still stable (PM 88° and 81°) and has a −3 dB bandwidth of **516 kHz instead of 92 kHz**. In pole-zero compensation a zero cancels the second pole, so that the response keeps a single slope until the third pole.

* **2. Step-by-Step Calculation:**
1. Compensated follower: `f_c = 0.95 MHz`, `PM = 90° − arctan(0.95/3) = 72°` (simulated 72°, overshoot 0.4 %).
2. Decompensated follower: `(5 MHz/f)/√(1 + (f/3 MHz)²) = 1` → `f_c = 3.3 MHz`, `PM = 90° − arctan(3.3/3) = 42°` (simulated 42°); overshoot 27 %.
3. Gain of 10 (`β = 0.1`): the crossover falls to about `f_T/10`: 0.1 MHz and 0.5 MHz, far below the second pole, so PM = 88° and 81°.
4. Closed-loop bandwidth at `G = 10` is about `f_T/G`: 100 kHz and 500 kHz (simulated −3 dB at 92 kHz and 516 kHz).
5. Minimum stable gain for 60° of margin: `f_c = f₂·tan 30° = 1.7 MHz`, so `G ≈ f_T/f_c ≈ 5/1.7 ≈ 3` (compare the OP37 minimum gain of 5).

* **3. Tricky Points Top Companies Ask:**
- **Only the unity-gain crossing matters:** the exact frequency of the dominant pole is irrelevant, because `C_c` is chosen to place the crossing where it is wanted (the low-frequency gain is a by-product).
- **Miller compensation is self-adjusting:** a larger gain makes the feedback capacitance look larger, which lowers the pole and keeps `f_T` constant.
- **Never use a decompensated op-amp at lower gain than specified,** because the specification is the minimum closed-loop gain for the phase margin (the OP37 data sheet says `A_V ≥ 5`).
- **Uncompensated parts** need an external capacitor (or an R–C pair for pole-zero compensation) whose value the data sheet gives for each minimum gain.
- **Pole splitting:** moving the dominant pole down moves the second pole up, so the zero in pole-zero compensation must be placed for the split value.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Compensation trades gain for stability; decompensate only when the gain is high.**" Bandwidth at gain G is `f_T/G`, so a 5× higher `f_T` buys 5× more bandwidth at the same gain.

* **5. Circuit Diagram:** ![KiCad schematic for Question 47](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_47.svg)
KiCad source: `schematics/kicad/q4_47.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step response of a follower and closed-loop gain at a gain of 10 for compensated and decompensated op-amps](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_47.png)

**Key points (from the simulation):**

- Follower (G = 1): PM **72°** (overshoot **0.4 %**) compensated, PM **42°** (overshoot **27 %**) decompensated.
- Gain of 10: −3 dB at **92 kHz** (f_T = 1 MHz) and **516 kHz** (f_T = 5 MHz), PM 88° and 81°.

## Question 48: It seems paradoxical, but the same op-amp rings as a follower and is perfectly calm at a gain of 10. Show it with gains of 1, 2, 5 and 10 and explain it with the feedback factor.

* **Source & Skill Tag:** [1] §4.9.2 B. Decompensated and uncompensated op-amps ("Some intuition"), Figure 4.102 | Hardware Interview Skills
* **1. Direct Answer:**
The loop gain is the open-loop gain times the feedback factor, `L = A·β` with `β = 1/G`. A larger closed-loop gain means a smaller feedback factor, so the loop gain crosses unity at a lower frequency (`f_c ≈ f_T/G`), farther below the second pole, where less extra phase lag has accumulated. For an op-amp with `f_T = 1 MHz` and a second pole at 400 kHz the simulation gives crossovers of **573, 368, 182 and 97 kHz**, phase margins of **35°, 47°, 66° and 76°** and step overshoot of **35 %, 5.8 %, 0.6 % and 0 %** for `G = 1, 2, 5, 10`. The price is bandwidth: the amplifier at `G = 10` has only about one tenth of the follower's speed.

* **2. Step-by-Step Calculation:**
1. Loop gain `L(jf) = (A₀/G)/[(1 + jf/f₁)(1 + jf/f₂)]`, with `f₁ = 10 Hz`, `f₂ = 400 kHz`.
2. Crossover (`|L| = 1`): 573 kHz (G = 1), 368 kHz (2), 182 kHz (5), 97 kHz (10).
3. Phase margin `PM = 90° − arctan(f_c/f₂)`: 35°, 47°, 66°, 76°.
4. Step overshoot from the simulation: 35.1 %, 5.8 %, 0.6 %, 0 % (the formula `100·exp(−πζ/√(1 − ζ²))` with `ζ ≈ PM/100` gives 31 %, 8 %, 0.2 %, 0 %).
5. Closed-loop bandwidth `f_T/G` for a clean response: 1 MHz, 500 kHz, 200 kHz, 100 kHz (the −3 dB points are higher when the loop is under-damped).

* **3. Tricky Points Top Companies Ask:**
- **Intuition:** the divider in the feedback network attenuates the signal travelling around the loop by `G`, so it is harder to sustain an oscillation than with the unity-gain feedback of a follower.
- **Check the lowest gain you will ever use,** not the nominal one: a stage that is switched to a gain of 1 (a range switch, a mute) may be the one that oscillates.
- **A follower is not 'safe':** buffers driving capacitive loads or long cables are the commonest oscillators in practice (see Q4.39).
- **Decompensated op-amps** exploit exactly this: the minimum gain given on the data sheet is the gain at which the loop-gain crossover is low enough for 45° or more of margin.
- **Compensating a low-gain stage** uses a small feedback capacitor or an output isolation resistor instead of a slower op-amp (see Q4.49 and Q4.39).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Higher closed-loop gain = lower loop gain = earlier crossover = more phase margin.**" Stability is worst at the lowest gain.

* **5. Circuit Diagram:** ![KiCad schematic for Question 48](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_48.svg)
KiCad source: `schematics/kicad/q4_48.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step responses of one op-amp used at four closed-loop gains](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_48.png)

**Key points (from the simulation):**

- Phase margin **35°, 47°, 66°, 76°** for closed-loop gains of **1, 2, 5, 10**.
- Overshoot **35 %, 5.8 %, 0.6 %, 0 %**; crossover **573, 368, 182, 97 kHz**.

## Question 49: A gain-of-10.1 amplifier (91 kΩ / 10 kΩ) rings with a step input because the inverting input has 20 pF of capacitance. How does a few picofarads across the feedback resistor cure it?

* **Source & Skill Tag:** [1] §4.9.3 Frequency response of the feedback network, Figure 4.104 | Hardware Interview Skills
* **1. Direct Answer:**
Stray and input capacitance `C_in` at the inverting input forms a low-pass with the feedback divider (`R₁‖R₂ = 9 kΩ`), a pole at `1/(2π·9 kΩ·20 pF) = 883 kHz` in the **feedback network**. It sits near the loop crossover (about 0.7 MHz for an op-amp with `f_T = 10 MHz`), so the phase margin falls to **50°** and the simulated 0.5 V step overshoots by **35 %**. A capacitor `C₁` across `R₂` adds a zero to the feedback factor, `β(s) = [R₁/(R₁ + R₂)]·(1 + sR₂C₁)/(1 + s(R₁‖R₂)(C_in + C₁))`, which gives back phase lead near the crossover: with `C₁ = 1.5 pF` the margin is **80°** (overshoot **4.2 %**) and with **3 pF** it is **97°** (no overshoot, a slightly slower rise). The exact cancellation is `C₁ = C_in·R₁/R₂ = 2.2 pF`, which makes the feedback ratio flat. The dc gain is unchanged (output 0.505 V for a 0.05 V step in all three cases).

* **2. Step-by-Step Calculation:**
1. Gain `G = 1 + 91 k/10 k = 10.1`; feedback factor `β₀ = 10/101 = 0.099`; crossover `f_c ≈ f_T β₀ ≈ 1 MHz` without the extra pole (0.74 MHz with it).
2. Feedback pole without `C₁`: `f_p = 1/(2π (R₁‖R₂) C_in) = 1/(2π·9.01 kΩ·20 pF) = 883 kHz`; phase margin `PM = 90° − arctan(f_c/f_p) = 50°` (formula and simulation agree).
3. With `C₁ = 3 pF`: zero `1/(2π R₂ C₁) = 583 kHz`, pole `1/(2π·9.01 kΩ·23 pF) = 768 kHz`, zero below pole, so a net phase lead and PM = 97°.
4. Exact cancellation `R₂C₁ = R₁C_in`: `C₁ = 20 pF · 10 k/91 k = 2.2 pF`.
5. Overshoot (simulation): 35 %, 4.2 %, 0 % for `C₁` = 0, 1.5, 3 pF.

* **3. Tricky Points Top Companies Ask:**
- **The closed-loop gain does not change at low frequency,** so the capacitor is free as far as dc and audio performance are concerned; it only reduces the bandwidth slightly (`1/(2π R₂ C₁)` = 583 kHz for 3 pF).
- **Too much capacitance** slows the response and, at a gain near 1, lowers the high-frequency feedback so much that the closed-loop gain flattens early.
- **The same trick works in an inverting amplifier,** where the summing-junction capacitance (cable, photodiode) is the problem.
- **Stray capacitance is the real value:** the op-amp's input capacitance, the PCB pad and the socket together are often 5–20 pF; compensate with a trimmer or choose a value from the data sheet.
- **An alternative** is a smaller feedback resistor (a smaller pole time constant) at the cost of load current and power.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Match the time constants: `R₂C₁ = R₁C_in` makes the feedback divider flat.**" A few picofarads across the feedback resistor buy back the lost phase.

* **5. Circuit Diagram:** ![KiCad schematic for Question 49](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_49.svg)
KiCad source: `schematics/kicad/q4_49.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step response of a gain-of-10 amplifier with 20 pF input capacitance for three feedback capacitor values](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_49.png)

**Key points (from the simulation):**

- Phase margin **50°, 80°, 97°** for `C₁` = **0, 1.5, 3 pF**; overshoot **35 %, 4.2 %, 0 %**.
- Final output **0.505 V** in all three cases (gain 10.1).

## Question 50: A differentiator (C = 10 nF, R_f = 10 kΩ) driven by a ramp rings at about 40 kHz and almost oscillates. How does a small series resistor R₁ prevent that, and what is the output on the ramp?

* **Source & Skill Tag:** [1] §4.9.3 Frequency response of the feedback network, Exercise 4.29 (differentiator, Figure 4.69) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An ideal differentiator has a closed-loop gain that rises at 6 dB per octave, so it meets the falling open-loop gain (−6 dB per octave) at a slope difference of **12 dB per octave**, which means a phase margin near zero. With `f_T = 1 MHz` the crossing is at `√(f_T/(2π R_f C)) = 40 kHz`, where the simulated phase margin is **2°**: after the ramp starts the output reaches **−96.8 mV** (the plateau is −50 mV), rings at **39.8 kHz** and still has 13 mV of ringing 0.25 ms later. A stabilising resistor `R₁` in series with C flattens the closed-loop gain at `R_f/R₁` above `1/(2π R₁ C)`; with `R₁ = 1 kΩ` the margin becomes **81°** and the response is clean (deviation below 0.13 mV after the edge). The plateau on the 500 V/s ramp is `−R_f C·dV/dt = −10 kΩ·10 nF·500 V/s = −50 mV` in both cases (simulated −50.0 mV with R₁ = 1 kΩ).

* **2. Step-by-Step Calculation:**
1. Differentiator transfer function `V_out/V_in = −sR_fC/(1 + sR₁C)`; ramp slope `0.5 V/1 ms = 500 V/s`.
2. Plateau: `−R_f C·slope = −10⁴·10⁻⁸·500 = −50 mV`.
3. Without `R₁`: noise gain `1 + sR_fC` crosses the open-loop gain `f_T/f` at `f² = f_T/(2π R_fC)`, `f = 40 kHz` (the ringing frequency, 39.8 kHz in the simulation), with `PM = 2°`.
4. With `R₁ = 1 kΩ`: noise gain flattens at `1 + R_f/R₁ = 11` above `1/(2π R₁C) = 15.9 kHz`; crossover `f_T/11 = 91 kHz`, which lies on a −6 dB/oct stretch: `PM = 81°`.
5. Cost: the differentiator action stops at `1/(2π R₁C) = 15.9 kHz`, where the gain levels off at `R_f/R₁ = 10`.

* **3. Tricky Points Top Companies Ask:**
- **Why the open-loop and closed-loop curves must cross at a 6 dB/octave slope difference:** that is the Bode form of the 45° (or better) phase-margin criterion for a loop with 90° dominant-pole lag.
- **Choose R₁ so that its corner lies well below `f_T/(1 + R_f/R₁)`;** with 1 kΩ and 10 nF the corner (15.9 kHz) is far below 91 kHz. This is the reason for the minimum resistance recommended for R₁ in Figure 4.69.
- **Integrators are friendly:** the closed-loop gain falls at 6 dB/octave, so the curves cross with a 12 dB/octave slope difference of the opposite sign (phase margin near 90°); it takes talent to make one oscillate.
- **Add a small capacitor across `R_f`** (a second rolloff) to also suppress high-frequency noise gain, as in Q4.35.
- **Noise:** a differentiator amplifies high-frequency noise; the flat gain `R_f/R₁` caps it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An ideal differentiator is unstable; add R₁ so that the gain flattens before the curves meet.**" The ringing frequency is the crossover `√(f_T/(2πR_fC))`.

* **5. Circuit Diagram:** ![KiCad schematic for Question 50](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q4_50.svg)
KiCad source: `schematics/kicad/q4_50.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: ramp input and differentiator output for two values of the stabilising resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q4_50.png)

**Key points (from the simulation):**

- R₁ about 0: PM **2°**, first extreme **−96.8 mV**, ringing at **39.8 kHz**, still **13 mV** after 0.25 ms.
- R₁ = 1 kΩ: PM **81°**, plateau **−50.0 mV**, deviation below **0.13 mV**.

## Topic reference — T4.10: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §4.9 | Feedback amplifier frequency compensation (introduction) | 280–281 | Q4.46 |
| §4.9.1 | Gain and phase shift versus frequency (A. Stability criterion) | 281–282 | Q4.46, Q4.47 |
| §4.9.2 | Amplifier compensation methods (A. Dominant-pole, B. Decompensated and uncompensated, C. Pole-zero) | 282–284 | Q4.47, Q4.48 |
| §4.9.3 | Frequency response of the feedback network (A. What to do) | 284–286 | Q4.49, Q4.50 |

Page numbers are the printed page numbers of [1].
