# Addon Chapter A2 — Parallel Inductors: Fast Interview Method — Q&A

This addon is separate from the study-plan handbook. Chapter A2 covers the **fast method for two inductors in parallel**: `L_eq = L_small / (1 + 1/k)`, where `k = L_large / L_small`. Inductors in parallel combine like resistors in parallel, because the voltage across them is shared and each one carries a current `I = (1/L)·∫v dt`. Every answer below was checked with exact fractions and with a Simscape simulation: a 12 V step through a 1 Ω test resistor into the two inductors. The total current then rises as an RL step with `τ = L_eq / R`, so the measured 63.2 % point gives `L_eq = R·τ`.

## Topic A2 — Parallel inductors: fast interview method (Method 2)

## Question A2.1: Two 10 µH inductors in parallel. What is the total, and what is the shortcut?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
10 µH ∥ 10 µH = 5 µH. With equal values `k = 1`, so the fast method reduces to "half of one". The two inductors share the current equally, and the 12 V step gives an RL rise with `τ = 5 µs` through the 1 Ω test resistor.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = L_large / L_small = 10 µH / 10 µH = 1`
2. Denominator: `1 + 1/k = 2.0000`
3. Result: `L_eq = L_small / (1 + 1/k) = 10 µH / 2.0000 = 5.000 µH`
4. Exact check: `L1·L2 / (L1 + L2) = 100 / 20 µH = 5 µH`
5. Simulation check: `τ = L_eq / R = 5 µs`. The measured 63.2 % point is at 4.98 µs, so `L_meas ≈ 4.98 µH` (−0.5 %). Matches within the sim window.

* **3. Tricky Points Top Companies Ask:**
- **Parallel inductors are the reciprocal rule:** `1/L_eq = 1/L1 + 1/L2`, the same shape as resistors in parallel. Do not add them.
- **Equal values halve:** the case `k = 1` is the only one where "half the smaller" is exact.
- **Mutual coupling breaks the formula:** the formula assumes the two coils do not couple. Close coils in a shielded can can change the answer.
- **Current sharing:** with equal inductors the current splits 50 / 50 only if both have the same DCR and saturation point.
- **Time constant, not just L:** the rise time depends on `L_eq / R`, so measure `L` through the time constant, not just with a meter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Parallel inductors: the smaller one is the base, and equal inductors give half.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A2.1](../diagrams/schematics/cA2_1.svg)
KiCad source: `schematics/kicad/cA2_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 µH ∥ 10 µH, RL rise with the 1 Ω test resistor](../diagrams/waveforms/cA2_1.png)

**Key points (from the simulation):**

- Total current rises to 11.97 A with `τ = 5 µs`. The 63.2 % point is at 4.98 µs.
- The two 10 µH branches carry equal current.
- Measured `L_eq ≈ 4.98 µH`, within 0.5 % of the formula's 5.00 µH.

---

## Question A2.2: A 4.7 mH choke and a 1 mH choke share a DC-DC output. Which one carries the current?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Power Electronics & BMS
* **1. Direct Answer:**
4.7 mH ∥ 1 mH = 0.825 mH. The smaller inductor sets the answer and carries most of the current: the 1 mH choke takes 82.5 % of the total. Paralleling chokes to share a load is only safe if the currents are balanced, and an unbalanced pair is a saturation risk for the smaller one.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = L_large / L_small = 4.7 mH / 1 mH = 4.7`
2. Denominator: `1 + 1/k = 1.2128`
3. Result: `L_eq = L_small / (1 + 1/k) = 1 mH / 1.2128 = 0.825 mH`
4. Current share: `I_small / I_tot = 1 / (1 + 1/k) = 82.5 %`
5. Simulation check: `τ = 0.825 ms`; measured `L_meas ≈ 0.821 mH` (−0.5 %). Branch current ratio `I_4.7mH / I_1mH = 0.2128`, which equals `L_small / L_large`.

* **3. Tricky Points Top Companies Ask:**
- **Current splits inversely with L:** the smaller inductor carries the larger share, the opposite of what many people expect.
- **Saturation risk:** the small choke sees most of the current. If its saturation current is below its share, its inductance collapses and the converter's ripple rises.
- **Matched coils:** paralleling only works for equal, well-matched parts with matched DCR. Otherwise choose one larger inductor.
- **Ripple:** the effective inductance is 0.825 mH, not 1 mH or 4.7 mH, so calculate ripple with `L_eq`.
- **Thermal:** the 1 mH choke's copper loss is set by its share of current, not by its nominal value.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The smaller inductor takes the bigger share and saturates first.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A2.2](../diagrams/schematics/cA2_2.svg)
KiCad source: `schematics/kicad/cA2_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 4.7 mH ∥ 1 mH, the 1 mH branch carries 82 % of the current](../diagrams/waveforms/cA2_2.png)

