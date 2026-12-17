# Addon Chapter A1 — Parallel Resistors: Fast Interview Method — Q&A

This addon is separate from the study-plan handbook. It collects the fast calculation methods used in interviews. Chapter A1 covers the **fast method for two resistors in parallel**: `R_eq = R_small / (1 + 1/k)`, where `k = R_large / R_small`. Every number below was checked with exact fractions and with a Simscape simulation (12 V step, current sensors on the total and on each branch).

## Topic A1 — Parallel resistors: fast interview method (Method 2)

## Question A1.1: What is 47 kΩ in parallel with 10 kΩ, and how do you get it in one division?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
47 kΩ ∥ 10 kΩ = 8.246 kΩ. Take the smaller resistor (10 kΩ) as the base and divide it by `(1 + 1/k)`, where `k = 47 k / 10 k = 4.7`. The result is always just below the smaller resistor, so the 47 kΩ only adds a little conductance. The simulation shows 1.455 mA total for 12 V, which gives 12 V / 1.455 mA = 8.246 kΩ.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = R_large / R_small = 47 k / 10 k = 4.7`
2. Denominator: `1 + 1/k = 1 + 0.2128 = 1.2128`
3. Result: `R_eq = R_small / (1 + 1/k) = 10 k / 1.2128 = 8.246 kΩ`
4. Exact check: `47 k × 10 k / (47 k + 10 k) = 470 / 57 kΩ = 8.2456 kΩ`
5. Simulation check: `I_tot = 1.455 mA` (47 k branch 0.255 mA, 10 k branch 1.200 mA). `12 V / 1.455 mA = 8.246 kΩ`. Matches.

* **3. Tricky Points Top Companies Ask:**
- **The smaller resistor is the base:** the formula needs only one division and one addition, so pick the smaller resistor for `R_small`.
- **`k` is a ratio, not a product:** `1 + 1/k` is the same as `1 + R_small / R_large`, so it is easy to check by hand.
- **Sanity limit:** the answer must be smaller than the smallest resistor. An answer above 10 kΩ means a mistake.
- **Current splits inversely with resistance:** the 10 kΩ branch carries 1.200 mA, the 47 kΩ branch only 0.255 mA.
- **Do not quote more digits than the parts:** with 1 % resistors, 8.246 kΩ is good to about ±1 %.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Answer = smaller ÷ (1 + smaller/larger).**" Then check that it is below the smaller value.

* **5. Circuit Diagram:** ![KiCad schematic for Question A1.1](../diagrams/schematics/cA1_1.svg)
KiCad source: `schematics/kicad/cA1_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 12 V step, total and branch currents for 47 kΩ ∥ 10 kΩ](../diagrams/waveforms/cA1_1.png)

**Key points (from the simulation):**

- Source steps to 12.0 V at 0.5 ms; total current settles at 1.455 mA.
- 10 kΩ branch: 1.200 mA. 47 kΩ branch: 0.255 mA.
- `R_eq = 12.0 V / 1.455 mA = 8.246 kΩ`, the same as the formula.

---

## Question A1.2: A 1 MΩ meter input sits across a 47 kΩ node. What does the node really see, and how big is the error?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
1 MΩ ∥ 47 kΩ = 44.89 kΩ. The meter loads the node, so the node's resistance drops by about 4.5 %. The meter takes only 12 µA out of 267 µA, but that current is enough to move a high-impedance divider. Use the fast method to see the error in one line.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = 1 M / 47 k = 21.28`
2. Denominator: `1 + 1/k = 1.0470`
3. Result: `R_eq = 47 k / 1.0470 = 44.89 kΩ`
4. Error: `(47 − 44.89) / 47 = 4.5 %`
5. Simulation check: `I_tot = 0.267 mA`, of which `I_1M = 0.012 mA` (4.5 %). `12 V / 0.267 mA = 44.89 kΩ`. Matches.

