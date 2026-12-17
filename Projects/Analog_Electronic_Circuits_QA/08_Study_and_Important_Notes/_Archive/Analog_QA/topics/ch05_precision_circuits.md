# Precision Circuits — Q&A

[← Back to README](../README.md)

Section references such as `[1] §5.2.2` point to the References at the end of the book.

## T5.1 Precision vs Dynamic Range; Error Budgets (Worked Examples)

## Question 1: A 0–10 mV panel meter must have 10 MΩ input resistance and read zero within 1 % of full scale with the input open or shorted. Why does an op-amp with 2 mV offset and 200 pA bias current fail badly, and what does the error budget for a good part look like?

* **Source & Skill Tag:** [1] §5.2 The millivoltmeter, revisited (Figure 5.1, Table 5.1) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The meter is an op-amp current source: the op-amp forces the input voltage across a 100 Ω sense resistor, so 10 mV gives 100 µA through the meter. Anything that looks like an input voltage gives a reading. With the input **shorted**, the op-amp's offset voltage V_OS is the only "signal". With the input **open**, the bias current I_B also flows through the 10 MΩ input resistor and adds `I_B × 10 MΩ`. The 1 % zero spec means the sum must stay below 100 µV. A 2 mV / 200 pA part (LF411-class) reads **20 %** of full scale shorted and **40 %** open. A precision CMOS part with 50 µV / 1 pA (AD8603-class) reads **0.50 %** and **0.60 %**. But leakage-type bias currents double every 10 °C: at 85 °C the same part has 50 pA and reads **5.5 %** open. The budget must list every term, at the worst temperature.

* **2. Step-by-Step Calculation:**
1. Full scale: 10 mV across R4 = 100 Ω → 100 µA. So 1 % of full scale = 100 µV input-referred = 1 µA of meter current.
2. Shorted input: error = V_OS/R4. LF411-class: `2 mV/100 Ω = 20 µA` → **20.02 %** (simulated). OPA336-class 125 µV → **1.25 %**. AD8603-class 50 µV → **0.50 %**.
3. Open input: error = `(V_OS + I_B × 10 MΩ)/100 Ω`. LF411-class: `2 mV + 200 pA × 10 MΩ = 4 mV` → **40.02 %**.
4. OPA336-class: `125 µV + 10 pA × 10 MΩ = 225 µV` → **2.25 %**. AD8603-class at 25 °C: `50 µV + 10 µV = 60 µV` → **0.60 %**.
5. AD8603-class at 85 °C (I_B = 50 pA max): `50 µV + 500 µV = 550 µV` → **5.50 %**. With I_B doubling every 10 °C, the part meets 1 % only up to about 50 °C.
6. The 10 mV step reads 100 µA plus the same offset error (120 µA for the LF411-class part), which shows that this is a pure zero error, not a gain error.

* **3. Tricky Points Top Companies Ask:**
- **Zero error vs scale error:** a meter that reads 5 % high at full scale is annoying; one that reads 0.5 mV with nothing connected is useless. Specify them separately.
- **Use the max column, not typical:** the budget is built from guaranteed worst-case values. "Typical" I_B can be 100 times lower than "max" because the maker doesn't want to test it.
- **CMOS "bias current" is leakage:** it is tiny at 25 °C but grows exponentially. Always look at the high-temperature value.
- **Single 1.8 V supply** rules out most classic parts: the input and output must work down to 0 V (rail-to-rail input and output).
- **Sense-resistor ground:** route the input common directly to the bottom of R4 (Kelvin). A shared ground return adds its own I·R error (Q5.3).
- **As a current meter:** 1 % of 10 mV across 10 MΩ is 10 pA, so this instrument can resolve picoamps if its own leakages are smaller.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Zero error = V_OS + I_B × R_source; budget each at half the limit, at the hottest temperature.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_1.svg)
KiCad source: `schematics/kicad/q5_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: meter current with the input shorted, open and at 10 mV, for four op-amps](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_1.png)

**Key points (from the simulation):**

- Input shorted: **20.02 %** (2 mV part), **1.25 %**, **0.50 %**, **0.50 %** of full scale.
- Input open (10 MΩ): **40.02 %**, **2.25 %**, **0.60 %** at 25 °C, and **5.50 %** for the good part at 85 °C.
- Only the AD8603-class part at room temperature stays under the 1 µA (1 %) line in both states.
- The meter settles in about 30 ms (time constant R5·C1 × 111 ≈ 11 ms).

## Question 2: A BMS measures pack current with a 1 mΩ shunt and a gain-50 amplifier into a 5 V ADC (100 A full scale). Why is the reading useless at 100 mA when the op-amp offset is 150 µV, and what sets the usable dynamic range?

* **Source & Skill Tag:** [1] §5.1.1 Precision versus dynamic range; §5.1.2 Error budget | Power Electronics & BMS
* **1. Direct Answer:**
Gain and full scale set the **top** of the range; offset sets the **bottom**. The amplifier can't tell the op-amp's 150 µV offset from 150 µV across the shunt, so it reads a phantom **150 mA** at every current. At 100 mA the reading is **150 %** wrong; it only gets inside 1 % above **15 A**. That is a usable range of only about 7:1 for 1 % accuracy, even though the hardware covers 100 A. A zero-drift (auto-zero) op-amp with 10 µV offset reads 10 % wrong at 100 mA and reaches 1 % at **1 A**. For coulomb counting, where sleep currents of tens of milliamps flow for weeks, the offset error integrates into a large state-of-charge error. Fixes: a zero-drift amplifier, a larger shunt where losses allow, and a zero-current offset calibration (repeated, because offset drifts with temperature).

* **2. Step-by-Step Calculation:**
1. Full scale: `5 V/(50 × 1 mΩ) = 100 A`.
2. Offset as current: `I_err = V_OS/R_sh = 150 µV/1 mΩ = 150 mA` (10 µV → 10 mA).
3. Relative error: `I_err/I`. At 100 mA: `150/100 = 150 %` (simulated **150 %**); with 10 µV: **10 %**.
4. 1 % point: `I = I_err/0.01` → **15 A** for 150 µV, **1 A** for 10 µV.
5. At 50 A: 0.30 % (150 µV) and 0.015 % (10 µV); the last point is 0.005 % lower than V_OS alone predicts because the loop gain of 2 × 10⁴ adds a small gain error.
6. Coulomb counting example: a 150 mA offset in a pack resting at 20 mA for 30 days accumulates `0.15 A × 720 h = 108 Ah` of false charge.

* **3. Tricky Points Top Companies Ask:**
- **Dynamic range ≠ precision:** a 16-bit ADC gives 65 536 codes, but the analog front-end offset decides where the useful range starts.
- **Calibrate zero, then watch the drift:** a one-point zero calibration removes the 150 µV, but 1 µV/°C over 60 °C brings back 60 µV.
- **Shunt value trade-off:** a 2 mΩ shunt halves the offset error but doubles the loss (2 W at 30 A) and the self-heating error (Q5.8).
- **Bidirectional sensing** (charge and discharge) needs a mid-scale reference; then the offset of the reference buffer joins the budget.
- **Common-mode:** a high-side shunt sits at pack voltage, so a current-sense amplifier with high common-mode rejection is used instead of a plain op-amp (§5.14).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain sets the ceiling, offset sets the floor.**" Usable range for 1 % ≈ full scale / (100 × V_OS/R_sh).

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_2.svg)
KiCad source: `schematics/kicad/q5_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: reading error vs battery current for 150 µV and 10 µV offset](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_2.png)

**Key points (from the simulation):**

- 150 µV offset: **1500 %** error at 10 mA, **150 %** at 100 mA, under 1 % only above **15 A**.
- 10 µV zero-drift: **10 %** at 100 mA, **1 %** at **1 A**, **0.015 %** at 50 A.
- Every simulated point lies on the `V_OS/(I·R_sh)` line: the error is an offset, not a gain error.

## Question 3: A ×100 amplifier reads a 5 mV sensor correctly on the bench, but the reading drops by 40 % every time a 200 mA relay on the same board switches on. What is happening, and how should the board be laid out?

* **Source & Skill Tag:** [1] §5.2.2 The solution: precision RRIO current source (routing the input common to the sense resistor); §5.1.2 Error budget | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The amplifier measures the sensor voltage relative to the bottom of its gain resistor R_g. If R_g returns to a ground trace that also carries the relay current, the trace resistance turns that current into a voltage in series with the signal. A 10 mΩ trace with 200 mA gives **2.000 mV**, which is 40 % of the 5 mV signal, and the ×100 gain makes it a **198 mV** output error (0.302 V instead of 0.500 V). The fix is in the layout: return R_g and the sensor reference to the same point (a **Kelvin** or **star** connection), and route high-current returns separately so their current never flows through the measurement reference. With R_g at the sensor's own reference, the output stays at **0.5000 V** with the relay on or off.

* **2. Step-by-Step Calculation:**
1. Ground shift: `ΔV = I_load × R_trace = 0.2 A × 10 mΩ = 2 mV` (simulated 2.000 mV).
2. Copper check: 1 oz copper is about 0.5 mΩ per square; a 0.5 mm × 10 mm trace is 20 squares = **10 mΩ**.
3. Output with R_g lifted by ΔV: `Vout = 100·V_in − 99·ΔV = 0.5 − 0.198 = 0.302 V` (simulated **0.302 V**).
4. Error: 198 mV out of 500 mV = **40 %** of the reading.
5. Kelvin return: no load current flows in the path from R_g to the sensor reference, so ΔV ≈ 0 and Vout = **0.5000 V**.

* **3. Tricky Points Top Companies Ask:**
- **"Ground" is a conductor with resistance and inductance.** Every millivolt matters when the signal is millivolts.
- **It looks like noise, not offset:** with a PWM or switching load the error is a square wave at the load frequency, and averaging doesn't remove it.
- **Differential input:** an instrumentation amplifier measuring between the sensor's two wires rejects the ground shift as common-mode (§5.15).
- **Ground planes help but don't cure it:** a solid plane lowers R by 10–100×, but the load current still spreads under the analog section. Place analog parts away from high-current return paths.
- **Bench vs product:** on the bench the relay coil was powered from a separate supply, so the bug only appears on the real board.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Measure where the signal is referenced, not where the current returns.**" Kelvin-connect every precision reference.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_3.svg)
KiCad source: `schematics/kicad/q5_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: amplifier output with R_g on the shared ground vs on the sensor reference while a relay switches](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_3.png)

**Key points (from the simulation):**

- The 200 mA relay current lifts the shared ground by **2.000 mV**.
- Shared return: output falls from 0.500 V to **0.302 V** (error **198 mV**, 40 %) every time the relay is on.
- Kelvin/star return: **0.5000 V** whether the relay is on or off.

## Question 4: A 10 MΩ input meter is used to measure a 1 nA current. With 1N4148 diodes as input protection it reads 3.3 mV instead of 10 mV. Why, and what should be used instead?

* **Source & Skill Tag:** [1] §5.2.2 Input protection network (Figure 5.2, diode current at low voltage); §5.3A Unspecified parameters | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Protection diodes are in parallel with the input. Their datasheets give leakage at high reverse voltage, but say nothing about the current at a few millivolts, which is what matters here. Measured, a 1N4148 near 0 V behaves like a **10 MΩ resistor**. Two of them back to back give 5 MΩ in parallel with the 10 MΩ input, so the input resistance is 3.3 MΩ and a 1 nA source reads **3.33 mV (67 % low)**. A low-leakage clamp fixes it: diode-connected JFETs (gate as anode, drain and source joined as cathode) or the base–collector junction of a small transistor look like about **10 GΩ**, and the reading is **9.98 mV**. The 10 kΩ series resistor in front of the clamp limits fault current (**4.9 mA** for ±50 V) and adds no error because no current flows in it during normal measurement.

* **2. Step-by-Step Calculation:**
1. Source: 1 nA into 10 MΩ → 10 mV (simulated **10.00 mV**).
2. 1N4148 pair: `10 MΩ ∥ 10 MΩ ∥ 10 MΩ = 3.33 MΩ` → `1 nA × 3.33 MΩ = 3.33 mV` (simulated **3.33 mV**).
3. JFET pair: `10 MΩ ∥ 5 GΩ = 9.98 MΩ` → **9.98 mV** (0.2 % low).
4. Fault: ±50 V through 10 kΩ into a 0.6 V clamp: `(50 − 0.6)/10 kΩ = 4.9 mA` (simulated **4.94 mA**); the op-amp input stays at **±0.60 V**.
5. Error budget limit: for 1 % at 10 mV the clamp must draw < 10 pA at 10 mV, i.e. look like > 1 GΩ.

* **3. Tricky Points Top Companies Ask:**
- **Unspecified parameters:** "diode current at 5 mV" isn't on any datasheet. Either measure a sample (a pragmatic approach) or choose a part where a specified parameter guarantees it.
- **Schottky diodes are worse:** they leak far more (µA at room temperature), which is useless here.
- **Temperature:** junction leakage roughly doubles every 10 °C, so measure at the hot end.
- **Clamp to the rails or to ground?** Clamping to a rail puts the reverse leakage of the off diode (biased by the rail voltage) into the input, and it can inject fault current into the rail (see Q1.42).
- **Light sensitivity:** glass-package diodes are photodiodes. A reading that changes when the bench lamp is switched on is a classic lab clue.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every part on a high-impedance node is part of the input resistance.**" At 10 MΩ, a 1N4148 isn't an open circuit.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_4.svg)
KiCad source: `schematics/kicad/q5_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 nA reading with no clamp, 1N4148 clamp and JFET clamp; ±50 V fault response](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_4.png)

**Key points (from the simulation):**

- No clamp: **10.00 mV**; 1N4148-type pair: **3.33 mV** (67 % low); JFET pair: **9.98 mV**.
- During a ±50 V fault the op-amp input is held at **+0.60 V / −0.60 V** and the clamp carries **4.9 mA**.
- The reading settles with the 10 MΩ × 20 pF input time constant (about 0.2 ms).

## Question 5: A gain-of-10 stage uses 1 % resistors. Your colleague quotes ±1.8 % worst-case gain error and wants 0.1 % parts everywhere. What spread will production actually show, and what's the smarter fix?

* **Source & Skill Tag:** [1] §5.1.2 Error budget (worst-case vs pragmatic camps); §5.3 Unspecified parameters; §5.6.1 Gain-setting resistors | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Worst case assumes every resistor sits at the edge of its tolerance in the worst direction at once. For `G = 1 + R2/R1` that's R2 +1 % and R1 −1 %, giving **±1.82 %**. Real parts are spread across the band, so production follows a distribution: 80 simulated boards with uniformly distributed 1 % parts gave **σ = 0.74 %** and a spread of **−1.61 % to +1.59 %**. Worst-case design guarantees every board; statistical design predicts the yield. The smart fix is to recognise that gain depends only on the **ratio**: a matched resistor network (0.05 % ratio tolerance, tracking tempco) gives **σ = 0.033 %**, better than two loose 0.1 % parts and usually cheaper than trimming.

* **2. Step-by-Step Calculation:**
1. Nominal: `G = 1 + 9k/1k = 10`.
2. Worst case: `1 + 9 × 1.01/0.99 = 10.182` → **+1.82 %** (and −1.82 % the other way).
3. Statistical: `ΔG/G ≈ 0.9 × (δR2 − δR1)`. For a uniform ±1 % distribution σ = 1 %/√3 = 0.577 %; the difference has σ = 0.816 %; × 0.9 = **0.73 %** (simulated 0.74 %).
4. 3σ ≈ 2.2 % in theory, but with uniform distributions the extremes are rare: the 80 boards stayed within ±1.61 %.
5. Matched network, 0.05 % ratio: σ ≈ 0.9 × 0.05 % × √(2/3) = **0.037 %** (simulated **0.033 %**, worst board 0.076 %).

* **3. Tricky Points Top Companies Ask:**
- **Which camp?** Worst-case for safety-critical or untested products; statistical (with end-of-line test) for volume products. Know both numbers.
- **Distributions aren't Gaussian:** makers often sell the tight parts separately, so a "1 %" reel can have a hole in the middle and pile up near ±1 %. That makes the real spread closer to worst case.
- **Ratio, not value:** gain, CMRR and dividers depend on ratios. Networks on one substrate match to 0.01–0.05 % and track to 1–5 ppm/°C.
- **Temperature and ageing** are usually larger than the initial tolerance for cheap thick-film parts (100 ppm/°C × 50 °C = 0.5 %).
- **Calibrate in software** when an ADC follows: a one-point gain calibration removes the initial error, leaving only drift.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Worst case adds tolerances; production adds them in quadrature.**" Use a matched ratio where only the ratio matters.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_5.svg)
KiCad source: `schematics/kicad/q5_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain-error histogram of 80 boards with 1 % resistors and 80 with a 0.05 % matched network](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_5.png)

**Key points (from the simulation):**

- 1 % parts: σ = **0.74 %**, spread **−1.61 … +1.59 %**, inside the **±1.82 %** worst-case lines.
- 0.05 % matched network: σ = **0.033 %**, largest error 0.076 % (worst case 0.09 %).
- The mean gain error is close to zero (−0.007 %): tolerance gives spread, not bias.

## Topic reference — T5.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.1.1 | Precision versus dynamic range | 292–293 | Q5.2 |
| §5.1.2 | Error budget | 293 | Q5.1, Q5.2, Q5.3, Q5.5 |
| §5.2 | An example: the millivoltmeter, revisited | 293–295 | Q5.1, Q5.3, Q5.4 |
| §5.3 | The lessons: error budget, unspecified parameters | 295–297 | Q5.4, Q5.5 |
| §5.4 | Another example: precision amplifier with null offset | 297–298 | background |
| §5.5 | A precision-design error budget | 298–299 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.2 Component Errors: Resistors, Capacitors, Switches

## Question 6: A null-and-hold amplifier stores its correction voltage (up to 5 V) on a 2.2 µF capacitor. Which capacitor type should it be, and how fast will the stored voltage droop?

* **Source & Skill Tag:** [1] §5.6.2A The holding capacitor: leakage (and the current budget of §5.5.1) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Droop is simply `dV/dt = I_leak/C`. The leakage current has two parts: the capacitor's own insulation resistance (`V/R_ins`), and everything else on the node (switch off-leakage, board leakage, the buffer's bias current). Film capacitors specify insulation as a time constant in MΩ·µF; ceramics are far worse. Simulated with 5 V held on 2.2 µF and 15 pA of stray current: polypropylene (100 000 MΩ·µF) droops **3.4 mV/min**, polyester (25 000 MΩ·µF) **12.4 mV/min**, and an X7R ceramic (500 Ω·F) loses **0.57 V in the first minute** (4.43 V left). Choose polypropylene (or polystyrene, or Teflon), make C large enough that the stray currents don't matter, and if the droop budget is tighter still, add a leakage-cancelling current proportional to the held voltage.

* **2. Step-by-Step Calculation:**
1. Insulation resistance: `R_ins = (MΩ·µF)/C`. Polypropylene: `10¹¹ Ω·µF/2.2 µF = 45 GΩ`; polyester 11 GΩ; X7R `500 Ω·F/2.2 µF = 227 MΩ`.
2. Leakage at 5 V: polypropylene `5/45 G = 110 pA`, plus 15 pA of stray current = 125 pA.
3. Droop: `125 pA/2.2 µF = 57 µV/s = 3.4 mV/min` (simulated **3.41 mV/min**).
4. Polyester: `(5/11.4 G + 15 pA)/2.2 µF = 206 µV/s = 12.4 mV/min` (simulated **12.39 mV/min**).
5. X7R: τ = 500 s, so after 60 s `5 × e^(−60/500) = 4.43 V` (simulated **4.43 V**, −566 mV in the first minute).
6. Switch alone: a relay with 10¹² Ω off resistance at 5 V adds 5 pA → 2.3 µV/s; a 1 nA MOSFET channel leakage would add 0.45 mV/s.

* **3. Tricky Points Top Companies Ask:**
- **Bigger C helps every current-type error:** droop from switch leakage, bias current and board leakage all scale as 1/C; only the dielectric's own leakage (a time constant) doesn't.
- **Leakage cancellation:** because the capacitor's leakage is proportional to its voltage, a resistor from an inverted copy of the held voltage can supply the same current. In practice this removes about 90 %.
- **Specs are at 25 °C:** film insulation resistance falls by roughly 10× from 25 °C to 85 °C.
- **Humidity and flux** on the PCB can exceed the capacitor leakage (see Q5.9 for guarding).
- **Sample-and-hold ICs** quote "droop rate" in µV/µs with their recommended capacitor; it's the same `I/C` arithmetic.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Droop = picoamps over microfarads.**" 1 pA on 1 µF is 1 µV/s; choose film, never X7R, for holding.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_6.svg)
KiCad source: `schematics/kicad/q5_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2.2 µF hold-capacitor droop for polypropylene, polyester and X7R](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_6.png)