**Key points (from the simulation):**

- Total current rises to 11.97 A; `L_eq = 0.825 mH` from the formula, `0.821 mH` measured.
- The 1 mH branch ends at about 9.9 A (82.5 %); the 4.7 mH branch carries about 2.1 A.
- Branch ratio 0.2128 = `L_small / L_large`, so the split is set entirely by the inductance ratio.

---

## Question A2.3: A 100 µH choke is paired with a 25 µH choke on a rail. What is the total?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
100 µH ∥ 25 µH = 20 µH. A 4:1 ratio gives `k = 4`, and `L_eq = 25 µH / 1.25 = 20 µH`. On a rail filter, pairing two chokes lowers the effective inductance, which moves the filter corner. Check the corner before you pair them.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = L_large / L_small = 100 µH / 25 µH = 4`
2. Denominator: `1 + 1/k = 1.2500`
3. Result: `L_eq = 25 µH / 1.2500 = 20.00 µH`
4. Exact check: `100 × 25 / 125 = 20 µH`
5. Simulation check: `τ = 20 µs`; measured `L_meas ≈ 19.91 µH` (−0.5 %). Branch ratio `I_100µH / I_25µH = 0.25`, which equals `L_small / L_large`.

* **3. Tricky Points Top Companies Ask:**
- **Corner frequency moves:** for an LC filter, `f = 1 / (2π√(LC))`, so `L_eq` sets the corner. Compared with the 100 µH choke alone, the 20 µH pair raises the corner by `√(100/20) = 2.2×`.
- **Ratio decides:** a 4:1 ratio drops the value by 20 % from the smaller choke; a 100:1 ratio hardly changes it.
- **EMI paths:** two chokes that couple through a shared core do not behave like the formula.
- **DCR:** paralleling reduces the copper loss, but the smaller choke's current share still sets its heating.
- **Check the impedance, not just L:** at high frequency, parasitic capacitance of the chokes dominates.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Two chokes in parallel always give less than the smaller one.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A2.3](../diagrams/schematics/cA2_3.svg)
KiCad source: `schematics/kicad/cA2_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 100 µH ∥ 25 µH, RL rise with τ = 20 µs](../diagrams/waveforms/cA2_3.png)

**Key points (from the simulation):**

- Total current rises to 11.97 A with `τ = 20 µs`; the 63.2 % point is at 19.9 µs.
- The 25 µH choke carries 80 % of the current; the 100 µH carries 20 %.
- Measured `L_eq ≈ 19.9 µH`, within 0.5 % of 20.0 µH.

---