* **3. Tricky Points Top Companies Ask:**
- **The meter is part of the circuit:** a 10 MΩ meter reduces the error to 0.5 %. A 1 MΩ meter costs about 4.5 % on a 47 kΩ node.
- **Error scales with the ratio:** the error is roughly `R_node / R_meter`. The 47 kΩ node gives 4.7 % when the meter is 1 MΩ.
- **Fix:** use a buffer (op-amp follower) in front of the node, or a higher-impedance meter.
- **Do not forget the source impedance:** the node resistance you measure is the parallel of the source and the meter, not the source alone.
- **Check with a second meter setting:** if the reading changes between 10 MΩ and 1 MΩ input modes, the node is high impedance and loading is the cause.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Loading error ≈ R_node / R_meter.**" For a 1 MΩ meter, every 47 kΩ of node resistance costs about 4.7 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question A1.2](../diagrams/schematics/cA1_2.svg)
KiCad source: `schematics/kicad/cA1_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 MΩ ∥ 47 kΩ, the 1 MΩ branch carries only 4.5 % of the total](../diagrams/waveforms/cA1_2.png)

**Key points (from the simulation):**

- Total current 0.267 mA; the 1 MΩ branch carries only 0.012 mA (4.5 %).
- `R_eq = 12.0 V / 0.2673 mA = 44.89 kΩ`.
- The small 47 kΩ branch carries 0.255 mA, so the big resistor barely matters.

---

## Question A1.3: Is 100 kΩ ∥ 1 kΩ about 1 kΩ or about 100 kΩ, and why does it matter for a pull-down?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
100 kΩ ∥ 1 kΩ = 0.990 kΩ. The small resistor sets the answer. For a pull-down, a 1 kΩ leg in parallel with 100 kΩ pulls the node almost as hard as a plain 1 kΩ, so the 100 kΩ is useless for limiting current into that leg.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = 100 k / 1 k = 100`
2. Denominator: `1 + 1/k = 1.0100`
3. Result: `R_eq = 1 k / 1.0100 = 0.990 kΩ`
4. Exact check: `100 k × 1 k / 101 k = 0.990 kΩ`
5. Simulation check: `I_tot = 12.120 mA` (1 kΩ branch 12.000 mA, 100 kΩ branch 0.120 mA). `12 V / 12.120 mA = 0.990 kΩ`. Matches.

* **3. Tricky Points Top Companies Ask:**
- **Large resistors are invisible in parallel:** a 100:1 ratio changes the result by only 1 %.
- **Power is the real limit:** the 1 kΩ leg dissipates 144 mW at 12 V (`V²/R = 144/1 k = 0.144 W`), so check the rating of the small resistor, not the big one.
- **Pull-down current:** the node pulls about 12 mA, which can overload a logic output that is rated for a few mA.
- **Do not assume the big resistor is "the value":** always compute `R_eq` before you size the part.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**When the ratio is 10 or more, the smaller resistor is the answer.**" The error is about `1 / k`.

* **5. Circuit Diagram:** ![KiCad schematic for Question A1.3](../diagrams/schematics/cA1_3.svg)
KiCad source: `schematics/kicad/cA1_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 100 kΩ ∥ 1 kΩ, the 1 kΩ branch carries almost all the current](../diagrams/waveforms/cA1_3.png)

**Key points (from the simulation):**

- Total current 12.120 mA; the 1 kΩ branch carries 12.000 mA.
- The 100 kΩ branch carries only 0.120 mA (1 %).
- `R_eq = 12.0 V / 12.120 mA = 0.990 kΩ`.

---

## Question A1.4: A 10 kΩ and a 2.2 kΩ resistor share a node. Is the answer "half the smaller one"?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | Power Electronics & BMS
* **1. Direct Answer:**
10 kΩ ∥ 2.2 kΩ = 1.803 kΩ. The shortcut "half the smaller one" gives 1.1 kΩ, which is 39 % too low. The fast method gives the exact value because `k = 4.55` is not large enough to ignore the correction. Use it for a cell-monitor bleed path where the wrong value would mis-set the balancing current.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = 10 k / 2.2 k = 4.55`
2. Denominator: `1 + 1/k = 1.2200`
3. Result: `R_eq = 2.2 k / 1.2200 = 1.803 kΩ`
4. Exact check: `10 k × 2.2 k / 12.2 k = 22 / 12.2 kΩ = 1.803 kΩ`
5. Simulation check: `I_tot = 6.655 mA` (10 kΩ branch 1.200 mA, 2.2 kΩ branch 5.455 mA). `12 V / 6.655 mA = 1.803 kΩ`. Matches.
6. Shortcut error: `(1.803 − 1.1) / 1.803 = 39 %` too low.