**Key points (from the simulation):**

- Polypropylene: **3.4 mV/min**; polyester: **12.4 mV/min** (both nearly linear over one minute).
- X7R ceramic: exponential decay with τ = 500 s, **4.43 V** after one minute.
- The 15 pA of stray current alone accounts for 0.4 mV/min of the polypropylene droop.

## Question 7: A sample-and-hold capacitor was at 10 V for a minute, then shorted for 0.1 s to reset it. After the short is removed, the "zero" reading creeps up to tens of millivolts. Is the ADC broken?

* **Source & Skill Tag:** [1] §5.6.2B Dielectric absorption (Figure 5.4) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
No; the capacitor has a **memory**. Dielectric absorption (DA, also called soakage) is charge that slowly moves into the dielectric while the capacitor sits at a voltage. A short reset removes the charge on the plates, but the absorbed charge comes back out over seconds to minutes, and the voltage reappears. It's modelled as small capacitors behind large resistors in parallel with the main capacitor. With the capacitor soaked at 10 V and shorted for 0.1 s, the simulated recovery after 80 s is **1.95 mV** for polypropylene (DA ≈ 0.02 %), **29.1 mV** for polyester (0.3 %) and **237 mV** for X7R ceramic (2.5 %). Fixes: a low-DA dielectric (polypropylene, polystyrene, Teflon, C0G), a longer reset, or a digital correction of the known recovery.

* **2. Step-by-Step Calculation:**
1. DA model used: Ca = 0.6·DA·C with τ = 2 s, Cb = 0.5·DA·C with τ = 30 s, in parallel with C = 1 µF.
2. After 60 s at 10 V both branches are charged to about 10 V (the 30 s branch to 87 %).
3. A 0.1 s short empties C but barely touches the slow branches.
4. On release the branch charge is shared with C: `V ≈ (Ca·V_a + Cb·V_b)/(C + Ca + Cb)`.
5. Polyester, DA = 0.3 %: `(1.8 nF × 10 + 1.5 nF × 8.7)/1 µF ≈ 31 mV`, minus the charge lost during the short → simulated **29.1 mV**.
6. X7R: **237 mV**; polypropylene: **1.95 mV**. At 12 bits on a 10 V range (2.4 mV per LSB), polyester shows up as 12 LSB and X7R as 100 LSB.

* **3. Tricky Points Top Companies Ask:**
- **DA isn't leakage:** the recovered voltage is bounded (a fraction of the soak voltage) and comes from the dielectric, not from a current flowing in from outside.
- **Integrators and peak detectors** suffer too: a dual-slope ADC's integrating capacitor with high DA gives non-linearity.
- **Safety:** high-voltage capacitors that were "discharged" can rebuild a dangerous voltage. They're shipped with shorting wires for this reason.
- **The longer the soak, the bigger the memory:** a capacitor held at voltage for a day recovers more than one held for a minute.
- **Electrolytics** have DA of several percent; never use them for holding analog values.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A shorted capacitor isn't empty; it remembers.**" Recovered voltage ≈ DA × soak voltage.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_7.svg)
KiCad source: `schematics/kicad/q5_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: voltage recovery after a 0.1 s short for polypropylene, polyester and X7R](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_7.png)

**Key points (from the simulation):**

- Recovery 80 s after the short: polypropylene **1.95 mV**, polyester **29.1 mV**, X7R **237 mV**.
- Most of the recovery happens in the first 5 s (the fast branch); the slow branch keeps creeping up for a minute.
- The ratio between dielectrics (about 1 : 15 : 120) follows their DA values.

## Question 8: A 48 V battery pack measures discharge current with a 2 mΩ shunt. At 30 A the reading drifts upward by 1.5 % over a minute with a thick-film chip shunt, and by 20 % with a copper PCB trace used as the shunt. Explain and fix.

* **Source & Skill Tag:** [1] §5.6 Component errors (tempco, load-cycling specifications); §5.6.1 Gain-setting resistors | Power Electronics & BMS
* **1. Direct Answer:**
The shunt heats itself. At 30 A a 2 mΩ shunt dissipates `I²R = 1.8 W`; with a thermal resistance of 20 K/W to the board it warms by **36 K** within about half a minute. Its resistance then changes by `TCR × ΔT`, and the amplifier reads that as more current. A metal-element shunt with 50 ppm/K gives **0.18 %**, a thick-film chip shunt with 400 ppm/K gives **1.48 %**, and copper (3900 ppm/K) gives **20.3 %**. Copper is even worse than `TCR × 36 K = 14 %` because the higher resistance dissipates more power and heats further. Fixes: a low-TCR metal-alloy (manganin-type) shunt, a lower thermal resistance (copper pour, more vias), a lower shunt value with a better amplifier (Q5.2), or temperature compensation from a sensor next to the shunt.

* **2. Step-by-Step Calculation:**
1. Power: `30² × 0.002 = 1.8 W`.
2. Temperature rise: `1.8 W × 20 K/W = 36 K` (simulated **36.1 K**). Time constant: `C_th × R_th = 0.5 J/K × 20 K/W = 10 s`.
3. Metal element: `50 ppm/K × 36 K = 0.18 %` (simulated **0.181 %**).
4. Thick film: `400 ppm/K × 36 K = 1.44 %`; the extra power from the higher R brings it to **1.48 %**.
5. Copper trace: first pass `3900 ppm/K × 36 K = 14 %`; with 14 % more power the rise becomes ~41 K and so on. Converged: **20.3 %**.
6. Reading = `V_shunt/2 mΩ` (the firmware assumes the cold value), so the error is the full ΔR/R.

* **3. Tricky Points Top Companies Ask:**
- **Self-heating is a gain error, not an offset:** it grows with I², so a calibration at 1 A won't see it.
- **Thermal EMF:** a hot shunt with copper terminations generates thermocouple voltages (µV per K of difference between the two ends). Symmetrical layout cancels them.
- **Kelvin connection** to the shunt's sense pads matters as much as the TCR: solder resistance can add 0.1–0.5 mΩ (Q1.2).
- **Load cycling and soldering** permanently shift resistance (0.25 % for metal film), so budget for them as well.
- **Copper-trace sensing** is used for cost, but only with temperature compensation (copper's TCR is predictable, about 0.39 %/K).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**I²R heats it, TCR × ΔT mis-reads it.**" 1.8 W × 20 K/W × 400 ppm/K ≈ 1.5 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_8.svg)
KiCad source: `schematics/kicad/q5_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: electro-thermal model of a 2 mΩ shunt at 30 A, temperature and reading error for three TCRs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_8.png)

**Key points (from the simulation):**

- Shunt temperature rises **36 K** with a 10 s thermal time constant after 30 A is applied.
- Final reading errors: **0.181 %** (50 ppm/K), **1.48 %** (400 ppm/K), **20.3 %** (copper, 3900 ppm/K).
- The error grows with the temperature, so the reading drifts up over the first 30–40 s after a load step.

## Question 9: A hold capacitor node runs 1 mm from a +15 V trace. The board's surface leakage is about 100 GΩ. How fast does the held voltage drift, and how does a guard ring fix it?

* **Source & Skill Tag:** [1] §5.5.1 Error budget (printed-circuit-board leakage term); §5.6.2 The holding capacitor | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
100 GΩ looks like an open circuit, but with 13 V across it, it passes **129 pA**. Into a 10 nF hold capacitor that's a drift of **+12.9 mV/s**; the node rises from 2.0 V to 3.24 V in 100 s. A **guard ring** is a copper ring around the sensitive node, driven by a buffer at the node's own voltage. The leakage from the +15 V trace now lands on the guard (which the buffer supplies), and the leakage path from the guard to the node has almost no voltage across it, only the buffer's offset (1 mV). The drift falls to **1.0 µV/s (10 fA)**, more than four orders of magnitude better. Also: keep high-voltage traces away, remove the solder mask under the guard, clean off flux, and use a PTFE stand-off for the most critical nodes.

* **2. Step-by-Step Calculation:**
1. Unguarded: `I = (15 − 2)/100 GΩ = 130 pA` → `dV/dt = 130 pA/10 nF = 13 mV/s` (simulated **12.94 mV/s**, slowing slightly as the node rises).
2. Guarded: voltage across the guard-to-node gap = V_OS = 1 mV → `I = 1 mV/100 GΩ = 10 fA` → **1.0 µV/s** (simulated **1.000 µV/s**).
3. Improvement: `13 V/1 mV = 13 000×`.
4. The buffer now supplies the 130 pA from the +15 V trace to the guard, which is trivial for an op-amp output.

* **3. Tricky Points Top Companies Ask:**
- **Guard on both layers and around the pin:** surface leakage flows on every layer; also guard the op-amp input pin (some packages leave an unused pin next to the input for this).
- **Drive the guard from a low impedance** at the same potential: the buffer output, or the inverting input of an inverting amplifier (which is at ground).
- **Humidity and flux residue** can drop the board resistance from 10¹³ Ω to 10⁹ Ω; washing and conformal coating are part of the design.
- **Guards also reduce capacitance** seen by the node (bootstrapping), which speeds up high-impedance sensors.
- **Cable guards:** triaxial cables carry the guard down to the sensor in electrometer work.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**You can't make leakage zero, but you can make the voltage across it zero.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_9.svg)
KiCad source: `schematics/kicad/q5_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: hold-node drift with 100 GΩ leakage to +15 V, unguarded and with a driven guard](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_9.png)

**Key points (from the simulation):**

- No guard: **+12.9 mV/s** (129 pA); the node reaches **3.24 V** after 100 s.
- Driven guard: **+1.0 µV/s** (10 fA); the node moves only **100 µV** in 100 s.
- The only remaining driving voltage is the buffer's 1 mV offset across the guard gap.

## Question 10: An analog switch that samples onto a hold capacitor has 0.33 pF of gate-to-channel capacitance and a 15 V gate swing. What step ("pedestal") appears when it opens, for 100 pF, 1 nF and 10 nF hold capacitors?

* **Source & Skill Tag:** [1] §5.6.3 Nulling switch (charge transfer ΔQ = C_coup·ΔV_control) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
When the gate swings, the coupling capacitance transfers a charge `ΔQ = C_coup × ΔV_gate` to the channel. When the switch opens, that charge ends up on the hold capacitor, giving a step `ΔV = −ΔQ/C_H`. It doesn't depend on how fast the gate moves, only on the swing. Here `0.33 pF × 15 V = 5 pC`, so the simulation shows **−49.8 mV** on 100 pF, **−5.0 mV** on 1 nF and **−0.50 mV** on 10 nF. Ways to reduce it: a larger hold capacitor (at the cost of acquisition time), a smaller gate swing, switches with low charge injection (or a dummy switch that cancels it), a relay (0.2 pF coil-to-contact × 12 V → about 1 µV on 2.2 µF), or a differential hold where both sides get the same pedestal.

* **2. Step-by-Step Calculation:**
1. Charge: `ΔQ = 0.33 pF × 15 V = 5 pC`.
2. 100 pF: `ΔV = 5 pC/(100 pF + 0.33 pF) = 49.8 mV` (simulated **−49.82 mV**).
3. 1 nF: **5.0 mV** (simulated −4.997 mV). 10 nF: **0.50 mV** (simulated −0.501 mV).
4. Acquisition trade-off: with R_on = 100 Ω, settling to 12 bits takes about `9 × R_on × C_H`: 90 ns for 100 pF, 9 µs for 10 nF.
5. Relay alternative: `0.2 pF × 12 V = 2.4 pC` on 2.2 µF → about 1.1 µV.

* **3. Tricky Points Top Companies Ask:**
- **The pedestal is repeatable,** so it often appears as a constant offset that calibration can remove; its variation with signal level (the channel charge depends on V_in) is what hurts linearity.
- **Datasheets list Q_inj** (pC) versus source voltage; check it at your signal range.
- **Dummy switch:** a half-size switch driven in anti-phase absorbs the injected charge (used in sample-and-hold ICs).
- **Turn-on also injects** charge, but the source then re-charges the capacitor, so only the turn-off charge remains.
- **Probe effect:** a 10 pF scope probe on a 100 pF hold node changes the pedestal by 10 %; measure through a buffer.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Pedestal = C_coupling × gate swing / C_hold.**" Picocoulombs on nanofarads give millivolts.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_10.svg)
KiCad source: `schematics/kicad/q5_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: hold-node step when the switch opens, for 100 pF, 1 nF and 10 nF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_10.png)

**Key points (from the simulation):**

- Pedestal at switch opening: **−49.8 mV** (100 pF), **−5.0 mV** (1 nF), **−0.50 mV** (10 nF).
- The step is instantaneous and then constant: it's a charge, not a leakage.
- Pedestal × C_H = 5 pC in every case, which confirms `ΔQ = C·ΔV_gate`.

## Topic reference — T5.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.5.1 | Error budget (current errors through the holding capacitor) | 299 | Q5.6, Q5.9 |
| §5.6 | Component errors (tolerance, tempco, cycling) | 299–300 | Q5.8 |
| §5.6.1 | Gain-setting resistors | 300 | Q5.8 |
| §5.6.2 | The holding capacitor (leakage, dielectric absorption) | 300–301 | Q5.6, Q5.7, Q5.9 |
| §5.6.3 | Nulling switch | 300–301 | Q5.10 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.3 Amplifier Input Errors: Z_in, I_B, V_OS, CMRR, PSRR

## Question 11: An inverting amplifier has R_in = 10 kΩ and R_f = 1 MΩ and uses a bipolar op-amp with 50 nA bias current. What output offset appears with the input grounded, and how does a resistor on the + input help?

* **Source & Skill Tag:** [1] §5.7.2 Input bias current; §5.7.3A Voltage offset, inverting | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The bias current into the inverting input has to come from somewhere; with the input grounded, it comes through R_f from the output. The output therefore sits at `I_B− × R_f = 45 nA × 1 MΩ = +45 mV`, an error equal to 4.5 % of a 1 V signal. If you put a resistor equal to `R_in ∥ R_f` (9.9 kΩ) in series with the + input, the + input's bias current makes the same voltage there, and the two errors cancel. Only the **difference** of the bias currents (the offset current I_OS, 10 nA here) remains: **−10.0 mV**. A CMOS or JFET op-amp (1 pA) makes the problem disappear (**0.001 mV**), but then V_OS usually becomes the larger error. With 10 mV in, the outputs are −0.9550 V, −1.0100 V and −1.0000 V.

* **2. Step-by-Step Calculation:**
1. + input grounded: `V_out = I_B− × R_f = 45 nA × 1 MΩ = +45.0 mV` (simulated **+45.000 mV**).
2. Compensation resistor: `R_c = R_in ∥ R_f = 10k ∥ 1M = 9.9 kΩ`.
3. With R_c: `V_out = R_f(I_B− − I_B+) = 1 MΩ × (45 − 55) nA = −10.0 mV` (simulated **−9.995 mV**).
4. CMOS (1 pA): `1 pA × 1 MΩ = 1 µV` (simulated **0.0010 mV**).
5. With a 10 mV input the ideal output is −1.000 V: the three cases give **−0.9550**, **−1.0100** and **−1.0000 V**.

* **3. Tricky Points Top Companies Ask:**
- **R_c only helps if I_OS ≪ I_B:** true for simple bipolar inputs; with bias-cancelled or FET op-amps, I_OS is as large as I_B and R_c only adds noise and resistance.
- **Bypass R_c** with a capacitor, or its thermal noise and pickup are amplified by the noise gain.
- **Bias current sign:** NPN inputs pull current in, PNP push it out, and bias-cancelled parts can do either. The offset can have either sign.
- **Make R_f smaller:** 100 kΩ instead of 1 MΩ cuts this error by 10×, at the cost of a lower input resistance (R_in falls with it for the same gain).
- **A path to ground for I_B** is mandatory: an AC-coupled non-inverting input with no DC return drifts to a rail.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Match the resistances seen by the two inputs, and I_B becomes I_OS.**" Or pick a FET input.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_11.svg)
KiCad source: `schematics/kicad/q5_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output offset of a 10 k/1 M inverting amplifier with and without bias-current compensation](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_11.png)

**Key points (from the simulation):**

- Input grounded: **+45.0 mV** (no R_c), **−10.0 mV** (R_c = 9.9 kΩ), **0.001 mV** (CMOS).
- With 10 mV in: **−0.9550 V**, **−1.0100 V**, **−1.0000 V** (ideal −1 V).
- The offset is a fixed shift, so it appears identically with and without signal.

## Question 12: On the bench, a ×1000 amplifier reads 1.000 V with its input grounded. A colleague suggests changing it to an inverting stage to "fix the offset". Will that help? What does?

* **Source & Skill Tag:** [1] §5.7.3 Voltage offset (A. inverting, B. non-inverting) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
No. The op-amp's offset voltage V_OS sits at its input and is amplified by the **noise gain** `1 + R_f/R_g`, not by the signal gain. Both the non-inverting ×1001 stage and the inverting −1000 stage have a noise gain of 1001, so a 1 mV offset gives **1.000 V** and **1.001 V** at the output. The 1 kHz signal still swings ±1 V, but around a 1 V DC level, which eats half the output range. Fixes: a lower-offset op-amp (zero-drift, Q5.31–Q5.35), an offset trim, or, if DC isn't needed, a **capacitor in series with R_g**. That makes the DC noise gain 1 while keeping the AC gain at 1000: the DC output falls to **−0.5 mV** (the offset × 1 plus a slowly settling coupling capacitor), and the signal amplitude stays **1.000 V**.

* **2. Step-by-Step Calculation:**
1. Noise gain: `1 + R_f/R_g = 1 + 999k/1k = 1000` (non-inverting); `1 + 1M/1k = 1001` (inverting).
2. Output offset: `V_OS × noise gain = 1 mV × 1000 = 1.000 V` (simulated **1.0000 V**) and **1.0010 V** (inverting).
3. Coupling capacitor: 100 µF with R_g = 1 kΩ → corner `1/(2π × 1k × 100 µF) = 1.6 Hz`. At 1 kHz the gain is still 1000.
4. At DC the capacitor is open: gain 1 → output offset ≈ V_OS = 1 mV (simulated −0.5 mV while still settling).
5. Signal: 1 mV peak × 1000 = **1.000 V** peak in all three cases.

* **3. Tricky Points Top Companies Ask:**
- **Noise gain vs signal gain:** an inverting amplifier of gain −1 still has noise gain 2; a summing amplifier with N inputs has noise gain 1 + R_f/(R1∥R2∥…).
- **Offset drift matters more than offset:** a 1 mV offset can be trimmed; 10 µV/°C over 50 °C is 0.5 V at the output of this stage.
- **Trimming** with the op-amp's null pins changes the drift (about 3.3 µV/°C per mV trimmed for bipolar parts), so trim only small offsets.
- **Split the gain:** two ×32 stages, each AC- or DC-corrected, give less output offset than one ×1000.
- **Lab check:** short the input at the connector, read the DC output, divide by the noise gain. That gives V_OS directly.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Offset sees the noise gain, not the signal gain.**" Inverting doesn't help; a capacitor in series with R_g does (if you don't need DC).

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_12.svg)
KiCad source: `schematics/kicad/q5_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 mV, 1 kHz signal at gain 1000 with V_OS = 1 mV for non-inverting, inverting and AC-coupled R_g](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_12.png)