## Question A2.4: A 1 mH coil and a 100 µH bench lead loop share a current. Which one dominates the time constant?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
1 mH ∥ 100 µH = 90.91 µH. The 100 µH element sets the answer and carries about 91 % of the current. On the bench, a small stray inductance (a loop of wire, a probe ground lead) in parallel with the coil dominates the response, so the rise is faster than the coil alone would give. A rise time that is much shorter than expected can point to a stray loop in the measurement.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = L_large / L_small = 1 mH / 100 µH = 10`
2. Denominator: `1 + 1/k = 1.1000`
3. Result: `L_eq = 100 µH / 1.1000 = 90.91 µH`
4. Current share: `I_small / I_tot = 1 / 1.1 = 90.9 %`
5. Simulation check: `τ = 90.9 µs`; measured `L_meas ≈ 90.48 µH` (−0.5 %). Branch ratio `I_1mH / I_100µH = 0.1` = `L_small / L_large`.

* **3. Tricky Points Top Companies Ask:**
- **The small inductance wins:** a 1 mH coil in parallel with a 100 µH loop looks like 100 µH. This is why a stray loop can dominate a measurement.
- **Probe ground leads:** a long ground lead adds inductance in the measurement loop and rings with the probe capacitance.
- **Check with a known small load:** if the response changes when you shorten a lead, the lead is in the circuit.
- **Estimate the stray loop:** a wire loop of a few cm can be tens of nH to a few µH, which is small compared with a mH coil but large compared with a PCB trace.
- **Do not trust a coil reading alone:** measure the time constant with a clean fixture.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**The smallest inductance in a loop usually sets the response.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A2.4](../diagrams/schematics/cA2_4.svg)
KiCad source: `schematics/kicad/cA2_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 mH ∥ 100 µH, the 100 µH branch carries about 91 % of the current](../diagrams/waveforms/cA2_4.png)

**Key points (from the simulation):**

- Total current rises to 11.97 A with `τ = 90.9 µs`; the 63.2 % point is at 90.5 µs.
- The 100 µH branch carries about 91 % of the current; the 1 mH branch carries about 9 %.
- Branch ratio 0.1 = `L_small / L_large`, so the split is set by the inductance ratio.

---

## Question A2.5: A 10 mH choke has a 0.1 mH stray inductance in parallel. Does the stray part matter?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
10 mH ∥ 0.1 mH = 0.0990 mH = 99.0 µH. The 0.1 mH term sets the answer, so the 100:1 ratio makes the large inductor almost irrelevant. The stray or the small element is what you measure.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = L_large / L_small = 10 mH / 0.1 mH = 100`
2. Denominator: `1 + 1/k = 1.0100`
3. Result: `L_eq = 0.1 mH / 1.0100 = 0.0990 mH`
4. Error from the large coil: `(0.1 − 0.0990) / 0.1 = 1 %`
5. Simulation check: `τ = 99.0 µs`; measured `L_meas ≈ 98.5 µH` (−0.5 %). Branch ratio `I_10mH / I_0.1mH = 0.01`.

* **3. Tricky Points Top Companies Ask:**
- **A large coil does not shield a small one:** a 100:1 ratio leaves the result within 1 % of the small inductor.
- **Check which element you measured:** a coil marked 10 mH that measures about 0.099 mH on a rise-time test means a small inductance is in parallel with it.
- **Stray inductance of a trace or lead:** a few nH to hundreds of nH is common; a 0.1 mH stray is unusual but a shorted turn behaves like it.
- **Rule of 10×:** if the ratio is above 10, the small element sets the answer to within 10 %.
- **Use the formula in reverse:** from a measured `L_eq` and a known large coil, solve for the small one.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Above 10× the small inductance sets the answer; above 100× it is the whole answer.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A2.5](../diagrams/schematics/cA2_5.svg)
KiCad source: `schematics/kicad/cA2_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 mH ∥ 0.1 mH, the 0.1 mH branch carries 99 % of the current](../diagrams/waveforms/cA2_5.png)

**Key points (from the simulation):**

- Total current rises to 11.97 A with `τ = 99.0 µs`; the 63.2 % point is at 98.5 µs.
- The 0.1 mH branch carries 99 % of the current; the 10 mH branch carries 1 %.
- Measured `L_eq ≈ 98.5 µH`, within 0.5 % of 99.0 µH.

---

## Addon reference — where the method comes from

| Sheet | Formula | Questions |
|---|---|---|
| Parallel Inductor Fast Interview Method (Method 2) | `L_eq = L_small / (1 + 1/k)`, `k = L_large / L_small` | A2.1 – A2.5 |

Each formula is an exact rewrite of `L1·L2 / (L1 + L2)`, the same algebra as the parallel resistor method in chapter A1 (with `1/L` playing the role of `1/R`). The simulation assumes no mutual coupling and a 1 Ω series test resistor.