* **3. Tricky Points Top Companies Ask:**
- **"Half the smaller" only works for equal resistors:** with equal values, `k = 1` and `R_eq = R/2`. With unequal values, the correction is needed.
- **Equal resistors check:** `10 k ∥ 10 k = 5 k` (`k = 1`), which is the only case where the shortcut is exact.
- **Balancing current:** a wrong bleed value changes the cell-balance current, so do the calculation, not the shortcut.
- **Dissipation:** the 2.2 kΩ branch takes 5.455 mA; at 12 V it dissipates 65 mW.
- **Standard values:** the answer 1.803 kΩ is not a standard E-series value. Choose 1.8 kΩ (about 0.2 % from this result) or measure the real parts.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Shortcut = half is only for equal resistors.** Otherwise use the ratio."

* **5. Circuit Diagram:** ![KiCad schematic for Question A1.4](../diagrams/schematics/cA1_4.svg)
KiCad source: `schematics/kicad/cA1_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 10 kΩ ∥ 2.2 kΩ, the shortcut would give 1.1 kΩ](../diagrams/waveforms/cA1_4.png)

**Key points (from the simulation):**

- Total current 6.655 mA; 2.2 kΩ branch 5.455 mA, 10 kΩ branch 1.200 mA.
- `R_eq = 12.0 V / 6.655 mA = 1.803 kΩ`.
- "Half the smaller one" gives 1.1 kΩ, which is 39 % low.

---

## Question A1.5: A 1 MΩ leakage path sits across a 10 kΩ load. Does it matter on a PCB?

* **Source & Skill Tag:** Calculation addon, fast method (Method 2) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
1 MΩ ∥ 10 kΩ = 9.901 kΩ. A 1 MΩ leakage path changes the 10 kΩ load by only 1 %. A leakage path of 1 MΩ is harmless for a 10 kΩ node, but on a high-impedance node (for example 1 MΩ or more) the same leakage would dominate, so the ratio decides.

* **2. Step-by-Step Calculation:**
1. Ratio: `k = 1 M / 10 k = 100`
2. Denominator: `1 + 1/k = 1.0100`
3. Result: `R_eq = 10 k / 1.0100 = 9.901 kΩ`
4. Error: `(10 − 9.901) / 10 = 0.99 %`
5. Simulation check: `I_tot = 1.212 mA` (10 kΩ branch 1.200 mA, 1 MΩ branch 0.012 mA). `12 V / 1.212 mA = 9.901 kΩ`. Matches.

* **3. Tricky Points Top Companies Ask:**
- **Leakage scales with voltage:** surface leakage on a PCB can be far below 1 MΩ with humidity or flux residue; measure it before you assume it is large.
- **Ratio rule:** a parallel leakage path matters when it is less than about 10× the node resistance. For a 10 kΩ node, 1 MΩ is 100× and can be ignored.
- **High-impedance nodes:** for a 1 MΩ node, a 10 MΩ leak is only 10× and costs about 9 %.
- **Guard rings:** a guard ring at the node's potential removes surface leakage.
- **Check the unit:** 1 MΩ vs 1 MΩ/V meters, and the "M" unit prefix are easily mistaken.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Ignore a parallel path that is 100× the node; worry below 10×.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question A1.5](../diagrams/schematics/cA1_5.svg)
KiCad source: `schematics/kicad/cA1_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 MΩ ∥ 10 kΩ, the 1 MΩ leakage path is only 1 % of the total current](../diagrams/waveforms/cA1_5.png)

**Key points (from the simulation):**

- Total current 1.212 mA; the 1 MΩ leakage path carries only 0.012 mA (1 %).
- `R_eq = 12.0 V / 1.212 mA = 9.901 kΩ`.
- Ratio 100:1 gives a 1 % error, so the leakage can be ignored at this node.

---

## Addon reference — where the method comes from

| Sheet | Formula | Questions |
|---|---|---|
| Parallel Resistor Fast Interview Method (Method 2) | `R_eq = R_small / (1 + 1/k)`, `k = R_large / R_small` | A1.1 – A1.5 |

Each formula is an exact rewrite of `R_L·R_S / (R_L + R_S)`, with `R_S / (1 + R_S/R_L)` as the algebra behind it.