**Key points (from the simulation):**

- Non-inverting ×1000: DC level **1.000 V**; inverting −1000: **1.001 V**; both swing ±1 V around it.
- R_g AC-coupled with 100 µF: DC level **−0.5 mV**, signal amplitude unchanged at **1.000 V**.
- With 2.5 V of headroom, the 1 V offset already uses 40 % of the swing.

## Question 13: A gain-100 sensor amplifier is powered straight from a buck converter's 5 V output, which has 100 mV of ripple at 100 kHz. The op-amp's PSRR is 100 dB. Why does the output show 100 mV of ripple, and how do you fix it?

* **Source & Skill Tag:** [1] §5.7.5 Power-supply rejection | Power Electronics & BMS
* **1. Direct Answer:**
PSRR is specified at DC (or low frequency). It falls at 20 dB/decade above a corner of typically 10–1000 Hz, just like open-loop gain. With a 100 Hz corner, a "100 dB" op-amp has only about **40 dB** of rejection at 100 kHz. Supply ripple then appears as an input-referred error of `100 mV/100 = 1 mV`, multiplied by the noise gain of 100: **100 mV peak** at the output. The same 100 mV of ripple at 100 Hz gives only **0.14 mV**. The fix is to filter the op-amp's supply: 10 Ω + 10 µF (corner 1.6 kHz) cuts the 100 kHz ripple at the rail to **1.6 mV** and the output ripple to **1.59 mV**. Use a ferrite bead or an LDO, and decouple both rails close to the pins.

* **2. Step-by-Step Calculation:**
1. PSRR model: 100 dB (10⁻⁵) at DC, corner 100 Hz, falling 20 dB/decade → at 100 kHz `10⁻⁵ × 1000 = 10⁻²` (40 dB).
2. 100 kHz: input-referred error `0.1 V × 10⁻² = 1 mV` → ×100 → **100 mV** peak (simulated **99.99 mV**).
3. 100 Hz: `0.1 × 10⁻⁵ × √2 × 100 = 0.14 mV` (simulated **0.142 mV**).
4. RC rail filter: `|H| = 1/√(1 + (2π × 100 kHz × 10 Ω × 10 µF)²) = 1/63` → rail ripple **1.6 mV** → output **1.59 mV**.
5. Voltage drop in the 10 Ω filter: with 1 mA of op-amp current, only 10 mV.

* **3. Tricky Points Top Companies Ask:**
- **Read the PSRR vs frequency graph,** not the table; often the negative rail's PSRR is much worse than the positive one.
- **Ground bounce is the same problem:** switching current in a shared ground adds ripple that no PSRR rejects (Q5.3).
- **LDO output noise and PSRR** also fall at high frequency; an LDO alone may pass most of the 1 MHz ripple. An RC or LC filter after the LDO helps.
- **Inductive pickup** from the converter's magnetic field can look like poor PSRR; move the probe ground spring to check.
- **Single-supply references** (mid-rail bias from a divider) carry supply ripple straight into the signal unless bypassed.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**PSRR is a low-frequency spec.**" At switching frequencies, filter the rail; don't trust the op-amp.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_13.svg)
KiCad source: `schematics/kicad/q5_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output ripple of a gain-100 stage with 100 mV of supply ripple at 100 Hz and 100 kHz, with and without an RC rail filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_13.png)

**Key points (from the simulation):**

- 100 Hz ripple: output ripple **0.14 mV** peak (PSRR ≈ 97 dB).
- 100 kHz ripple: output ripple **100 mV** peak (PSRR 40 dB).
- 10 Ω + 10 µF rail filter: rail ripple **1.6 mV**, output ripple **1.59 mV**.

## Question 14: A 1 MΩ sensor drives a unity-gain buffer on a PCB. The op-amp's own input capacitance is 3 pF. What bandwidth do you get, and how much does the board layout change it?

* **Source & Skill Tag:** [1] §5.7.1 Input impedance | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A high source resistance and the total capacitance at the input node form a lowpass filter, `f_3dB = 1/(2π R C)`. With only the op-amp's 3 pF, 1 MΩ gives **53 kHz** (6.6 µs rise time). Add 10 pF of pad, ESD diode and short trace and it's **12 kHz** (28.6 µs); add a 10 cm trace over a ground plane (another 20 pF) and it's **4.8 kHz** (72.5 µs). Input impedance isn't just the datasheet's 10¹² Ω; at frequency it's set by picofarads. Keep the high-impedance trace short, remove the ground plane under it, use a low-capacitance ESD part, and if necessary drive a guard (Q5.9) around the trace with the buffer output so the trace capacitance is bootstrapped out.

* **2. Step-by-Step Calculation:**
1. 3 pF: `τ = 1 MΩ × 3 pF = 3 µs` → `t_r = 2.2τ = 6.6 µs`, `f_3dB = 0.35/t_r = 53 kHz` (simulated **6.61 µs**, **52.9 kHz**).
2. 13 pF: `τ = 13 µs` → **28.6 µs**, **12.3 kHz** (simulated 28.55 µs).
3. 33 pF: `τ = 33 µs` → **72.6 µs**, **4.8 kHz** (simulated 72.49 µs).
4. Trace capacitance estimate: about 1 pF/cm for a 0.2 mm trace over a plane on 0.2 mm dielectric → 10 cm ≈ 10–20 pF.
5. A guard driven by the buffer reduces the trace's effective capacitance by the loop gain, leaving roughly the op-amp's 3 pF.

* **3. Tricky Points Top Companies Ask:**
- **The source is often the problem:** a pH electrode (100 MΩ–1 GΩ) makes even 3 pF a 0.5–5 Hz pole.
- **Common-mode vs differential input capacitance:** datasheets list both; a follower sees mainly the common-mode one.
- **Scope probes** add 10–15 pF (10× probe) and change the very node you're measuring; probe the buffer output instead.
- **Capacitance plus inductance** at high frequency (long input trace) can make the follower oscillate; a small series resistor at the + input cures it.
- **Input current noise** times a 1 MΩ source can exceed voltage noise (Chapter 8).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 MΩ × 1 pF = 1 µs.**" Every picofarad on a megohm node costs bandwidth.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_14.svg)
KiCad source: `schematics/kicad/q5_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower step response from a 1 MΩ source with 3, 13 and 33 pF at the input](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_14.png)

**Key points (from the simulation):**

- 3 pF: rise time **6.6 µs**, f_3dB **53 kHz**.
- 13 pF: **28.6 µs**, **12 kHz**; 33 pF: **72.5 µs**, **4.8 kHz**.
- The op-amp (10 MHz GBW) isn't the limit; the RC at its input is.

## Question 15: A unity-gain follower buffers a 0–10 V signal. Its offset is only 25 µV, but the error at 10 V is 1 mV. Where does it come from, and what op-amp spec should you check?

* **Source & Skill Tag:** [1] §5.7.4 Common-mode rejection | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In a follower both inputs move with the signal, so the **common-mode voltage** equals the input. Finite common-mode rejection (CMRR) means a change in common-mode voltage looks like a change in offset: `ΔV_OS = ΔV_CM/CMRR`. With CMRR = 80 dB (10⁴), 10 V of common-mode adds 1 mV, giving **1025 µV** at 10 V: a 100 ppm gain error that a single offset calibration can't remove. With 100 dB the error is **125 µV**; with 120 dB **35 µV**. Check the CMRR over the actual common-mode range (it is often much worse near the rails and for rail-to-rail inputs), or use an inverting configuration where the inputs stay at a fixed voltage.

* **2. Step-by-Step Calculation:**
1. CMRR 80 dB = 10⁴: `10 V/10⁴ = 1.0 mV`; plus V_OS = 25 µV → **1025 µV** (simulated **1025.0 µV**).
2. 100 dB = 10⁵: `100 µV + 25 µV = 125 µV` (simulated 125.0 µV).
3. 120 dB = 10⁶: `10 µV + 25 µV = 35 µV` (simulated 35.00 µV).
4. As a gain error: `ΔV/ΔV_in = 1/CMRR` → 100 ppm, 10 ppm, 1 ppm.
5. For a 16-bit ADC on 10 V (153 µV per LSB), 80 dB costs about 6.5 LSB at full scale.

* **3. Tricky Points Top Companies Ask:**
- **Inverting amplifiers have no common-mode error:** both inputs stay at ground.
- **Rail-to-rail inputs** switch between two input pairs part way up the range; the offset jumps there (Q5.21). CMRR specs often exclude that region.
- **CMRR falls with frequency** like PSRR; at 100 kHz an 80 dB part may give only 40 dB.
- **Difference amplifiers** depend far more on resistor matching than on the op-amp's CMRR (Q5.36).
- **Datasheet test conditions:** CMRR is quoted for a specific range (for example −10 V to +10 V); outside it, it can be 20–30 dB worse.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**In a follower, CMRR is a gain error: 80 dB = 100 ppm.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_15.svg)
KiCad source: `schematics/kicad/q5_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower error vs common-mode voltage for CMRR of 80, 100 and 120 dB](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_15.png)

**Key points (from the simulation):**

- At 0 V all three show only V_OS = **25 µV**.
- At 10 V: **1025 µV** (80 dB), **125 µV** (100 dB), **35 µV** (120 dB).
- The error rises linearly with input: a gain error of **100 / 10 / 1 ppm**.

## Topic reference — T5.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.7.1 | Input impedance | 302 | Q5.14 |
| §5.7.2 | Input bias current | 302–304 | Q5.11 |
| §5.7.3 | Voltage offset | 304–305 | Q5.11, Q5.12 |
| §5.7.4 | Common-mode rejection | 305–306 | Q5.15 |
| §5.7.5 | Power-supply rejection | 306 | Q5.13 |
| §5.7.6 | Nulling amplifier: input errors | 306–307 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.4 Amplifier Output Errors: Slew Rate, Settling, Crossover, Gain Error

## Question 16: An op-amp with a 0.5 V/µs slew rate and 1 MHz GBW buffers a ±10 V sine. It's clean at 5 kHz but badly distorted at 20 kHz, although 20 kHz is far below the 1 MHz bandwidth. Why?

* **Source & Skill Tag:** [1] §5.8.1 Slew rate: general considerations | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Small-signal bandwidth and large-signal bandwidth are different limits. A sine `V_p sin(2πft)` has a maximum slope of `2πf·V_p`. The output can't change faster than the slew rate, so the largest undistorted frequency at amplitude V_p is the **full-power bandwidth** `f_FP = SR/(2πV_p) = 0.5 V/µs/(2π × 10 V) = 8 kHz`. At 5 kHz the sine needs 0.31 V/µs, so it passes cleanly (THD **0.00 %**). At 20 kHz it needs 1.26 V/µs; the output can only ramp at 0.5 V/µs, so it becomes a **triangle** with a fundamental of only **5.06 V** and **12 %** THD. The fix is a faster op-amp (SR > 2πf·V_p with margin), or a smaller amplitude.

* **2. Step-by-Step Calculation:**
1. Required slope at 5 kHz: `2π × 5 kHz × 10 V = 0.31 V/µs` < 0.5 V/µs → undistorted (simulated amplitude **10.000 V**, THD **0.00 %**).
2. At 20 kHz: `2π × 20 kHz × 10 V = 1.26 V/µs` > 0.5 V/µs → slew-limited.
3. Triangle amplitude: in a half period (25 µs) the output can travel `0.5 × 25 = 12.5 V` peak-to-peak → ±6.25 V peak; its fundamental is `8/π² × 6.25 ≈ 5.07 V` (simulated **5.061 V**).
4. Full-power bandwidth: `0.5 V/µs/(2π × 10 V) = 8.0 kHz`.
5. To pass 20 kHz at 10 V peak with 3× margin: SR ≥ 3.8 V/µs.

* **3. Tricky Points Top Companies Ask:**
- **Bode plots don't show slew limiting:** a small-signal frequency sweep looks perfect; only a large-signal test reveals it.
- **Slew-limited output lags and shrinks,** and the extra phase shift can upset a feedback loop that contains the op-amp (oscillators, active filters).
- **Slew rate is set by the internal compensation capacitor and its charging current** (`SR = I/C_c`), so low-power op-amps are slow.
- **Asymmetric slew rates** (rising vs falling) create a DC shift and even-order distortion.
- **Audio rule:** a 20 kHz, 10 V-peak amplifier needs at least 1.3 V/µs; good audio parts have 10–20 V/µs.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Big signals need slew: SR ≥ 2πf·V_p.**" Full-power bandwidth is usually far below the GBW.

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_16.svg)
KiCad source: `schematics/kicad/q5_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 V-peak sine through a 0.5 V/µs follower at 5 kHz and 20 kHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_16.png)

**Key points (from the simulation):**

- 5 kHz: output follows the input exactly, THD **0.00 %**.
- 20 kHz: output is a triangle with ±0.5 V/µs slopes, fundamental **5.06 V** (not 10 V), THD **12 %**.
- Full-power bandwidth for 10 V peak: **8.0 kHz**.

## Question 17: A gain-10 amplifier drives a 16-bit ADC. The ADC samples a fixed time after a multiplexer switch steps the input from 0 to 0.5 V. How long must it wait for 0.01 % accuracy, and what changes with a 10× faster op-amp?

* **Source & Skill Tag:** [1] §5.8.2 Bandwidth and settling time | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A single-pole amplifier approaches its final value exponentially with time constant `τ = 1/(2π f_3dB)`, where the closed-loop bandwidth is GBW divided by the noise gain. To settle within a fraction ε it takes `τ × ln(1/ε)`: 4.6τ for 1 %, 6.9τ for 0.1 %, 9.2τ for 0.01 %. With GBW = 1 MHz and gain 10, f_3dB = 100 kHz and τ = 1.6 µs, so the simulation needs **7.3 µs** for 1 %, **11.0 µs** for 0.1 % and **14.7 µs** for 0.01 %. A 10 MHz op-amp settles in **0.89 / 1.26 / 1.63 µs**; its start is limited by slew rate. If the ADC samples sooner, the reading is consistently wrong in the direction of the previous channel: a classic "crosstalk between multiplexer channels" symptom that is really settling.

* **2. Step-by-Step Calculation:**
1. Closed-loop bandwidth: `1 MHz/10 = 100 kHz` → `τ = 1/(2π × 100 kHz) = 1.59 µs`.
2. 1 %: `1.59 × ln(100) = 7.3 µs` (simulated **7.34 µs**).
3. 0.1 %: `1.59 × 6.9 = 11.0 µs` (simulated **11.00 µs**); 0.01 %: `1.59 × 9.2 = 14.7 µs` (simulated **14.67 µs**).
4. GBW 10 MHz: τ = 0.159 µs → 0.73, 1.10, 1.47 µs in theory; simulated **0.89 / 1.26 / 1.63 µs** because the first 5 V of the step is slew-limited (10 V/µs → 0.5 µs).
5. 16-bit (1/2 LSB ≈ 0.0008 %) needs `ln(1.3 × 10⁵) = 11.8τ` → 19 µs with the 1 MHz part.
6. The final value is 4.9995 V, not 5 V: the 0.01 % gain error from 100 dB open-loop gain (Q5.20).

* **3. Tricky Points Top Companies Ask:**
- **Datasheet settling time** is specified for one gain, step and load; real settling includes slew time, ringing and slow "thermal tails".
- **Two-pole (underdamped) amplifiers** settle more slowly than a single pole of the same bandwidth because they ring.
- **ADC sampling capacitor kickback:** the amplifier must also recover from the charge the ADC's input capacitor pulls at the start of acquisition; an RC "flywheel" filter at the ADC input helps.
- **Debug trick:** step the multiplexer between full-scale and zero channels and plot the reading against acquisition time; the curve shows the settling directly.
- **Dielectric absorption** in a filter capacitor can add a slow tail at the 0.01 % level (Q5.7).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**About 0.7τ per bit:** 7τ for 10 bits, 9τ for 13 bits, 12τ for 16 bits, τ = 1/(2π·GBW/G).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_17.svg)
KiCad source: `schematics/kicad/q5_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain-10 step response and settling error for GBW 1 MHz and 10 MHz](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_17.png)

**Key points (from the simulation):**

- GBW 1 MHz: settles to 1 % / 0.1 % / 0.01 % in **7.3 / 11.0 / 14.7 µs** (a straight line on the log-error plot = single pole).
- GBW 10 MHz: **0.89 / 1.26 / 1.63 µs**, with a slew-limited start.
- Both settle to **4.9995 V**: finite loop gain leaves a 0.01 % gain error.

## Question 18: A power buffer uses an op-amp driving a class-B push-pull output (no bias, ±0.6 V dead band) into a 1 kΩ load. How bad is the crossover distortion with the output stage outside the loop, inside it, and with a bias resistor?

* **Source & Skill Tag:** [1] §5.8.3 Crossover distortion and output impedance; §5.8.4 Unity-gain power buffers | Power Electronics & BMS
* **1. Direct Answer:**
An unbiased push-pull stage needs about 0.6 V of drive before either transistor conducts, so around every zero crossing there is a dead band. **Outside the feedback loop**, a 1 V-peak sine loses 0.6 V on each half: the load gets a clipped-looking signal of **0.29 V** fundamental and **46.5 %** THD. **Inside the loop** (feedback taken from the load), the op-amp's huge gain jumps its output across the dead band, cutting THD to **0.23 %**; what's left is a short glitch at each crossing, lasting **8.1 µs** here, because a 0.5 V/µs op-amp needs time to slew 1.2 V. A faster op-amp shortens it. Biasing one side so it always conducts (a 4.7 kΩ resistor from the load to −15 V, as is commonly added to LM358-type outputs) removes the dead band for small signals: THD **0.00 %**. Power stages use a V_BE-multiplier bias for the same reason (class AB).

* **2. Step-by-Step Calculation:**
1. Dead band: ±0.6 V. Outside the loop, the output is `sign(v)·max(|v| − 0.6, 0)`; for 1 V peak only 0.4 V peak remains (simulated fundamental **0.285 V**, THD **46.5 %**).
2. Inside the loop: the op-amp output must jump 1.2 V. At 0.5 V/µs that's 2.4 µs of pure slewing plus the time the small error takes to drive the integrator (simulated glitch **8.1 µs**), giving THD **0.23 %**.
3. With a 10 V/µs op-amp the glitch would shrink roughly 20×.
4. Bias resistor: `I = 15 V/4.7 kΩ = 3.2 mA` flows through D1 at all times; the 1 kΩ load needs at most ±1 mA, so D1 never turns off and D2 never has to turn on → THD **0.00 %**.
5. Cost of the bias: 3.2 mA × 15 V ≈ 48 mW of standing dissipation.

* **3. Tricky Points Top Companies Ask:**
- **Crossover distortion gets worse at low levels** (relative to the signal), so it's very audible on quiet passages and shows up as odd harmonics.
- **Feedback helps less at high frequency,** where the loop gain is lower: THD rises with frequency.
- **Class AB bias must track temperature,** or the quiescent current runs away (thermal runaway in the output transistors).
- **Op-amp output stages** such as the LM358's are essentially class B when sinking current; datasheets show distortion improving with a pull-down resistor to V−.
- **Output impedance:** outside the loop it's the transistors' 1/g_m plus emitter resistors; inside the loop it's divided by the loop gain.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Put the output stage inside the loop, and give it a little bias.**" Feedback hides the dead band; bias removes it.

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_18.svg)
KiCad source: `schematics/kicad/q5_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 kHz sine through a class-B dead-band output stage outside the loop, inside the loop, and biased](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_18.png)

**Key points (from the simulation):**

- Outside the loop: flat steps at every crossing, fundamental **0.29 V**, THD **46.5 %**.
- Inside the loop: THD **0.23 %**, a **8.1 µs** glitch at each crossing set by the 0.5 V/µs slew rate.
- With a 4.7 kΩ bias resistor: no dead band at all, THD **0.00 %**.

## Question 19: A unit-gain buffer with a 10 MHz op-amp drives 10 nF of cable. The output rings badly on every step. Why, and why does a 47 Ω resistor in series fix it?

* **Source & Skill Tag:** [1] §5.8.3 Crossover distortion and output impedance (open-loop output impedance, split feedback); §5.8.4 Unity-gain power buffers | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An op-amp's open-loop output resistance R_o (50 Ω here) and the load capacitance form a second pole, `1/(2π R_o C_L) = 318 kHz`, inside the feedback loop. A follower has the full 10 MHz loop bandwidth, so the loop gain is still about 30 at 318 kHz: the extra 90° of phase shift leaves almost no phase margin. The step response shows **59.5 %** overshoot and rings for **4.4 µs**. A 47 Ω **isolation resistor** with feedback taken *before* it moves the capacitor outside the loop: the op-amp sees a resistive load, and the load node simply charges through 97 Ω (47 + 50) with no overshoot, settling to 1 % in **2.14 µs**. If the DC drop across the resistor matters, take DC feedback from the load and AC feedback from the op-amp output (split feedback).

* **2. Step-by-Step Calculation:**
1. Output pole: `1/(2π × 50 Ω × 10 nF) = 318 kHz`.
2. Loop gain at 318 kHz: `10 MHz/318 kHz ≈ 31` → the loop crosses unity at about `√(10 MHz × 318 kHz) ≈ 1.8 MHz`, where the second pole has added almost 80° → phase margin ≈ 10°.
3. Simulated: overshoot **59.5 %**, settling to 1 % in **4.41 µs** (no load: 0.09 µs).
4. With 47 Ω outside the loop: `τ = (47 + 50) × 10 nF ≈ 1 µs` at the load; 1 % in 4.6τ ≈ 4.5 µs in theory for a pure RC, simulated **2.14 µs** because the op-amp output pre-charges the cable quickly.
5. Rule: R_iso ≈ a few × R_o, or choose an op-amp that is specified as unity-gain stable with your C_L.

* **3. Tricky Points Top Companies Ask:**
- **"Unity-gain stable" means without load capacitance.** Datasheets have a "capacitive load drive" plot; check it.
- **Higher gain helps:** the closed-loop bandwidth drops, so the output pole falls further below crossover.
- **Cables, MOSFET gates, piezo actuators and ADC inputs** are all capacitive loads.
- **Scope probe as a load:** a 10× probe adds ~10 pF; enough to make a marginal circuit ring only while you look at it.
- **Snubber alternative:** an RC (e.g. 50 Ω + 10 nF) from output to ground damps the resonance without a series resistor.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Capacitive load + output resistance = a pole in the loop.**" Isolate it with a series resistor outside the loop.

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_19.svg)
KiCad source: `schematics/kicad/q5_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower step into 10 nF, with and without a 47 Ω isolation resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_19.png)

**Key points (from the simulation):**

- No load: clean step, settles in **0.09 µs**.
- 10 nF on the output: **59.5 %** overshoot, ringing for **4.4 µs**.
- 10 nF behind 47 Ω: no overshoot, 1 % in **2.14 µs**.

## Question 20: A gain-100 non-inverting stage uses an op-amp with 100 dB open-loop gain and 1 MHz GBW. What is its gain error at DC and at 1 kHz, and why does a phase-sensitive measurement care even more?

* **Source & Skill Tag:** [1] §5.8.5 Gain error; §5.8.7 Phase error and "active compensation" | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The closed-loop gain is `G = G₀/(1 + G₀/A)`, where `A/G₀` is the loop gain. At DC, A = 10⁵ and G₀ = 100, so the loop gain is 1000 and the gain is **0.10 %** low. But A falls 20 dB/decade above 10 Hz: at 1 kHz it's only 1000, the loop gain is 10, and because A is now almost pure imaginary (−90°), the magnitude error is only **−0.6 %** while the **phase error is −5.7°**. At 10 kHz the gain is **29 %** low and the phase is −45°. A 10 MHz op-amp has 10× the loop gain everywhere: **−0.11 %** and **−0.57°** at 1 kHz. For lock-in amplifiers, power meters and phase-sensitive detectors, that phase error is the real problem; it's why the loop gain at the highest signal frequency should be large, or why active phase compensation is used.

* **2. Step-by-Step Calculation:**
1. DC: `G = 100/(1 + 100/10⁵) = 99.90` → **−0.100 %** (simulated −0.100 %).
2. 1 kHz, GBW 1 MHz: `A = 10⁵/(1 + j·100) ≈ −j·1000` → `G = 100/(1 + 100/(−j1000)) = 100/(1 + j0.1)` → |G| = 99.50 (**−0.5 %**), phase `−atan(0.1) = −5.7°` (simulated **−0.595 %**, **−5.71°**).
3. 3 kHz: |G| = 95.7 (**−4.3 %**), −16.7°; 10 kHz: 70.7 (**−29.3 %**), −45° (the closed-loop corner).
4. GBW 10 MHz at 1 kHz: `100/(1 + j0.01)` → **−0.106 %**, **−0.57°**.
5. Requirement: phase error < 0.1° at f needs loop gain > 570 at f → GBW > 57 MHz for gain 100 at 1 kHz.

* **3. Tricky Points Top Companies Ask:**
- **Phase error appears long before gain error:** with loop gain L (at 90°), magnitude error ≈ 1/(2L²) but phase error ≈ 1/L radians.
- **Open-loop gain varies** with temperature, load and from part to part (often 3× or more), so a "calibrated" gain error drifts.
- **Gain nonlinearity:** if A changes with output voltage, the gain error changes along the transfer curve, which gives distortion (§5.8.6).
- **Composite amplifiers** (a precision op-amp wrapped around a fast one) or active compensation get both high DC gain and small phase error.
- **Measurement:** compare input and output on a scope in XY mode; an ellipse instead of a line shows phase error.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Loop gain L at 90°: gain error 1/(2L²), phase error 1/L radians.**" L = 10 means 0.5 % but 5.7°.

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_20.svg)
KiCad source: `schematics/kicad/q5_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain error and phase vs frequency of a gain-100 stage with 1 MHz and 10 MHz op-amps](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_20.png)

**Key points (from the simulation):**

- GBW 1 MHz: **−0.10 %** at 10 Hz, **−0.60 %** and **−5.7°** at 1 kHz, **−29 %** and −45° at 10 kHz.
- GBW 10 MHz: **−0.11 %** and **−0.57°** at 1 kHz.
- Simscape points lie on `G₀/(1 + G₀/A(f))` for both op-amps.

## Topic reference — T5.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.8.1 | Slew rate: general considerations | 307–308 | Q5.16 |
| §5.8.2 | Bandwidth and settling time | 308–309 | Q5.17 |
| §5.8.3 | Crossover distortion and output impedance | 309–311 | Q5.18, Q5.19 |
| §5.8.4 | Unity-gain power buffers | 311–312 | Q5.18, Q5.19 |
| §5.8.5 | Gain error | 312 | Q5.20 |
| §5.8.6 | Gain nonlinearity | 312–314 | background |
| §5.8.7 | Phase error and "active compensation" | 314–315 | Q5.20 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.5 RRIO Op-Amps: Input and Output Gotchas

## Question 21: A rail-to-rail-input (RRIO) op-amp on 5 V buffers a 0.5–4.5 V signal. Its offset is specified as 50 µV, yet the output distorts and shows a 300 µV step around 3.8 V. What's going on?

* **Source & Skill Tag:** [1] §5.9.1B Input offset-voltage crossover | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Most rail-to-rail inputs are really **two input pairs in parallel**: a PMOS pair that works from below the negative rail up to about V+ − 1.2 V, and an NMOS pair that works from about 1.2 V up to above the positive rail. Each pair has its own offset, and the circuit hands over from one to the other over a few hundred millivolts near the top. In a follower the common-mode voltage moves with the signal, so every time the input passes about **3.8 V** the offset jumps: **+50 µV** below, **−250 µV** above, a **300 µV** step. On a sine that swings through the transition, the error waveform is a series of 300 µV p-p steps (distortion). Fixes: keep the common-mode range below the transition (e.g., in an inverting configuration the inputs sit still), or use a **zero-crossover** RRIO part (one pair with an internal charge pump), which shows a flat **50 µV** everywhere.

* **2. Step-by-Step Calculation:**
1. Transition: V+ − 1.2 V = 5 − 1.2 = **3.8 V** (the datasheet gives the exact value as "input stage crossover").
2. Below: V_OS = +50 µV (PMOS pair); above: −250 µV (NMOS pair) → step `ΔV_OS = 300 µV` (simulated **−300 µV**).
3. As a fraction of a 5 V range: 300 µV = 60 ppm, about 4 LSB of a 16-bit ADC.
4. A 0.5–4.5 V sine crosses 3.8 V twice per cycle → a 300 µV p-p rectangular-ish error (simulated **300 µV p-p**), which shows up as odd harmonics.
5. Zero-crossover part: error stays at V_OS = 50 µV (simulated **0 µV p-p** variation).

* **3. Tricky Points Top Companies Ask:**
- **Datasheet V_OS is usually specified at mid-supply** (common-mode V+/2); check the V_OS vs V_CM plot.
- **CMRR specs often exclude the transition region,** or are quoted over two separate ranges.
- **Inverting amplifiers don't care:** both inputs stay at a fixed bias voltage.
- **Bias current can also flip** at the same point (Q5.25).
- **Distortion measurement:** a follower driven with a large sine shows worse THD than the same op-amp in an inverting gain of −1; that difference is the crossover.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Rail-to-rail input = two amplifiers taking turns.**" Keep the common-mode on one side of the handover, or use a zero-crossover part.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_21.svg)
KiCad source: `schematics/kicad/q5_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower error vs common-mode voltage and on a 0.5–4.5 V sine, two-pair RRIO vs zero-crossover](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_21.png)

**Key points (from the simulation):**

- Two-pair RRIO: **+50 µV** below 3.8 V, **−250 µV** above: a **300 µV** step at the handover.
- On a 0.5–4.5 V, 500 Hz sine: the error jumps **300 µV p-p** at every crossing of 3.8 V.
- Zero-crossover RRIO: flat **50 µV** over the whole range.

## Question 22: A "rail-to-rail output" op-amp on a single 5 V supply should read 0 V when its input is 0 V. With a 1 kΩ pull-up load the output can't go below 0.24 V. Is the part faulty?

* **Source & Skill Tag:** [1] §5.9.2A–B Output impedance; saturation at the rails | Lab Debugging & Bring-Up
* **1. Direct Answer:**
No. "Rail-to-rail output" means the output transistors (common-source/common-emitter stages) can pull to within a **saturation voltage** of the rail, and that voltage is the load current times the output stage's on-resistance. With no load the floor is **5 mV**; sinking 0.5 mA (10 kΩ pull-up) it's **30 mV**; sinking 5 mA (1 kΩ pull-up) it's **243 mV**. Below the floor the follower can't follow, so readings near zero are clamped. Datasheets give V_OL/V_OH at several load currents; use those numbers, not the headline. Fixes: lighter loads, a small negative rail (−0.25 V from a charge pump, so 0 V is no longer at the rail), or an offset so the signal never needs to reach 0 V.

* **2. Step-by-Step Calculation:**
1. Model: internal clamp 5 mV above the rail plus R_o,sat = 50 Ω.
2. 10 kΩ to 5 V: `I_sink ≈ 5 V/10 kΩ = 0.5 mA` → `5 mV + 0.5 mA × 50 Ω = 30 mV` (simulated **29.9 mV**).
3. 1 kΩ to 5 V: `I_sink ≈ 4.76 mA` → `5 + 238 = 243 mV` (simulated **242.9 mV**).
4. For a 12-bit ADC on 5 V (1.22 mV/LSB): the first 24 codes (10 kΩ) or 199 codes (1 kΩ) are unreachable.
5. Above the floor the follower is accurate; the output matches the input from 0.25 V upward.

* **3. Tricky Points Top Companies Ask:**
- **Rail-to-rail output stages have high open-loop output impedance,** so capacitive loads are a bigger stability risk than with emitter-follower outputs (Q5.19).
- **Near the rail the loop gain collapses:** distortion and settling get worse in the last 100 mV even before hard clipping.
- **Temperature:** the on-resistance of CMOS output transistors rises about 0.4 %/°C.
- **Ground-referenced sensors** (current shunts, thermocouples) need to reach 0 V; a true zero needs a negative rail or an offset.
- **Bench check:** sweep the input slowly from 0 V and watch where the output starts following; compare with the datasheet's V_OL at your load current.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Rail-to-rail output = rail minus I × R_sat.**" Read the V_OL-vs-current curve, not the title.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_22.svg)
KiCad source: `schematics/kicad/q5_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower output near 0 V for no load, 10 kΩ and 1 kΩ pull-ups](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_22.png)

**Key points (from the simulation):**

- Output floor: **5 mV** (no load), **30 mV** (10 kΩ pull-up), **243 mV** (1 kΩ pull-up).
- Above the floor the output follows the input exactly.
- The floor grows linearly with the sink current, which identifies R_o,sat ≈ 50 Ω.

## Question 23: A gain-2 stage with a rail-to-rail op-amp runs from a battery that falls from 3.0 V to 1.8 V. It must output 0.1–1.7 V into 1 kΩ. Does it still work at end of life?

* **Source & Skill Tag:** [1] §5.9.2B Saturation at the rails; §5.10.3 Supply voltage, signal range | Power Electronics & BMS
* **1. Direct Answer:**
Only just not. The highest output the op-amp can reach is the supply minus its no-load saturation (50 mV here) minus the load current times its output resistance (1.7 mA × 100 Ω = 0.17 V). At 3.0 V and 2.2 V there's enough headroom and the output peaks at the full **1.700 V**. At **1.8 V** the stage clips at **1.58 V**, flattening the top of every cycle. Headroom budgets must use the minimum battery voltage, the maximum load current and the worst-case V_OH from the datasheet. Fixes: a lower gain with the signal range scaled down, a boost converter or LDO that keeps the analog rail constant, or a lighter load (10 kΩ would allow 1.73 V at 1.8 V).

* **2. Step-by-Step Calculation:**
1. Required: `2 × (0.45 + 0.4) = 1.70 V` peak, load current `1.7 V/1 kΩ = 1.7 mA`.
2. Maximum output: `V_bat − 0.05 V − 1.7 mA × 100 Ω = V_bat − 0.22 V`.
3. 3.0 V → 2.78 V available ✔; 2.2 V → 1.98 V ✔ (simulated peaks **1.700 V**).
4. 1.8 V → 1.58 V < 1.70 V ✘ → clipped (simulated **1.584 V**).
5. Battery voltage at which clipping starts: `1.70 + 0.22 = 1.92 V`, i.e. about 0.96 V per AA cell, before the 0.9 V end-of-life point.

* **3. Tricky Points Top Companies Ask:**
- **Input common-mode range shrinks too:** at 1.8 V supply some op-amps' input range no longer includes the signal.
- **PSRR and offset change with supply,** so a gain calibration done at 3 V isn't valid at 1.8 V.
- **Minimum operating voltage** of the op-amp itself (often 1.8 V, 2.7 V or 4.5 V); check it at low temperature.
- **ADC reference:** if the ADC reference is the battery, ratiometric errors appear as the battery sags; use a fixed reference.
- **Clipping recovery** can take microseconds in some op-amps; a clipped stage is also slow to return.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Headroom = V_bat(min) − V_sat − I_load·R_o ≥ V_out(max).**" Budget at end of life, not at full charge.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_23.svg)
KiCad source: `schematics/kicad/q5_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain-2 output on a 3.0 V, 2.2 V and 1.8 V battery rail](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_23.png)

**Key points (from the simulation):**

- 3.0 V and 2.2 V supplies: output reaches the full **1.700 V** peak.
- 1.8 V supply: output clips at **1.58 V**, flat-topped every cycle.
- The clip level matches `V_bat − 50 mV − 1.7 mA × 100 Ω`.

## Question 24: A low-power RRIO op-amp drives a 16-bit SAR ADC with a 20 pF sampling capacitor and 300 ns acquisition time. Readings are off by many LSB. Does an RC "flywheel" filter at the ADC pin fix it?

* **Source & Skill Tag:** [1] §5.9.2A Output impedance (RRIO output stages); §5.8.2 Bandwidth and settling time | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
At the start of every acquisition the ADC connects its empty sampling capacitor to the input. That charge has to come from somewhere instantly. Driven directly, the op-amp's output collapses (**1.24 V dip**), and a 2 MHz, 2 V/µs op-amp has to slew and settle back within 300 ns: it ends **0.45 mV (5.9 LSB)** off. A 22 Ω + 2.2 nF flywheel at the ADC pin supplies the charge from the capacitor, so the pin only dips **39 mV**; but now the op-amp has to recharge 2.2 nF through 22 Ω plus its own output impedance, and the slow op-amp can't do that in time: **2.25 mV (29.5 LSB)**. The flywheel only works with a driver that is fast enough: the same RC with a 20 MHz, 20 V/µs op-amp settles to **0.046 mV (0.6 LSB)**, with only an **18 mV** dip. So: size C ≥ 20× the sampling capacitance, choose R for the ADC's recommended time constant, place both at the ADC pins, and pick an op-amp whose bandwidth matches the acquisition time.

* **2. Step-by-Step Calculation:**
1. Charge per sample: `Q = 20 pF × 2 V = 40 pC`.
2. Direct: the op-amp output (R_o = 100 Ω) sees the step load; pin dips **1.24 V** (simulated), then recovers at ≤ 2 V/µs → residual **0.45 mV** = 5.9 LSB (16-bit, 76 µV/LSB).
3. Flywheel: charge sharing `2 V × 20 pF/2.22 nF = 18 mV` ideal dip (simulated **18–39 mV**).
4. Refill time constant with a slow op-amp: roughly `(22 + 100 Ω) × 2.2 nF = 0.27 µs` ≈ the acquisition time → only about one τ of recovery → **2.25 mV** (29.5 LSB).
5. With a 20 MHz op-amp the closed-loop output impedance stays low up to several MHz, so τ ≈ 22 Ω × 2.2 nF = 48 ns → six time constants in 300 ns → **0.046 mV** (0.6 LSB).

* **3. Tricky Points Top Companies Ask:**
- **Layout:** the flywheel capacitor must sit right at the ADC pins with a short ground return; a C0G part avoids dielectric-absorption errors.
- **The series R also isolates the op-amp** from the capacitor (Q5.19); without it, 2.2 nF on the op-amp output can make it ring.
- **The ADC datasheet usually recommends** R and C for its own sampling capacitance and acquisition time; start there.
- **Multiplexed inputs** make it worse: the sampling capacitor holds the previous channel's voltage, not zero.
- **Debug:** lengthen the acquisition time; if the error shrinks, it's a driver settling problem, not ADC linearity.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The flywheel supplies the kick; the op-amp must refill the flywheel before the next sample.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_24.svg)
KiCad source: `schematics/kicad/q5_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: SAR ADC kickback at the input pin and sampled-voltage error for direct drive and an RC flywheel](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_24.png)

**Key points (from the simulation):**

- Direct drive (2 MHz op-amp): pin dips **1.24 V**; sample error **0.45 mV = 5.9 LSB**.
- Flywheel + 2 MHz op-amp: dip **39 mV**, but the capacitor isn't refilled: **2.25 mV = 29.5 LSB**.
- Flywheel + 20 MHz op-amp: dip **18 mV**, error **0.046 mV = 0.6 LSB**.

## Question 25: A sensor with 1 MΩ output resistance feeds an RRIO follower. The reading jumps by 1 mV when the signal passes 3.8 V, but only 10 µV with a low-impedance source. Explain.

* **Source & Skill Tag:** [1] §5.9.1A Input-current crossover | Lab Debugging & Bring-Up
* **1. Direct Answer:**
In a two-pair RRIO input stage the bias current comes from whichever pair is active. The PMOS and NMOS pairs (or PNP/NPN pairs) draw bias current in **opposite directions**, so I_B reverses sign at the handover. Here I_B changes from +0.5 nA to −0.5 nA, and through the 1 MΩ source resistance the error changes from **−0.50 mV** to **+0.50 mV**: a **1.00 mV** step at 3.8 V. With a 10 kΩ source the same current change gives only **10 µV**. On the bench it looks like a non-linearity that appears only with the real sensor connected. Fixes: a lower source impedance (buffer near the sensor), a CMOS op-amp with picoamp bias current, or keeping the signal below the handover.

* **2. Step-by-Step Calculation:**
1. Error from bias current: `V_err = −I_B × R_s`.
2. Below 3.8 V: `−(+0.5 nA) × 1 MΩ = −0.50 mV` (simulated **−0.500 mV**).
3. Above 3.8 V: `−(−0.5 nA) × 1 MΩ = +0.50 mV` (simulated **+0.500 mV**) → step **1.00 mV**.
4. 10 kΩ source: step `1 nA × 10 kΩ = 10 µV` (simulated **10.0 µV**).
5. Compare with the offset crossover of Q5.21 (300 µV): with high source resistance the bias-current step dominates.

* **3. Tricky Points Top Companies Ask:**
- **Bipolar RRIO parts** have nanoamp bias currents that flip sign; CMOS RRIO parts have picoamps (much smaller steps, but they rise with temperature).
- **Balancing the source resistances** doesn't help when the bias current changes sign at the input only.
- **Input-current crossover also causes distortion** with high-impedance sources, even if V_OS crossover is small.
- **Datasheet graph:** "input bias current vs common-mode voltage" shows the sign change; the table value hides it.
- **Measurement:** compare the follower's transfer curve with a 0 Ω and a 1 MΩ source; the difference is −I_B·R_s.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**At the handover, I_B flips: error step = 2·I_B·R_source.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_25.svg)
KiCad source: `schematics/kicad/q5_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower error vs common-mode voltage with a 1 MΩ and a 10 kΩ source as I_B reverses](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_25.png)

**Key points (from the simulation):**

- 1 MΩ source: error **−0.50 mV** below 3.8 V, **+0.50 mV** above: a **1.00 mV** step.
- 10 kΩ source: step only **10 µV**.
- The step is centred on the input-pair handover at 3.8 V.

## Topic reference — T5.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.9.1 | Input issues (input-current and offset-voltage crossover) | 315–316 | Q5.21, Q5.25 |
| §5.9.2 | Output issues (output impedance, saturation at the rails, distortion) | 316–319 | Q5.22, Q5.23, Q5.24 |
| §5.8.2 | Bandwidth and settling time | 308–309 | Q5.24 |
| §5.10.3 | Supply voltage, signal range | 322 | Q5.23 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.6 Choosing a Precision Op-Amp

## Question 26: You must amplify signals from sources of 100 Ω up to 10 MΩ. Which op-amp is quieter: a bipolar part with 1 nV/√Hz and 2 pA/√Hz, or a JFET part with 5 nV/√Hz and 1 fA/√Hz?

* **Source & Skill Tag:** [1] §5.10.6 Voltage noise; §5.10.8 Current noise | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
It depends on the source resistance, because three noise sources add in quadrature: the op-amp's voltage noise e_n, the source resistor's own thermal noise √(4kTR_s), and the op-amp's current noise flowing through the source, i_n·R_s. At **100 Ω** the bipolar part wins (**1.6** vs **5.1 nV/√Hz**): e_n dominates. Around 2–5 kΩ they cross. At **10 MΩ** the bipolar part's 2 pA/√Hz makes **20 µV/√Hz**, 50× worse than the resistor itself, while the JFET part adds nothing to the resistor's **404 nV/√Hz**. Rule: pick low e_n for low-impedance sources (strain gauges, thermocouples, coils), low i_n (JFET or CMOS) for high-impedance sources (photodiodes, pH electrodes, piezo sensors). The crossover is roughly at R_s = e_n/i_n.

* **2. Step-by-Step Calculation:**
1. Total density: `e_tot = √(e_n² + 4kTR_s + (i_n R_s)²)`, with 4kT = 1.66 × 10⁻²⁰ J at 300 K.
2. 100 Ω: R_s noise 1.29 nV. Bipolar `√(1 + 1.66 + 0.04) = 1.64 nV/√Hz` (simulated **1.61**); JFET `√(25 + 1.66) = 5.16` (simulated **5.08**).
3. 10 kΩ: R_s noise 12.9 nV; bipolar adds `i_n R_s = 20 nV` → 23.8 nV (simulated **23.79**); JFET 13.8 (simulated **13.60**).
4. 10 MΩ: bipolar `i_n R_s = 20 µV/√Hz` (simulated **20 156 nV/√Hz**); JFET 407 nV ≈ the resistor alone (simulated **404**).
5. Optimum source resistance for each part: `R_opt = e_n/i_n` = 500 Ω (bipolar), 5 MΩ (JFET).

* **3. Tricky Points Top Companies Ask:**
- **The simulation is a time-domain noise run:** each source is band-limited white noise over 10 kHz, and the RMS output divided by √B gives the density; small differences from the formula are statistical.
- **1/f noise:** at low frequencies both e_n and i_n rise; for DC-to-10 Hz work, use the 0.1–10 Hz peak-to-peak spec (or a chopper, T5.7).
- **Current noise of bias-cancelled bipolar parts** is higher than their low I_B suggests; always check i_n, not I_B.
- **Reactive sources:** a capacitive source (piezo, photodiode) has an impedance that falls with frequency, so i_n matters at low frequency and e_n (times the noise gain from the source capacitance) at high frequency.
- **Don't forget the feedback resistors:** they add 4kTR noise too; keep them as small as loading allows.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Low R_s → low e_n (bipolar); high R_s → low i_n (JFET/CMOS).**" Crossover at R_s ≈ e_n/i_n.

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_26.svg)
KiCad source: `schematics/kicad/q5_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input-referred noise vs source resistance for a bipolar and a JFET op-amp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_26.png)

**Key points (from the simulation):**

- 100 Ω: bipolar **1.6 nV/√Hz**, JFET **5.1 nV/√Hz**.
- 10 kΩ: bipolar **23.8**, JFET **13.6 nV/√Hz** (the JFET is already better).
- 10 MΩ: bipolar **20 µV/√Hz** (i_n·R_s), JFET **404 nV/√Hz** (just the resistor's thermal noise).

## Question 27: A datasheet says "I_B = 10 pA typical" with no maximum. How do you measure it on the bench with ordinary instruments?

* **Source & Skill Tag:** [1] §5.10.7A Measuring bias current | Lab Debugging & Bring-Up
* **1. Direct Answer:**
You can't measure picoamps with a multimeter, but you can make the current measure itself. **Method 1:** wire the op-amp as a follower and leave its input connected only to a small, low-leakage capacitor (100 pF C0G). The bias current charges it, and the output ramps at `dV/dt = I_B/C`: **0.100 V/s** here, i.e. **10.0 pA**. **Method 2:** return the input to ground through a 1 GΩ resistor: the output settles at `V_OS + I_B × 1 GΩ` = **10.20 mV**; measure V_OS separately with the input shorted (0.2 mV) and subtract → **10.0 pA**. Use a guard ring (Q5.9), clean the board, shield the circuit and wait for dielectric absorption to settle, or board leakage will be measured instead of the op-amp.

* **2. Step-by-Step Calculation:**
1. Ramp method: `I_B = C × dV/dt = 100 pF × 0.100 V/s = 10.0 pA` (simulated slope **0.1000 V/s**).
2. Over 10 s the output moves 1 V: easy to read with a DMM or scope.
3. Resistor method: `V_out = V_OS + I_B R = 0.2 mV + 10 pA × 1 GΩ = 10.2 mV` (simulated **10.20 mV**).
4. Subtract V_OS (measured with R shorted): `(10.2 − 0.2) mV/1 GΩ = 10.0 pA`.
5. Sign tells the direction: an upward ramp means current flows out of the input pin into the capacitor.

* **3. Tricky Points Top Companies Ask:**
- **The capacitor's own leakage and dielectric absorption** set the floor; use C0G, PTFE or polystyrene and let it sit before measuring.
- **Temperature:** CMOS/JFET input current doubles every 10 °C. Touching the package with a finger changes the reading.
- **Measure both inputs:** I_B+ and I_B− differ; their difference is I_OS.
- **Light:** some op-amps in clear or ceramic packages show photocurrent at the inputs.
- **Gigaohm resistors** have large voltage coefficients and are humidity-sensitive; the ramp method avoids them.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Picoamps on picofarads give volts per second.**" 10 pA on 100 pF = 0.1 V/s.

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_27.svg)
KiCad source: `schematics/kicad/q5_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: follower output ramping on 100 pF and settling with 1 GΩ, from a 10 pA bias current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_27.png)

**Key points (from the simulation):**

- 100 pF only: output ramps at **0.100 V/s** → I_B = **10.0 pA**.
- 1 GΩ to ground: output settles at **10.20 mV** = V_OS + I_B·1 GΩ → I_B = **10.0 pA**.
- The 1 GΩ × 100 pF time constant (0.1 s) sets how long to wait before reading.

## Question 28: A battery sensor powers its gain-10 front-end only while taking a reading. Which uses less energy per reading: a 1 µA/10 kHz op-amp, a 50 µA/1 MHz op-amp, or a 1 mA/10 MHz op-amp?

* **Source & Skill Tag:** [1] §5.10.3 Supply voltage, signal range; §5.10.10 GBW, slew rate and settling time | Power Electronics & BMS
* **1. Direct Answer:**
When the amplifier is switched on only for each reading, the figure of merit is **energy per settled reading** = supply current × supply voltage × settling time, not quiescent current. The micropower part draws little but takes **1104 µs** to settle to 0.1 %; the 1 MHz part takes **10.9 µs** and the 10 MHz part **1.08 µs**. The energies come out similar: **3.3 nJ, 1.6 nJ and 3.2 nJ**. Because GBW roughly scales with supply current across op-amp families, the energy per reading is nearly constant. So choose on other grounds: the micropower part if the amplifier must stay on continuously, the faster part if the system (ADC, MCU, sensor excitation) should wake up for as short a time as possible.

* **2. Step-by-Step Calculation:**
1. Closed-loop bandwidth: GBW/10 → τ = 1/(2π × GBW/10): 159 µs, 1.59 µs, 0.159 µs.
2. 0.1 % settling ≈ 6.9τ: 1.1 ms, 11 µs, 1.1 µs (simulated **1103.5 µs**, **10.92 µs**, **1.078 µs**; the slow part is also slew-limited at the start).
3. Energy at 3 V: `1 µA × 3 V × 1104 µs = 3.3 nJ`; `50 µA × 3 V × 10.9 µs = 1.6 nJ`; `1 mA × 3 V × 1.08 µs = 3.2 nJ`.
4. Continuous operation instead: 3 µW, 150 µW and 3 mW; a CR2032 (220 mAh) lasts 25 years, 6 months or 9 days.
5. The rest of the system matters: an MCU drawing 3 mA while it waits 1.1 ms burns 10 µJ, far more than any amplifier here.

* **3. Tricky Points Top Companies Ask:**
- **Power-up time** isn't just settling: bias circuits and output stages take time to start; datasheets list "turn-on time".
- **Shutdown pins** with fast wake-up are made for duty-cycled sensors.
- **Micropower op-amps have high noise and low output drive;** they can't drive an ADC's sampling capacitor (Q5.24) without help.
- **Sensor excitation** (bridge current, LED) usually dominates energy; minimize its on-time first.
- **Leakage when "off":** some shutdown modes still draw nanoamps through input protection or the output stage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**For duty-cycled sensors, count nanojoules per reading, not microamps.**" GBW per microamp is roughly constant.

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_28.svg)
KiCad source: `schematics/kicad/q5_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: gain-10 settling for 10 kHz, 1 MHz and 10 MHz op-amps on a log time axis](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_28.png)

**Key points (from the simulation):**

- 0.1 % settling: **1104 µs** (10 kHz), **10.9 µs** (1 MHz), **1.08 µs** (10 MHz).
- Energy per reading at 3 V: **3.3 nJ**, **1.6 nJ**, **3.2 nJ**: within a factor of two.
- The log time axis shows the three curves are the same shape, shifted by the GBW ratio.

## Question 29: In a dual op-amp, channel A drives 10 V into a 1 kΩ load while channel B amplifies a microvolt signal by 100. Why does channel B's output drift and show ripple, and how do you lay out the board to avoid it?

* **Source & Skill Tag:** [1] §5.10.2 Number per package; §5.10.5 Offset voltage (drift) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Both channels sit on the same silicon. Channel A dissipates `(V_supply − |v_out|) × |i_load|` in its output transistors, up to 56 mW with a 10 V-peak sine into 1 kΩ, and the shared die warms by **6.8 K** (with 150 K/W). Channel B's offset drifts with temperature (2 µV/K here), so its input-referred offset moves by about 14 µV and its gain-100 output shifts by **1.36 mV**, with a 10 Hz ripple following channel A's dissipation. With a 10 kΩ load the heating is 10× smaller (**0.14 mV**). Fixes: use separate packages for power-handling and precision channels, keep heavy loads off precision duals, use low-drift (chopper) parts for the sensitive channel, and keep heat sources (regulators, power resistors) away from the input stage on the PCB; place thermally symmetric layouts so gradients don't reach the inputs.

* **2. Step-by-Step Calculation:**
1. Channel A dissipation: `P(t) = (15 V − |v|)·|v|/R_L`; average for 10 V peak into 1 kΩ: `(15 × 6.37 − 50)/1000 = 45.5 mW`.
2. Die rise: `45.5 mW × 150 K/W ≈ 6.8 K` (simulated **6.8 K** average); thermal time constant ≈ 1 s.
3. Channel B: `2 µV/K × 6.8 K ≈ 14 µV` input-referred → ×100 → **≈1.4 mV** (simulated **1.36 mV**).
4. Ripple: the dissipation has a 10 Hz component (twice the 5 Hz signal), filtered by the die's thermal mass.
5. 10 kΩ load: 10× less current → **0.68 K**, **0.14 mV**.

* **3. Tricky Points Top Companies Ask:**
- **Thermal gradients across one die** are worse than uniform heating, because the two input transistors of channel B end up at different temperatures.
- **Thermocouple effects** at the input pins (Kovar leads, solder, copper) add µV/K per junction when the package warms unevenly (§5.11.4).
- **Datasheet "channel separation"** is an electrical spec (crosstalk at kHz); thermal crosstalk at low frequency isn't in it.
- **The output stage of the precision channel itself** heats the die when it drives a load; driving a low-impedance ADC directly from a precision op-amp adds self-heating drift.
- **Diagnosis:** the drift follows the *load power* of the other channel, with a delay of seconds; a finger or a fan changes it.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Shared die, shared temperature.**" Don't put a power channel next to a microvolt channel.

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_29.svg)
KiCad source: `schematics/kicad/q5_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: electro-thermal model of a dual op-amp, die temperature and channel-B output vs channel-A load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_29.png)

**Key points (from the simulation):**

- 1 kΩ load on channel A: die rises **6.8 K**; channel B output shifts **1.36 mV** with a small 10 Hz ripple.
- 10 kΩ load: **0.68 K** and **0.14 mV**.
- The drift builds up with a thermal time constant of about 1 s after channel A starts working.

## Question 30: You need a gain-10 stage with 20 µV offset *and* sub-microsecond response. The precision op-amp is too slow and the fast one has 2 mV offset. What circuit gives both?

* **Source & Skill Tag:** [1] §5.10.12 "Two out of three isn't bad": creating a composite amplifier | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A **composite amplifier**: the fast op-amp U2 drives the output with its own local gain (10 here), and the precision op-amp U1 is placed in front of it, comparing the input with a divided-down copy of the final output. At DC the overall loop gain is U1's huge gain, so U2's offset is divided down and the output offset is set by U1: **0.20 mV** (20 µV × 10), the same as the precision part alone. At high frequency U2's local gain multiplies the loop gain by 10, so the step response is about **11× faster** than the precision part alone: **282 ns** vs **3204 ns** rise time. The fast part alone is quicker (71 ns) but has **20 mV** of output offset. Composite designs must be checked for stability (the two poles in the loop), but they're a standard way to get DC precision and speed together.

* **2. Step-by-Step Calculation:**
1. Precision alone (GBW 1 MHz, gain 10): bandwidth 100 kHz → `t_r = 0.35/100 kHz = 3.5 µs` (simulated **3204 ns**); offset `20 µV × 10 = 0.20 mV`.
2. Fast alone (GBW 50 MHz): bandwidth 5 MHz → **70 ns** (simulated 70.8 ns); offset `2 mV × 10 = 20.0 mV`.
3. Composite: loop gain `A1 × G2 × β = A1 × 10 × 0.1 = A1` → the loop crosses over at U1's GBW (1 MHz) instead of 100 kHz → bandwidth ≈ 1.2 MHz → `t_r ≈ 0.29 µs` (simulated **282 ns**).
4. U2's 2 mV offset is referred back through U1's gain (10⁶) → negligible; output offset **0.20 mV** (simulated).
5. Stability: U2 stage pole at 5 MHz vs loop crossover at ~1 MHz → about 79° phase margin.

* **3. Tricky Points Top Companies Ask:**
- **Too much local gain** in U2 pushes the loop crossover up toward U2's own pole and the composite rings or oscillates.
- **Slew rate** of the composite is U2's, but U1's output must not saturate during fast steps.
- **Noise** at low frequency is U1's; at high frequency U2's noise appears (times its local gain).
- **Alternative "two out of three" tricks:** a chopper correcting a fast amplifier's offset, or a DC servo integrator around an AC-coupled path.
- **Debug:** if a composite oscillates, reduce U2's local gain or add a capacitor across U1's feedback resistor.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Precise amp sets DC, fast amp sets speed.**" The composite gets roughly GBW1 × G2 of loop bandwidth.

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_30.svg)
KiCad source: `schematics/kicad/q5_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 100 mV step at gain 10 for the precision op-amp, the fast op-amp and the composite](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_30.png)

**Key points (from the simulation):**

- Precision alone: offset **0.20 mV**, rise time **3204 ns**.
- Fast alone: offset **20.0 mV**, rise time **71 ns**.
- Composite: offset **0.20 mV**, rise time **282 ns**: precision of one, 11× the speed.

## Topic reference — T5.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.10.1 | "Seven precision op-amps" | 319–322 | background |
| §5.10.2 | Number per package | 322 | Q5.29 |
| §5.10.3 | Supply voltage, signal range | 322 | Q5.28 |
| §5.10.5 | Offset voltage | 323 | Q5.29 |
| §5.10.6 | Voltage noise | 323–325 | Q5.26 |
| §5.10.7 | Bias current (A. Measuring bias current) | 325–326 | Q5.27 |
| §5.10.8 | Current noise | 326–328 | Q5.26 |
| §5.10.10 | GBW, f_T, slew rate and "m," and settling time | 328–329 | Q5.28 |
| §5.10.12 | "Two out of three isn't bad": creating a composite amplifier | 332–333 | Q5.30 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.7 Auto-Zero (Chopper) Amplifiers

## Question 31: How does a chopper amplifier get rid of a 1 mV offset that also wanders with temperature and 1/f noise? Show the effect on a 0.5 mV signal amplified 100×.

* **Source & Skill Tag:** [1] §5.11 Auto-zeroing (chopper-stabilized) amplifiers; §5.11.1 Auto-zero op-amp properties | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A chopper moves the signal away from DC before the amplifier sees it. The input is multiplied by a ±1 square wave at the chopping frequency (10 kHz here), so the signal becomes a 10 kHz square wave whose amplitude carries the information. The amplifier adds its offset and low-frequency wander, which stay at DC. A synchronous demodulator multiplies by the same square wave: the signal comes back to DC, while the offset is moved up to 10 kHz, where a lowpass filter removes it. In the simulation a plain ×100 amplifier with a 1 mV offset wandering ±0.65 mV is off by up to **164.5 mV**; the chopper output tracks the ideal 100× signal within **1.75 mV** (the residual is filter ripple). Auto-zero op-amps do this internally (or by sampling and subtracting the offset), giving offsets of a few µV and drifts of nV/K.

* **2. Step-by-Step Calculation:**
1. Plain amplifier: output = 100 × (signal + V_OS(t)). With V_OS = 1 mV ± 0.65 mV the error is 35–165 mV (simulated max **164.5 mV**).
2. Chopped: amplifier input = sq(t)·v_in; output = 100·(sq·v_in + V_OS).
3. Demodulated: sq × output = 100·v_in + 100·sq·V_OS (since sq² = 1): the offset is now a ±100 mV square wave at 10 kHz.
4. RC filter at 16 Hz (10 kΩ, 1 µF): 10 kHz ripple reduced by about 630× → residual error **1.75 mV** (including the RC's attenuation of the 1 Hz signal component).
5. The signal bandwidth is now limited by the filter (16 Hz), not the op-amp: the price of chopping.

* **3. Tricky Points Top Companies Ask:**
- **Bandwidth:** the usable signal bandwidth must be well below half the chopping frequency (Nyquist); modern AZ op-amps chop at 10–500 kHz and still have MHz of GBW using a parallel fast path.
- **Ripple and glitches** at the chop frequency appear at the output; AZ op-amp datasheets show them as spikes in the noise spectrum (Q5.32).
- **Input current:** the switches inject charge, which behaves like a bias current (Q5.35).
- **Intermodulation:** signals near the chopping frequency can alias down; filter the input if the source has energy there.
- **Thermocouple EMFs and board leakage** are real input signals; chopping can't remove them (Q5.34).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Move the signal up, let the offset stay down, move the signal back.**" Offset ends up as ripple at f_chop.

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_31.svg)
KiCad source: `schematics/kicad/q5_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: plain vs chopper-stabilised gain-100 amplifier with a wandering 1 mV offset](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_31.png)

**Key points (from the simulation):**

- Plain amplifier: output sits 100–200 mV above the ideal, error up to **164.5 mV**, following the offset wander.
- Chopper at 10 kHz: output lies on the ideal 100× curve, error **1.75 mV**.
- The same op-amp and the same 16 Hz filter are used in both cases; only the modulation differs.

## Question 32: On the scope, a chopper amplifier's output shows a large 10 kHz square wave before its output filter. How much filtering is needed, and what does it cost?

* **Source & Skill Tag:** [1] §5.11.1 Auto-zero op-amp properties (ripple); §5.11.4 Auto-zero miscellany | Lab Debugging & Bring-Up
* **1. Direct Answer:**
After demodulation the amplifier's offset doesn't disappear; it becomes a square wave at the chopping frequency with amplitude `gain × V_OS`. With a 1 mV offset and gain 100 that's **±100 mV (200 mV p-p)** around the 50 mV signal. A lowpass filter must remove it: with RC = 10 µs (16 kHz corner) the ripple is still **197 mV p-p**; with 100 µs (1.6 kHz) it's **49 mV p-p**; with 10 ms (16 Hz) it's **0.53 mV p-p**. The price is bandwidth: the signal can only be as fast as the filter. That's why commercial AZ op-amps use a high chopping frequency, low internal offset before chopping, and on-chip ripple-suppression loops; and why their noise spectrum shows a spike at f_chop that should be filtered downstream (an ADC's digital filter or an RC before the ADC).

* **2. Step-by-Step Calculation:**
1. Ripple before filtering: `2 × gain × V_OS = 2 × 100 × 1 mV = 200 mV p-p` (simulated **200 mV**).
2. First-order RC at f_c: attenuation of the fundamental ≈ f_c/f_chop for f_chop ≫ f_c.
3. RC = 100 µs (1.6 kHz): a square wave into an RC with τ = T/2 → triangular ripple of about `200 mV × T/(4τ)·…` ≈ 50 mV p-p (simulated **49.0 mV**).
4. RC = 10 ms: `200 mV × (50 µs/(4 × 10 ms)) ≈ 0.25 mV`, simulated **0.53 mV** (still settling from start-up).
5. RC = 10 µs: almost no attenuation (corner above f_chop): **197 mV p-p**.

* **3. Tricky Points Top Companies Ask:**
- **Choose f_chop away from your signal and from your ADC's sampling rate** to avoid aliasing the ripple into band.
- **Digital filtering:** with a sigma-delta ADC that has a notch at f_chop, the ripple is removed for free.
- **Scope bandwidth limit (20 MHz) won't hide 10 kHz ripple;** use averaging or a lowpass to see the true DC.
- **Settling after a step** is slower than the op-amp's GBW suggests because of the internal nulling loop.
- **Spread-spectrum chopping** in some parts turns the spike into a noise floor rise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Chopper ripple = 2·G·V_OS at f_chop; filter at least 100× below it.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_32.svg)
KiCad source: `schematics/kicad/q5_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: chopper demodulator output and the ripple after three RC filters](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_32.png)

**Key points (from the simulation):**

- Before the filter: 50 mV of signal plus a **±100 mV** square wave at 10 kHz.
- After RC = 10 µs / 100 µs / 10 ms: **197 / 49 / 0.53 mV p-p** ripple.
- Each 10× longer RC cuts the ripple about 10× and the bandwidth 10×.

## Question 33: A BMS reads 1 A through a 1 mΩ shunt with gain 50 over −40 °C to +85 °C. Compare a precision bipolar op-amp (5 µV/K drift) with a zero-drift auto-zero op-amp (0.02 µV/K).

* **Source & Skill Tag:** [1] §5.11.2 When to use auto-zero op-amps; §5.11.3 Selecting an auto-zero op-amp | Power Electronics & BMS
* **1. Direct Answer:**
With a 1 mΩ shunt every microvolt of offset is a milliamp of false current. A one-time calibration at 25 °C removes the initial offset, but drift returns over temperature: 5 µV/K × 65 K = 325 µV at −40 °C, i.e. **−315 mA** of error on a 1 A reading, and **+310 mA** at +85 °C (with the 10 µV initial offset). The zero-drift part moves by only 0.02 µV/K: the error stays between **8.7 and 11.2 mA** across the whole range (mostly the 10 µV initial offset, which calibration removes). For coulomb counting, where small sleep and balancing currents are integrated for months, a zero-drift current-sense amplifier is the standard choice.

* **2. Step-by-Step Calculation:**
1. Current error per µV: `1 µV/1 mΩ = 1 mA`.
2. Standard part at −40 °C: `10 µV + 5 µV/K × (−65 K) = −315 µV` → **−315 mA** (simulated).
3. At +85 °C: `10 + 5 × 60 = 310 µV` → **+310 mA**.
4. Zero-drift: `10 µV ± 0.02 × 65 = 8.7 … 11.2 µV` → **8.7 … 11.2 mA** (simulated).
5. Coulomb counting: a 300 mA error for 1 day = 7.2 Ah, comparable to a whole e-bike battery's capacity.

* **3. Tricky Points Top Companies Ask:**
- **Offset vs drift:** offset can be calibrated once; drift needs either a zero-drift amplifier or a temperature-dependent calibration table.
- **AZ input current noise and spikes** matter little with a 1 mΩ source (Q5.35).
- **Thermal EMFs** at the shunt's terminations (copper–manganin, µV/K) are input signals, not amplifier drift (Q5.34).
- **Common-mode:** most BMS sensing is high-side or bidirectional; use a zero-drift *current-sense amplifier* (difference amp with on-chip matched resistors).
- **Ripple at f_chop** must be filtered or synchronised with the ADC.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**On a 1 mΩ shunt, 1 µV = 1 mA.**" 5 µV/K × 60 K is a third of an amp.

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_33.svg)
KiCad source: `schematics/kicad/q5_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shunt-amplifier current error over −40 to +85 °C, standard vs zero-drift op-amp](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_33.png)

**Key points (from the simulation):**

- Standard precision op-amp: **−315 mA** at −40 °C, **+310 mA** at +85 °C (true current 1 A).
- Zero-drift op-amp: **8.7 … 11.2 mA** over the whole range.
- Both read 10 mA at 25 °C, the 10 µV initial offset, which a one-point calibration removes.

## Question 34: A ×1000 amplifier for a 0 V sensor drifts up by 58 mV after a regulator next to the input connector warms up, even with a zero-drift op-amp. What is the input "signal"?

* **Source & Skill Tag:** [1] §5.11.4B Auto-zero miscellany: thermal offsets | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Every junction of two different metals is a thermocouple. The op-amp's input pins (Kovar or alloy lead frames) meet copper traces and solder, giving tens of µV/K per junction. In a differential input path there are two junctions in opposite directions, so they cancel only if both are at the **same temperature**. A 0.5 W regulator placed closer to one input pin heats it **1.65 K** more than the other within a minute, giving 35 µV/K × 1.65 K = 58 µV at the input, **57.8 mV** at the ×1000 output. No auto-zero amplifier can remove it, because it's a real voltage in the signal path. With a symmetric layout (both input pins and connector contacts at equal thermal distance from heat sources) the two EMFs cancel: **0.00 mV**. Also: keep input traces short and away from heat, avoid connectors and relays with dissimilar metals in low-level paths, and add a symmetric "dummy" junction if needed.

* **2. Step-by-Step Calculation:**
1. Thermal model: heater → board (40 K/W to ambient); junction 1 coupled to the board by 100 K/W, junction 2 by 200 K/W (asymmetric) or 100 K/W (symmetric).
2. After 60 s the junctions differ by **1.65 K** (asymmetric) or 0 K (symmetric).
3. EMF: `35 µV/K × 1.65 K = 58 µV` input-referred.
4. Output: `1000 × 58 µV = 57.8 mV` (simulated **57.8 mV**); symmetric layout **0.000 mV**.
5. For comparison: a 0.02 µV/K zero-drift op-amp would contribute 0.02 µV/K × 10 K = 0.2 µV, 300× less than this EMF.

* **3. Tricky Points Top Companies Ask:**
- **Air currents** make the junction temperatures fluctuate: thermal EMF shows up as slow "noise" that disappears when the board is covered.
- **Copper–tin solder** is only ~1–3 µV/K, but copper–Kovar is ~35–40 µV/K and copper–copper-oxide even more; relay contacts and connector platings matter.
- **Low-thermal-EMF connectors and relays** exist for precision instruments; gold-plated copper is common.
- **Lab test:** touch each input pin with a warm finger or a cotton bud of freezer spray and watch the output jump.
- **Self-heating of the op-amp** (driving a load) creates gradients across its own pins; use a buffer stage.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every metal joint is a thermocouple; make them come in matched, equally warm pairs.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_34.svg)
KiCad source: `schematics/kicad/q5_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: thermal model of two input-pin junctions near a heater, x1000 output for asymmetric and symmetric layouts](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_34.png)

**Key points (from the simulation):**

- Asymmetric layout: output climbs to **57.8 mV** within a minute of the regulator switching on (junction difference **1.65 K**).
- Symmetric layout: both junctions warm together, output **0.00 mV**.
- The drift follows the board's thermal time constant, a classic signature of thermal EMF.

## Question 35: An auto-zero op-amp is specified with 50 pA bias current, yet with a 1 MΩ source the output shows 12.5 µV of offset and 42 µV p-p spikes at 25 kHz. Where do they come from?

* **Source & Skill Tag:** [1] §5.11.1 Auto-zero op-amp properties (input current and current noise); §5.11.2 When to use auto-zero op-amps | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The auto-zero switches at the inputs inject and remove charge every clock cycle. If the charges don't cancel exactly, the net charge per second is a DC input current; the spikes themselves are a large AC current at the clock frequency. Here +4 fC and −3.5 fC per cycle at 25 kHz give **12.5 pA** average. Through a 1 MΩ source that's **12.5 µV** of DC error plus **42 µV p-p** of spikes (filtered only by 100 pF of input capacitance). From a 1 kΩ source the DC error is only **0.012 µV**, though the narrow spikes (**32 µV p-p**) still appear and need an RC filter. So auto-zero op-amps are ideal for low-impedance sources (shunts, bridges, thermocouples) but can be worse than a good CMOS or JFET op-amp for high-impedance sources (pH, photodiodes in photovoltaic mode, charge sensors).

* **2. Step-by-Step Calculation:**
1. Net charge per cycle: `4 fC − 3.5 fC = 0.5 fC` → `0.5 fC × 25 kHz = 12.5 pA` (simulated average **12.5 pA**).
2. DC error with 1 MΩ: `12.5 pA × 1 MΩ = 12.5 µV` (simulated **12.5 µV**).
3. Spike shape: each pulse is 20 nA for 0.2 µs (4 fC), charging the 100 pF node; between pulses the node relaxes through 1 MΩ (τ = 100 µs), so the output is a sawtooth around the 12.5 µV average (simulated **42 µV p-p**).
4. 1 kΩ source: `12.5 pA × 1 kΩ = 0.0125 µV` DC (simulated **0.012 µV**), spikes `20 nA × 1 kΩ = 20 µV` peaks (simulated **32 µV p-p**).
5. A 1 nF capacitor at the input would cut the spikes 10× without affecting DC accuracy.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet I_B for AZ parts** is an average; the current noise density is often far higher than for a plain CMOS op-amp of similar I_B.
- **Mismatched source impedances** on the two inputs turn the (equal) injected charges into a differential error.
- **Filtering the input** helps, but the filter resistor then carries the average current: keep it small.
- **For high-impedance sources** choose a low-I_B CMOS/JFET op-amp and accept larger drift, or chop at the system level.
- **Scope view:** spikes at f_clock at the input pins are normal; they're not "noise from the supply".

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Auto-zero: great V_OS, busy inputs.**" Low source impedance only.

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_35.svg)
KiCad source: `schematics/kicad/q5_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: auto-zero input charge spikes into 1 MΩ and 1 kΩ sources](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_35.png)

**Key points (from the simulation):**

- 1 MΩ ∥ 100 pF source: **12.5 µV** DC error and **42 µV p-p** sawtooth at 25 kHz.
- 1 kΩ source: DC error **0.012 µV**, narrow **32 µV p-p** spikes.
- The DC error equals the net injected charge × f_clock × R_source.

## Topic reference — T5.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.11 | Auto-zeroing (chopper-stabilized) amplifiers | 333–334 | Q5.31 |
| §5.11.1 | Auto-zero op-amp properties | 334–338 | Q5.31, Q5.32, Q5.35 |
| §5.11.2 | When to use auto-zero op-amps | 338 | Q5.33, Q5.35 |
| §5.11.3 | Selecting an auto-zero op-amp | 338–340 | Q5.33 |
| §5.11.4 | Auto-zero miscellany (thermal offsets, external auto-zero) | 340–341 | Q5.32, Q5.34 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.8 Difference Amplifiers

## Question 36: A unity-gain difference amplifier is built from four 10 kΩ resistors. How much common-mode rejection do you get with 0.1 % and with 1 % resistors, and why doesn't a better op-amp help?

* **Source & Skill Tag:** [1] §5.14.1 Basic circuit operation; §5.14.3 Performance parameters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The difference amplifier subtracts by balancing two resistor dividers: the inverting input sees V_N through R1/R2, the non-inverting input sees V_P through R3/R4. The output is a pure difference only if `R2/R1 = R4/R3` exactly. Any ratio error lets part of the common-mode voltage through, and the op-amp faithfully amplifies it. With worst-case 0.1 % resistors the output moves **20.0 mV** when both inputs go to 10 V (**CMRR 54 dB**); with 1 % resistors it moves **198 mV** (**34 dB**). A 120 dB op-amp can't fix a bridge imbalance. Use a matched resistor network (an integrated difference amplifier is laser-trimmed to 0.01 % or better, 80–100 dB), or trim one resistor for CMRR.

* **2. Step-by-Step Calculation:**
1. Worst case: R1 and R4 high by ε, R2 and R3 low by ε (or vice versa).
2. Common-mode gain ≈ `4ε × G/(1 + G)`; for G = 1: `A_CM ≈ 2ε`.
3. 0.1 %: `A_CM = 0.002` → 10 V gives **20 mV** (simulated **19.98 mV**) → `CMRR = 20 log(1/0.002) = 54 dB`.
4. 1 %: `A_CM = 0.02` → **198 mV** at 10 V (simulated) → **34 dB**.
5. Rule: `CMRR ≈ (1 + G)/(4ε)`; at G = 100 the same 0.1 % resistors give 94 dB (one reason in-amps put gain in front, Q5.41).

* **3. Tricky Points Top Companies Ask:**
- **Ratio, not absolute value:** four 10.1 kΩ resistors are perfect; only the matching counts.
- **Temperature tracking:** discrete resistors with 50 ppm/K tempco each can drift apart; networks track to 1–5 ppm/K.
- **CMRR at frequency** also depends on capacitance balance (pin and trace capacitance on the two dividers).
- **The difference amp's input resistance is low** (R1 + R3) and unequal for the two inputs, which matters with source impedance (Q5.39).
- **Trim:** a pot in series with R4 adjusted with both inputs tied to a large common-mode voltage until the output stops moving.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**CMRR ≈ (1 + G)/(4ε).**" 0.1 % at G = 1 gives 54 dB, no matter how good the op-amp is.

* **5. Circuit Diagram:** ![KiCad schematic for Question 36](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_36.svg)
KiCad source: `schematics/kicad/q5_36.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: difference-amp output vs common-mode voltage for matched, 0.1 % and 1 % resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_36.png)

**Key points (from the simulation):**

- Matched resistors: output stays at **0 mV** for any common-mode voltage.
- Worst-case 0.1 %: **20 mV** at 10 V common-mode → CMRR **54 dB**.
- Worst-case 1 %: **198 mV** at 10 V → CMRR **34 dB**; the error is a straight line in V_CM.

## Question 37: A 48 V battery bus feeds a load through a 50 mΩ high-side shunt. A difference amplifier with 1 MΩ/100 kΩ dividers brings the signal down to the ADC. At 10 A, how large is the false current from the 48 V common mode with 0.1 % resistors, and with a 0.01 % network?

* **Source & Skill Tag:** [1] §5.14.2C Current sensing; §5.14.3B Common-mode input range | Power Electronics & BMS
* **1. Direct Answer:**
The 1 MΩ/100 kΩ dividers attenuate everything by 11, so the op-amp's inputs sit at only 4.4 V while the shunt is at 48 V. That's how difference amplifiers measure far beyond their supply. But the attenuation divides the **signal** too (0.5 V of shunt voltage becomes a 50 mV output), while any resistor mismatch lets a fraction of the **48 V** through: the common-mode error is huge relative to the signal. With worst-case 0.1 % resistors the reading error grows linearly with bus voltage to **−3.47 A** at 48 V (a 35 % error at 10 A); with a 0.01 % matched network it's **−347 mA**. Fixes: an integrated current-sense amplifier (matched to 0.001–0.01 % and specified for 80–120 dB CMRR), a larger shunt voltage, or calibrating the common-mode error at two bus voltages.

* **2. Step-by-Step Calculation:**
1. Differential gain: `R2/R1 = 100k/1M = 0.1`; signal `10 A × 50 mΩ = 0.5 V` → 50 mV at the output (plus the 0.5 V reference).
2. Op-amp input voltage: `48 V × 100k/1.1M = 4.36 V` (inside a ±15 V op-amp's range).
3. CM gain for worst-case ε: `≈ 4ε × G/(1 + G) = 4 × 0.001 × 0.1/1.1 = 3.6 × 10⁻⁴` → at 48 V: 17.5 mV at the output.
4. Referred to the current: `17.5 mV/(0.1 × 50 mΩ) = 3.5 A` (simulated **−3.47 A**; **−56 mA** at a 1 V bus).
5. 0.01 % network: 10× smaller → **−347 mA** (simulated −346.8 mA).

* **3. Tricky Points Top Companies Ask:**
- **Attenuating difference amps trade CMRR for range:** effective CMRR referred to the input is reduced by the attenuation factor.
- **PWM-switched loads** put fast common-mode edges (dv/dt) on the shunt; CMRR at high frequency and slew-induced glitches then dominate.
- **Bidirectional sensing** needs a mid-scale reference (here 0.5 V); a REF pin must be driven from a low impedance (Q5.40).
- **Low-side sensing avoids common mode,** but puts the shunt in the ground path (ground shifts, Q5.3) and can't detect short circuits to ground.
- **Isolated amplifiers** are used above ~100 V or where safety isolation is required.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Attenuate the common mode, and you attenuate the signal by the same amount.**" Match the resistors like the CMRR depends on it, because it does.

* **5. Circuit Diagram:** ![KiCad schematic for Question 37](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_37.svg)
KiCad source: `schematics/kicad/q5_37.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: high-side current reading error vs bus voltage for 0.1 % and 0.01 % resistor matching](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_37.png)

**Key points (from the simulation):**

- True current 10 A; with 0.1 % resistors the error is **−56 mA at 1 V** and **−3.47 A at 48 V**.
- With a 0.01 % network: **−5.6 mA** and **−347 mA**.
- The error is proportional to the bus voltage: a pure common-mode leak.

## Question 38: An analog signal comes from another board over a ribbon cable, and the two boards' grounds differ by 1 V of 50 Hz. How do you receive the signal cleanly?

* **Source & Skill Tag:** [1] §5.14.2B Ground-loop isolation | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A single-ended receiver measures the signal against its **own** ground, so it sees the signal plus the full ground difference: the 0.5 V, 1 kHz signal arrives riding on a **1 V** 50 Hz wave (error **0.999 V peak**). The fix is to bring the far board's ground along as a separate **reference wire** and measure differentially: a difference amplifier measures signal minus remote ground, so the 50 Hz becomes common-mode. With 0.1 % resistors the residue is only **1.9 mV** peak, a 54 dB improvement. Common practice: send ground-referenced signals as a pair (signal + its ground), never rely on the chassis or a shared power return as the reference.

* **2. Step-by-Step Calculation:**
1. Single-ended: `V_rx = V_sig + V_gnd` → 50 Hz error = 1 V peak (simulated **0.999 V**; the 10 Ω cable and 100 kΩ load drop 0.1 %).
2. Differential: `V_out = (V_sig + V_gnd) − V_gnd = V_sig`, apart from the CM leak.
3. CM leak with 0.1 % worst-case resistors at G = 1: `A_CM ≈ 0.002` → `1 V × 0.002 = 2 mV` (simulated **1.94 mV**).
4. Improvement: `20 log(0.999/0.00194) ≈ 54 dB`.
5. With an integrated difference amp (0.01 %), the residue would be about 0.2 mV.

* **3. Tricky Points Top Companies Ask:**
- **Breaking the loop vs rejecting it:** isolation (transformer, isolated amplifier, optocoupler) removes the ground loop entirely; a difference amp only rejects it within its CM range.
- **The reference wire must carry no current:** don't use the power return as the reference conductor.
- **Twist the signal and reference wires** so magnetic pickup is also common-mode.
- **High-frequency ground noise** (switching edges) needs CMRR at high frequency, which resistor networks only provide if their capacitances also match.
- **Balanced (differential) outputs** at the sender double the signal and make the link symmetric.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Send the signal with its own ground, and subtract.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 38](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_38.svg)
KiCad source: `schematics/kicad/q5_38.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: board-to-board signal with 1 V of 50 Hz ground difference, single-ended vs difference amplifier](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_38.png)

**Key points (from the simulation):**

- Single-ended: the 1 kHz signal rides on **±1 V** of 50 Hz.
- Difference amplifier (0.1 % resistors): clean 0.5 V, 1 kHz signal with only **1.9 mV** of 50 Hz.
- The improvement (54 dB) is exactly the resistor-limited CMRR of Q5.36.

## Question 39: A difference amplifier with 10 kΩ input resistors rejects common mode perfectly on the bench, but connected to a sensor that has 1 kΩ in one lead it shows ±48 mV of 50 Hz. Why?

* **Source & Skill Tag:** [1] §5.14.3A Input impedance | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The difference amplifier's input resistors are part of its balanced bridge, and the **source resistance adds to them**. 1 kΩ in series with the + input's 10 kΩ R3 makes it 11 kΩ, a **10 % mismatch**, far worse than any resistor tolerance. The 1 V of 50 Hz common mode now leaks through at about 1/21: **±47.6 mV**, so the CMRR collapses to **26 dB**. The signal gain also drops 5 % (100 mV reads **95.2 mV**). Bench sources (a signal generator, 50 Ω) don't show it. Fixes: buffer both inputs (that's an instrumentation amplifier, T5.9), use much larger input resistors than the source impedance (at the cost of noise and offset), or balance the source impedances.

* **2. Step-by-Step Calculation:**
1. Balanced source: R1 = R3 = 10 kΩ → output **100.0 mV**, no 50 Hz.
2. With 1 kΩ: R3' = 11 kΩ. The + input sees `V_P × R4/(R3' + R4) = V_P × 10/21`, the − side expects `V_P × 10/20`.
3. CM gain: `2 × (10/21) − 1 = −0.048` → `1 V × 0.048 = 47.6 mV` peak (simulated **47.6 mV**) → `CMRR = 20 log(1/0.0476) = 26.4 dB`.
4. Differential gain becomes `(10/21) × 2 = 0.952` → 100 mV reads **95.2 mV** (simulated).
5. To keep 80 dB, the source imbalance must be below `10 kΩ × 10⁻⁴ × 4 ≈ 4 Ω`.

* **3. Tricky Points Top Companies Ask:**
- **Input impedances are unequal anyway:** the − input of a difference amp looks like R1 (to a virtual node), the + input like R3 + R4; a source that's not a stiff voltage source sees different loading on each lead.
- **Long cables** add resistance and capacitance to each lead; small differences show up as poor CMRR at high frequency.
- **Thermocouples and RTDs** often have unequal lead resistances; use an in-amp with high input impedance.
- **Protection resistors** in front of a difference amp must be matched pairs (and accounted for in the ratio).
- **Lab trick:** short the two inputs together at the sensor end and drive them with a common-mode signal; then add resistance in one lead and watch CMRR fall.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The source is part of the bridge.**" Unbalanced source resistance destroys a difference amp's CMRR.

* **5. Circuit Diagram:** ![KiCad schematic for Question 39](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_39.svg)
KiCad source: `schematics/kicad/q5_39.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: difference-amp output with a balanced source and with 1 kΩ in one lead, under 1 V of 50 Hz common mode](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_39.png)

**Key points (from the simulation):**

- Balanced source: **100.0 mV** steady, no 50 Hz.
- 1 kΩ in the + lead: **95.2 mV** with **±47.6 mV** of 50 Hz → CMRR **26 dB**.
- One kilohm of imbalance costs as much CMRR as 10 % resistors.

## Question 40: A single-supply difference amplifier (four 10 kΩ) needs its output centred at 2.5 V, so the REF pin is tied to a 10 kΩ/10 kΩ divider from 5 V. The gain comes out at 0.6 and common mode leaks in. What went wrong?

* **Source & Skill Tag:** [1] §5.14.4D Single-supply offset; §5.14.4 Circuit variations | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The REF pin isn't a high-impedance input; it's the bottom of resistor R4, so whatever drives it is in series with R4. A 10k/10k divider looks like **2.5 V behind 5 kΩ**: R4 effectively becomes 15 kΩ, the bridge is unbalanced, the differential gain changes (**0.600** instead of 1) and common mode leaks through (**±100 mV** of the ±0.5 V, 50 Hz common-mode at the output). The output also centres at **2.379 V** instead of 2.5 V. Driving REF from a buffered 2.5 V (an op-amp follower or a reference with low output impedance) restores **2.500 V → 3.000 V** for a 0.5 V input, with **no** common-mode leak. Alternatively, make R4 smaller by the divider's Thévenin resistance, but that drifts with the divider's tempco.

* **2. Step-by-Step Calculation:**
1. Divider Thévenin: `V_th = 2.5 V`, `R_th = 10k ∥ 10k = 5 kΩ` → effective R4 = 15 kΩ.
2. + input voltage: `V_P × 15/25 + 2.5 × 10/25 = 0.6 V_P + 1.0 V`.
3. Output: `2 × (0.6 V_P + 1.0) − V_N = 1.2 V_P − V_N + 2.0`. With V_P = V_N + V_d: `0.2 V_N + 1.2 V_d + 2.0`.
4. So the CM gain is 0.2: ±0.5 V CM → **±100 mV** (simulated **100.0 mV**); at V_N = 2 V the zero point is 2.4 V (simulated mean **2.379 V**).
5. A buffered REF: output = `V_d + 2.5 V` exactly → **2.500 V / 3.000 V** (simulated).

* **3. Tricky Points Top Companies Ask:**
- **Integrated difference/in-amps have the same REF pin trap:** datasheets warn that a few ohms in series with REF degrade CMRR.
- **Shared reference buffer:** several channels can share one buffered REF, but its output impedance must stay low at the signal frequencies.
- **The REF pin can be used for offset or level shifting** only when driven by a low-impedance source.
- **ADC reference vs amplifier REF:** tying the amplifier's REF to the ADC's mid-scale reference keeps them ratiometric.
- **Debug clue:** gain error plus common-mode leakage that both appear only on the single-supply version points straight at REF.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**REF is a resistor end, not an input: drive it stiff.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 40](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_40.svg)
KiCad source: `schematics/kicad/q5_40.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: single-supply difference amp with REF from a 10k/10k divider vs a buffered 2.5 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_40.png)

**Key points (from the simulation):**

- REF from the divider: output **2.379 V** with **±100 mV** of 50 Hz, and a gain of **0.600**.
- REF from a buffer: **2.500 V → 3.000 V**, no common-mode leak.
- The same four 10 kΩ resistors in both cases; only the REF drive differs.

## Topic reference — T5.8: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.13 | Difference, differential and instrumentation amplifiers: introduction | 347–348 | background |
| §5.14.1 | Basic circuit operation | 348–349 | Q5.36 |
| §5.14.2 | Some applications (ground-loop isolation, current sensing) | 349–352 | Q5.37, Q5.38 |
| §5.14.3 | Performance parameters (input impedance, CM range, bandwidth) | 352–355 | Q5.36, Q5.37, Q5.39 |
| §5.14.4 | Circuit variations (filter node, trims, single-supply offset) | 355–356 | Q5.40 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.9 Instrumentation Amplifiers: 3-Op-Amp In-Amp, CMRR, Input Protection

## Question 41: Why does a 3-op-amp instrumentation amplifier at gain 100 reject common mode 40 dB better than a difference amplifier built with the same 0.1 % resistors?

* **Source & Skill Tag:** [1] §5.15.2 Classic three-op-amp instrumentation amplifier; §5.16.2 Common-mode rejection | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The in-amp's front end (two op-amps with feedback resistors R and a single gain resistor R_G between their inverting inputs) amplifies the **difference** by `1 + 2R/R_G` but passes the **common mode** with gain 1. The following unity-gain difference stage then has to reject a common mode that hasn't been amplified, while the signal arrives already ×100 larger. Its resistor-limited CMRR (54 dB with 0.1 % resistors) is therefore multiplied by the front-end gain: **94 dB** at G = 100. In the simulation, 20 V of common-mode sweep moves both circuits' outputs by the same **20 mV** each way, but that's an error on a **1.00 V** signal for the in-amp and on a **10 mV** signal for the difference amp. Bonus: the in-amp's inputs are high-impedance op-amp inputs, so source resistance no longer unbalances anything (Q5.39).

* **2. Step-by-Step Calculation:**
1. Front-end gain: `1 + 2 × 10k/202 Ω = 100` (simulated **99.90**, the 0.1 % divider error of the difference stage).
2. Common-mode gain of the front end: exactly 1 (both outputs move with V_CM).
3. Difference stage CM gain with worst-case 0.1 %: ≈ 0.002 → `20 V × 0.002 = 40 mV` total change (simulated **39.96 mV**).
4. CMRR = differential gain / CM gain: in-amp `99.9/0.002 → 94.0 dB`; difference amp `1/0.002 → 54.0 dB` (both simulated).
5. General rule: `CMRR_inamp ≈ CMRR_diffstage + 20 log(G_frontend)`.

* **3. Tricky Points Top Companies Ask:**
- **CMRR improves with gain:** datasheets list it per gain (e.g. 80 dB at G = 1, 120 dB at G = 100).
- **Front-end op-amp mismatch** (different CMRR of the two input amplifiers) eventually limits this.
- **At high frequency** the front end's bandwidth falls with gain, and CMRR is set by capacitance balance.
- **Single-resistor gain setting** puts R_G's tolerance and tempco straight into the gain error; a 0.1 %, 10 ppm/K part is common.
- **Integrated in-amps** laser-trim the difference stage, so even G = 1 gives 80–90 dB.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain before subtraction multiplies CMRR.**" 54 dB + 40 dB = 94 dB.

* **5. Circuit Diagram:** ![KiCad schematic for Question 41](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_41.svg)
KiCad source: `schematics/kicad/q5_41.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output error vs common-mode voltage for a G = 100 in-amp and a G = 1 difference amp with the same 0.1 % resistors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_41.png)

**Key points (from the simulation):**

- In-amp (G = 100): ±20 mV error over ±10 V common mode on a **1.00 V** output → CMRR **94 dB**.
- Difference amp (G = 1): the same ±20 mV error on a **10 mV** output → CMRR **54 dB**.
- Same difference-stage resistors in both; only the front-end gain differs.

## Question 42: An in-amp at G = 100 on ±15 V measures 50 mV on top of 11 V of common mode. Its output should be 5 V, well inside its swing, but it reads wrong. Why?

* **Source & Skill Tag:** [1] §5.15.3C Input-stage overload; §5.16.8 Output voltage range | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The front-end op-amps' outputs carry the common-mode voltage **plus** half of the amplified difference: `V_CM ± G·V_d/2 = V_CM ± 2.5 V`. With V_CM = 11 V, the upper one needs 13.5 V, exactly where it saturates (±13.5 V swing on ±15 V). Above that, the internal node clips while the final output is still a "legal" value, so nothing obviously looks saturated: the simulation's output is correct (5.0 V) up to **V_CM = 11.0 V** and then collapses to **0.99 V** at 13 V. This is why in-amp datasheets publish an allowed-region (hexagon or diamond) plot of output voltage vs common-mode voltage. Fixes: less front-end gain (put some gain after the in-amp), higher supplies, or an in-amp whose architecture handles larger common mode at high gain.

* **2. Step-by-Step Calculation:**
1. Differential at the front-end outputs: `G × V_d = 100 × 50 mV = 5 V`, split ±2.5 V around V_CM.
2. Upper node: `V_CM + 2.5 V ≤ 13.5 V` → `V_CM ≤ 11.0 V` (simulated **11.01 V**).
3. Lower node: `V_CM − 2.5 V ≥ −13.5 V` → `V_CM ≥ −11 V`.
4. With G = 10 in the in-amp and ×10 afterwards, the nodes swing only ±0.25 V: V_CM can reach 13.2 V.
5. At V_CM = 13 V the clipped front end gives **0.99 V** instead of 5 V (simulated).

* **3. Tricky Points Top Companies Ask:**
- **The output never shows the clipping,** so a "reasonable but wrong" reading is the symptom.
- **Single-supply in-amps** have much tighter regions; at V_CM near the rails even small V_d is a problem.
- **The REF voltage** shifts the allowed region too (it adds to the output stage's levels).
- **Input common-mode range is not the same as allowed V_CM at a given output:** read both specs.
- **Bench check:** probe the R_G pins; they carry V_CM ± V_d/2 and the front-end outputs are one R away.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Front-end nodes = V_CM ± G·V_d/2.**" Check them against the swing, not just the output.

* **5. Circuit Diagram:** ![KiCad schematic for Question 42](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_42.svg)
KiCad source: `schematics/kicad/q5_42.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: in-amp front-end node voltages and output vs common-mode voltage at G = 100](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_42.png)

**Key points (from the simulation):**

- Output correct at **5.0 V** up to V_CM = **11.0 V**.
- There, U1's output (V_CM + 2.5 V) reaches the **13.5 V** swing limit.
- Above it the output falls to **0.99 V** at 13 V common mode, with no visible saturation at the output itself.

## Question 43: A load-cell scale (350 Ω bridge, 5 V excitation, in-amp G = 200, 16-bit ADC) shows ±524 codes of 100 Hz noise and jumps 2000 codes when the 5 V rail steps by 0.2 V. How do you make it immune?

* **Source & Skill Tag:** [1] §5.4 Precision amplifier with null offset (strain-gauge bridge); §5.15.2 Three-op-amp instrumentation amplifier | Power Electronics & BMS
* **1. Direct Answer:**
A bridge's output is proportional to its excitation: `V_out = V_ex × ΔR/R`. If the ADC uses a fixed 2.5 V reference, every 1 % of excitation ripple or drift is a 1 % error in the reading: the simulation shows **±524 codes** of 100 Hz ripple (1 % of 52 429) and a **+1987** code jump when the excitation steps 4 %. Measure **ratiometrically**: use the bridge excitation (or a divided copy of it) as the ADC reference. Then `code = V_out/V_ref = G × ΔR/R` and the excitation cancels exactly: the reading stays at **+0.7 codes** from nominal through the ripple and the step. This removes the need for a precision excitation supply; a noisy battery or 5 V rail is fine.

* **2. Step-by-Step Calculation:**
1. Bridge output: `5 V × 0.2 % = 10 mV`; × G = 200 → `2.0 V` at the in-amp output.
2. Fixed reference: `code = 2.0/2.5 × 65 536 = 52 429`. 50 mV ripple = 1 % → **±524 codes** (simulated −523 … +526).
3. A 0.2 V step = 4 % → +2097 codes in theory (simulated mean **+1987** with the ripple).
4. Ratiometric: `code = V_out/V_ex × 65 536 = 200 × 0.002 × 65 536 = 26 214` independent of V_ex (simulated deviation **+0.7 codes**, from R_G rounding).
5. Requirement: the excitation and reference must be the same node (Kelvin-sensed at the bridge for long cables).

* **3. Tricky Points Top Companies Ask:**
- **Lead resistance:** with long cables, the excitation at the bridge is lower than at the board; 6-wire load cells sense it at the bridge.
- **Bridge ADCs** (24-bit sigma-delta with a ratiometric reference input and PGA) are designed for this.
- **AC excitation** (or polarity reversal) also cancels thermal EMFs and offset drift.
- **Excitation current** (14 mA for 5 V/350 Ω) heats the gauges; lower excitation reduces self-heating but also signal.
- **The in-amp's REF and the ADC's ground** must share the same reference point.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**If the sensor scales with its supply, measure against that supply.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 43](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_43.svg)
KiCad source: `schematics/kicad/q5_43.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: load-cell reading with a fixed ADC reference vs a ratiometric reference while the excitation ripples and steps](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_43.png)

**Key points (from the simulation):**

- Fixed 2.5 V reference: **±524 codes** of 100 Hz ripple, **+1987 codes** after the 0.2 V excitation step.
- Ratiometric reference: constant **+0.7 codes**, unaffected by ripple or step.
- Same bridge, same in-amp; only the ADC reference changes.

## Question 44: An in-amp's inputs have 10 kΩ + 1 nF RFI filters to ground. A 1 V, 200 kHz common-mode interferer appears as 0.73 V at the output. What's wrong with the filter, and what's the fix?

* **Source & Skill Tag:** [1] §5.16.4 EMI and input protection; §5.16.3 Source impedance and CMRR | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Each input's RC filter attenuates the common-mode interference and shifts its phase. If the two filters aren't identical (here 1.0 nF vs 1.1 nF, a 10 % capacitor mismatch), the two inputs receive different voltages: common mode has been converted into a **differential** signal that the in-amp amplifies by 100. The simulation gives **0.73 V peak** at the output. The standard fix is a **differential capacitor** across the two inputs, about 10× the common-mode capacitors (10 nF here): it filters the differential signal more strongly and swamps the mismatch, cutting the output to **36 mV peak**. Use C0G parts and 1 % resistors, keep the layout symmetric, and remember that the in-amp's own input stage can rectify RF that gets through.

* **2. Step-by-Step Calculation:**
1. Each RC: `|H| = 1/√(1 + (ωRC)²)`; at 200 kHz, `ωRC = 2π × 200 kHz × 10 kΩ × 1 nF = 12.6` → `|H| ≈ 0.079`.
2. With 1.1 nF: `ωRC = 13.8` → 0.072. Difference ≈ 7 mV (plus a phase difference): the CM-to-DM conversion.
3. Output: about 7.3 mV × 100 = **0.73 V** peak (simulated **0.727 V**).
4. Differential filter: `R_diff = 2 × 10 kΩ`, `C_diff = 10 nF` → differential corner `1/(2π × 20 kΩ × 10 nF) = 800 Hz`; the converted signal is attenuated a further ~20× → **36 mV** (simulated).
5. Design rule: `C_diff ≥ 10 × C_cm`, and the differential corner well above the signal bandwidth.

* **3. Tricky Points Top Companies Ask:**
- **The filter must come before the in-amp:** once RF is rectified inside the input stage it becomes a DC offset that no later filter removes.
- **Mismatch sources:** capacitor tolerance (5–20 % for X7R), resistor tolerance, unequal trace lengths and pad capacitances.
- **Noise and offset trade-off:** the series resistors add thermal noise and I_B × R errors.
- **Ferrite beads or common-mode chokes** on cables help at higher frequencies.
- **Some in-amps include on-chip EMI filters** (specified as EMIRR in dB vs frequency).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Unequal RC filters turn common mode into signal; a big C across the inputs hides the mismatch.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 44](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_44.svg)
KiCad source: `schematics/kicad/q5_44.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: in-amp output with 200 kHz common-mode interference through mismatched RC filters, with and without a differential capacitor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_44.png)

**Key points (from the simulation):**

- 10 % C_CM mismatch, no C_DIFF: **0.73 V** peak at 200 kHz on the output (G = 100).
- With C_DIFF = 10 nF: **36 mV** peak, 20× lower.
- No interference reaches the output when the two filters match exactly; it's the mismatch that converts.

## Question 45: A floating (ungrounded) thermocouple is wired straight to an in-amp. It reads correctly for a moment after power-up, then the output wanders off. Why, and what's the one-resistor fix?

* **Source & Skill Tag:** [1] §5.16.7 Input bias path | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The in-amp's input transistors need bias current (10 nA each here). A floating source provides a differential path between the inputs but **no DC path to ground**, so the bias currents charge the stray capacitance and the common-mode voltage ramps until the inputs hit a protection clamp or a rail: in the simulation the common mode climbs at 20 V/s to **15.6 V** and the output leaves its correct **0.40 V** after **0.67 s**, then saturates. A resistor (typically 10 kΩ–1 MΩ) from one input to ground gives the bias currents a return path: the common mode settles at **0.020 V** and the output stays at **0.4000 V**. For balanced CMRR use two equal resistors (one from each input), or tie the thermocouple's negative lead to ground through the resistor.

* **2. Step-by-Step Calculation:**
1. Total bias current into the floating node: `2 × 10 nA = 20 nA`; stray capacitance 1 nF → `dV/dt = 20 V/s`.
2. Front-end limit: the input op-amps clip when `V_CM ± 0.2 V` reaches 13.5 V, i.e. after about 0.65 s; in practice the inputs then sit on their clamps (simulated common mode **15.6 V**, output fails after **0.67 s**).
3. With 1 MΩ to ground: `V_CM = 20 nA × 1 MΩ = 20 mV` (simulated **0.0200 V**), well inside the range.
4. Output: `100 × 4 mV = 0.400 V` (simulated **0.4000 V**).
5. Choice of R: low enough that `I_B × R` stays in the CM range, high enough not to load the source or pass ground-loop current.

* **3. Tricky Points Top Companies Ask:**
- **Transformer- or capacitor-coupled inputs** have the same problem; every input needs a DC path.
- **A grounded-junction thermocouple** already has a path, and adding another ground creates a ground loop; know which kind you have.
- **Open-thermocouple detection:** a large pull-up resistor on one input deliberately drives the output to a rail when the wire breaks.
- **Intermittent symptoms:** humidity or touching the cable provides a temporary leakage path, so the fault comes and goes.
- **AC-coupled in-amps** use resistors to the REF/ mid-supply for the same reason.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every input needs a way home for its bias current.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 45](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_45.svg)
KiCad source: `schematics/kicad/q5_45.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: floating thermocouple into an in-amp, common-mode voltage and output with and without a 1 MΩ bias return](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_45.png)

**Key points (from the simulation):**

- No return path: common mode ramps at 20 V/s up to the input clamp (**15.6 V**); the output fails after **0.67 s**.
- 1 MΩ to ground: common mode **20 mV**, output steady at **0.400 V**.
- The failure looks like a slow drift, not a hard fault, which is why it's hard to spot on the bench.

## Topic reference — T5.9: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.4 | Another example: precision amplifier with null offset (strain-gauge bridge) | 297–298 | Q5.43 |
| §5.15.2 | Classic three-op-amp instrumentation amplifier | 357–358 | Q5.41, Q5.43 |
| §5.15.3 | Input-stage considerations (matching, overload, guards) | 358–359 | Q5.42 |
| §5.16.2 | Common-mode rejection | 364–365 | Q5.41 |
| §5.16.3 | Source impedance and CMRR | 365 | Q5.44 |
| §5.16.4 | EMI and input protection | 365–366 | Q5.44 |
| §5.16.7 | Input bias path | 366 | Q5.45 |
| §5.16.8 | Output voltage range | 366–367 | Q5.42 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T5.10 Fully Differential Amplifiers and Differential-Input ADC Drive

## Question 46: How do you turn a ground-referenced ±1 V signal into the differential input a 5 V differential ADC wants, centred at 2.5 V?

* **Source & Skill Tag:** [1] §5.17.1 Differential amplifiers: basic concepts (single-ended input, V_OCM pin) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Use a fully differential driver: it produces two outputs that move in antiphase, `OUT± = V_OCM ± G·v_in/2`, with their average (the output common mode) set by a separate **V_OCM** input rather than by the input signal. Integrated fully differential amplifiers do this with one internal common-mode loop; the same behaviour can be built from two op-amps: U2 makes `OUT− = V_OCM − v_in` and U1 makes `OUT+ = 2·V_OCM − OUT− = V_OCM + v_in`. With a 1 V peak input and V_OCM = 2.5 V the simulation gives **OUT+ and OUT− each 1.5–3.5 V**, a **4.0 V p-p** differential signal, and a common mode fixed at **2.500 V**. The ADC gets twice the swing of a single-ended stage, centred exactly where its inputs want it.

* **2. Step-by-Step Calculation:**
1. U2 inverting with R = R and its + input at V_OCM/2: `OUT− = 2 × V_OCM/2 − v_in = V_OCM − v_in`.
2. U1 inverting (gain −1) from OUT− with its + input at V_OCM: `OUT+ = 2·V_OCM − OUT− = V_OCM + v_in`.
3. With v_in = 1 V peak, V_OCM = 2.5 V: each output 1.5 … 3.5 V (simulated **1.500 … 3.500 V**).
4. Differential: `OUT+ − OUT− = 2·v_in` → **4.0 V p-p** (simulated); common mode `(OUT+ + OUT−)/2 = V_OCM = 2.500 V` (simulated, constant).
5. An integrated FDA with R_F/R_G sets the differential gain the same way, and its V_OCM pin is usually tied to the ADC's VCM output.

* **3. Tricky Points Top Companies Ask:**
- **Input common mode of the FDA itself** must be checked: with a single-ended source, the FDA's inputs move with the signal and V_OCM.
- **Input impedance is unbalanced** for single-ended drive; match the source impedance on the unused input's R_G.
- **V_OCM pin** is a high-bandwidth input; bypass it and drive it from the ADC's reference/VCM buffer.
- **Gain and phase match** of the two outputs sets the even-order distortion and CMRR at high frequency.
- **Two-op-amp version:** the second output lags the first by one op-amp delay, which limits it to lower frequencies than an integrated FDA.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**OUT± = V_OCM ± G·v_in/2.**" The signal sets the difference, V_OCM sets the middle.

* **5. Circuit Diagram:** ![KiCad schematic for Question 46](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_46.svg)
KiCad source: `schematics/kicad/q5_46.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: OUT+, OUT− and the differential output of a single-ended-to-differential driver with V_OCM = 2.5 V](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_46.png)

**Key points (from the simulation):**

- OUT+ and OUT− swing **1.5–3.5 V** in antiphase.
- Their average stays at **2.500 V** (V_OCM) at every instant.
- The differential output is **4.0 V p-p** from a 2 V p-p input.

## Question 47: A 3.3 V-only board must drive an ADC with a 4 V p-p signal. Why does a single-ended amplifier clip, and how does a differential driver fit the same signal on the same rail?

* **Source & Skill Tag:** [1] §5.17.3 Differential-input ADCs; §5.17.5A Supply voltage, rail-to-rail output capability | Power Electronics & BMS
* **1. Direct Answer:**
A single-ended output must swing the whole 4 V p-p on one node: 1.65 ± 2 V needs −0.35 V to 3.65 V, beyond both rails, so it clips (THD **9 %**). A differential driver splits the signal between two nodes, each swinging only **1.65 ± 1 V**, while the ADC measures their difference: **4.0 V p-p** with **0.000 %** THD. On a fixed (or battery) supply this buys 6 dB more signal range, and therefore 6 dB more SNR at the same noise floor, without a higher-voltage rail or a negative supply.

* **2. Step-by-Step Calculation:**
1. Single-ended, gain 2 around 1.65 V: output `1.65 − 2 × (±1 V)` = −0.35 … 3.65 V → clipped at about 0.05 and 3.25 V.
2. Differential: each leg `1.65 ± 1 V` = 0.65 … 2.65 V, inside a 0.05–3.25 V output range.
3. Differential amplitude: `2 × 2 V p-p = 4 V p-p` (simulated **4.00 V p-p**).
4. Signal power for the same per-node swing doubles in voltage → +6 dB SNR.
5. Headroom check: rail-to-rail outputs lose `I_load × R_o,sat` at each rail (Q5.22); keep each leg 0.2–0.3 V from the rails.

* **3. Tricky Points Top Companies Ask:**
- **The ADC's input common-mode range** must also be met (Q5.49).
- **Noise:** two outputs each contribute noise, but the signal doubles; net SNR still improves.
- **Even-order distortion** of the driver cancels in the differential reading (Q5.50).
- **Power:** an FDA plus its feedback network may draw more current than a single op-amp; check the battery budget.
- **Single-ended ADCs** can't take advantage; the benefit needs a differential-input ADC.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Differential doubles the swing you can fit between the rails.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 47](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_47.svg)
KiCad source: `schematics/kicad/q5_47.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: single-ended vs differential drive of a 4 V p-p signal on a 3.3 V supply](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_47.png)

**Key points (from the simulation):**

- Single-ended: flattened at both rails, THD **9 %**.
- Differential: each leg **1.65 ± 1 V**, difference **4.0 V p-p**, THD **0.000 %**.
- Same op-amps, same 3.3 V rail.

## Question 48: The traces from the ADC driver pass next to a switching node and pick up 100 mV of 50 kHz interference. How much reaches the ADC with a single-ended connection, and with a tightly coupled differential pair?

* **Source & Skill Tag:** [1] §5.17.3 Differential-input ADCs; §5.17.1D Common-mode rejection | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
A single trace delivers everything it picks up: **200 mV p-p** of interference on a 1 V p-p signal. Two traces routed as a tight pair pick up nearly the same interference, which is common mode; the differential ADC subtracts the inputs and rejects it. If the coupling into the two traces differs by 10 % (realistic for a pair that isn't perfectly symmetric), **20 mV p-p** remains, now on a signal twice as large (2 V p-p). Overall the signal-to-interference ratio improves by **26 dB**. Route the pair together (same length, same layer, same neighbours), keep it away from aggressors, and put any filter components symmetrically on both legs.

* **2. Step-by-Step Calculation:**
1. Single-ended: interference ±100 mV = **200 mV p-p** (simulated) on 1 V p-p.
2. Differential, coupling 1.0 and 0.9: residue `0.1 × 200 mV p-p = 20 mV p-p` (simulated **20 mV p-p**).
3. Signal: 2 V p-p differential vs 1 V p-p single-ended.
4. Improvement: `20 log[(200/1) / (20/2)] = 26 dB` (simulated **26.0 dB**).
5. With 1 % coupling mismatch the residue would be 2 mV p-p: symmetry is worth another 20 dB.

* **3. Tricky Points Top Companies Ask:**
- **The ADC's CMRR at the interference frequency** (often only 60–80 dB at 1 MHz) limits the best case.
- **Ground bounce** affects both legs equally only if both share the same reference path.
- **Differential RC filters** at the ADC (Q5.44) must be symmetric, or they convert common mode into signal.
- **Length matching** matters at high frequency: a delay difference turns common mode into differential noise.
- **Scope probing:** measure with a differential probe or two channels and math; a single probe shows the common mode, not what the ADC sees.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Make the noise common to both, and the ADC throws it away.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 48](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_48.svg)
KiCad source: `schematics/kicad/q5_48.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 50 kHz interference on a single-ended trace vs a differential pair with 10 % coupling mismatch](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_48.png)

**Key points (from the simulation):**

- Single-ended: **200 mV p-p** of 50 kHz interference on a 1 V p-p signal.
- Differential pair (10 % mismatch): **20 mV p-p** on a 2 V p-p signal.
- Net improvement: **26 dB**.

## Question 49: A differential ADC on a 1.8 V supply reads a distorted, much-too-small signal. The driver works perfectly on the bench into a scope. What's the first thing to check?

* **Source & Skill Tag:** [1] §5.17.1F V_OCM bias pin; §5.17.1G Input common-mode range; §5.17.3 Differential-input ADCs | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The driver's **output common mode (V_OCM)**. A 1.8 V ADC wants its inputs centred near 0.9 V and has protection clamps to its 0 V and 1.8 V rails. If the driver's V_OCM is left at a default such as 2.5 V (unconnected pin, or a mid-supply of the driver's 5 V rail), both outputs sit above the ADC's supply: the clamps conduct, the ADC pins are held near 2.3 V, and the difference shrinks to **0.51 V p-p** instead of 1.6 V p-p with **24 %** THD. Into a scope (no clamps) everything looks fine. Driving V_OCM from the ADC's own VCM output (**0.9 V**) puts each pin at 0.5–1.3 V and the ADC reads **1.60 V p-p** with **0.00 %** THD. Clamp current into the ADC's supply can also lift that rail (Q1.42).

* **2. Step-by-Step Calculation:**
1. Required: 1.6 V p-p differential → each leg ±0.4 V around V_OCM.
2. V_OCM = 2.5 V: legs 2.1–2.9 V, above the 1.8 V rail + 0.5 V clamp → pins held at about 2.3 V.
3. Result: only the portion below the clamp survives → **0.51 V p-p**, **24 %** THD (simulated).
4. V_OCM = 0.9 V: legs 0.5–1.3 V, inside 0–1.8 V → **1.60 V p-p**, THD **0.00 %** (simulated).
5. Clamp current: (2.9 − 2.3) V/50 Ω ≈ 12 mA per pin injected into the ADC's 1.8 V rail.

* **3. Tricky Points Top Companies Ask:**
- **The ADC's VCM output** exists exactly for this; buffer it if several drivers share it.
- **Unconnected V_OCM pins** default to mid-supply of the *driver's* rails, not the ADC's.
- **Different supply domains** (5 V driver, 1.8 V ADC) also need power-up sequencing: the driver must not drive the ADC before its supply is up.
- **Series resistors (10–50 Ω)** at the ADC limit clamp current and isolate the driver from the sampling capacitor (Q5.24).
- **Lab check:** measure the DC voltage on each ADC pin with no signal; both should equal the ADC's VCM.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Tie the driver's V_OCM to the ADC's VCM.**" Different supplies, different middles.

* **5. Circuit Diagram:** ![KiCad schematic for Question 49](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_49.svg)
KiCad source: `schematics/kicad/q5_49.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: differential ADC input pins with V_OCM at 2.5 V vs 0.9 V into a 1.8 V ADC with input clamps](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_49.png)

**Key points (from the simulation):**

- V_OCM = 2.5 V: both pins clamped near **2.3 V**, difference **0.51 V p-p**, THD **24 %**.
- V_OCM = 0.9 V: pins at **0.5–1.3 V**, difference **1.60 V p-p**, THD **0.00 %**.
- The driver itself is identical in both cases.

## Question 50: Each leg of a differential ADC input adds the same small square-law error (2 % of v²). Why does a differential reading show no second harmonic while a single-ended one shows −42 dBc?

* **Source & Skill Tag:** [1] §5.17.1 Differential amplifiers: basic concepts; §5.17.5 Differential amplifier selection criteria | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Write each leg as `V_OCM ± v`. A square-law error adds `a·(±v)² = a·v²` to **both** legs with the **same sign**: it is common mode. Subtracting the legs cancels it, together with every even-order term, while odd-order terms (which change sign with v) remain. In the simulation, one leg shows a 2nd harmonic of **−42 dBc**; the differential reading has none left (only the numerical floor). This is a major reason high-performance ADCs, mixers and audio stages are differential: even-order distortion, supply ripple and common-mode pickup all cancel to the extent the two halves match.

* **2. Step-by-Step Calculation:**
1. Leg error: `e = 0.02 × (V_leg − 2.5 V)²`.
2. With v = 0.8 V peak: `0.02 × 0.64 = 12.8 mV` peak of v², half of which is at 2f: `0.02 × v²/2 = 6.4 mV` at 2 kHz on a 0.8 V fundamental.
3. Single leg: `20 log(6.4 mV/0.8 V) = −41.9 dBc` (simulated **−41.9 dBc**).
4. Differential: `(V_OCM + v + a v²) − (V_OCM − v + a v²) = 2v` → 2nd harmonic cancelled (simulated at the numerical floor).
5. With a 1 % mismatch between the legs' coefficients, the residue would be about −82 dBc.

* **3. Tricky Points Top Companies Ask:**
- **Matching sets the cancellation:** gain or nonlinearity mismatch between legs brings even harmonics back.
- **Odd harmonics don't cancel;** linearity of each leg still matters for HD3.
- **The FDA's output common mode** isn't perfectly constant; its own common-mode distortion can appear if the ADC's CMRR is poor.
- **Single-ended to differential conversion** with a transformer also gives this cancellation, but adds its own low-frequency limit.
- **Measurement:** look at the FFT of the differential signal and of one leg; the difference in HD2 shows the matching quality.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Even orders are common mode; differential throws them away.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 50](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q5_50.svg)
KiCad source: `schematics/kicad/q5_50.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: one leg vs the differential reading with the same square-law error on both legs, and their harmonics](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q5_50.png)

**Key points (from the simulation):**

- Single leg: 2nd harmonic **−42 dBc**.
- Differential reading: 2nd harmonic cancelled (numerical floor).
- The time-domain waveforms look almost identical; the spectrum shows the difference.

## Topic reference — T5.10: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §5.17.1 | Differential amplifiers: basic concepts (V_OCM, CM range, CMRR) | 374–379 | Q5.46, Q5.48, Q5.49, Q5.50 |
| §5.17.2 | Differential amplifier application example | 380 | background |
| §5.17.3 | Differential-input ADCs | 380–382 | Q5.47, Q5.48, Q5.49 |
| §5.17.4 | Impedance matching | 382–383 | background |
| §5.17.5 | Differential amplifier selection criteria | 383–386 | Q5.47, Q5.50 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
