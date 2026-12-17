# Filters — Q&A

[← Back to README](../README.md)

Section references such as `[1] §6.2.1` point to the References at the end of the book.

## T6.1 Passive RC and LC Filters

## Question 1: You need a steeper 1 kHz lowpass, so you put two identical 1 kΩ/159 nF RC sections in series. What do you get at 1 kHz and at 100 kHz, and why isn't it simply the single-section response squared?

* **Source & Skill Tag:** [1] §6.2.1 Frequency response with RC filters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Far above the corner each RC section adds −20 dB/decade, so two sections give −40 dB/decade: about **−81 dB at 100 kHz** either way. But near the corner the second section **loads** the first: its 1 kΩ + 159 nF draws current from the first capacitor, so the first section no longer behaves like an unloaded RC. The unbuffered cascade is **−9.5 dB** at 1 kHz instead of the **−6.0 dB** you get when a buffer separates the sections (the product of two **−3.0 dB** responses). Either way the knee is soft: cascading identical RC poles can never give a flat passband with a sharp corner, which is why resonant (LC or active) filters exist. Practical fixes: buffer between sections, or scale the second section to a much higher impedance (×10).

* **2. Step-by-Step Calculation:**
1. One section: `f_c = 1/(2π × 1 kΩ × 159 nF) = 1 kHz`; at f_c `|H| = 1/√2` → **−3.0 dB** (simulated −3.01 dB).
2. Buffered: `H = (1/(1 + jf/f_c))²` → at f_c: −6.0 dB (simulated **−6.02 dB**).
3. Unbuffered: `H = 1/(1 + 3s + s²)` with s = jf/f_c → at f_c: `|1/(3j)|` = 1/3 → **−9.5 dB** (simulated −9.54 dB).
4. Far above: both → `(f_c/f)²` → at 100 kHz: −80 dB (simulated **−80.7** / **−80.5 dB**).
5. Impedance scaling: making the second section 10 kΩ + 15.9 nF reduces the loading to about 1 dB.

* **3. Tricky Points Top Companies Ask:**
- **"-3 dB per section" isn't how it works:** an n-section buffered RC is −3n dB at the single-section corner; to keep −3 dB at f_c each section must sit higher (Q6.5).
- **Phase:** two RC poles give −90° at f_c (unbuffered: −90° too, but at a different gain), useful for loop compensation.
- **Source and load impedances** are part of the first and last sections: a 1 kΩ source halves the first corner.
- **Ladder RC networks** (all equal) are the worst case; that's why passive RC filters are rarely more than two sections.
- **Lab:** a 10 MΩ scope probe doesn't load a 1 kΩ filter, but a 10 kΩ ADC input does.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Poles multiply only when the stages don't talk.**" Buffer or scale impedances ×10 between RC sections.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_1.svg)
KiCad source: `schematics/kicad/q6_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: one RC section, two unbuffered sections and two buffered sections](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_1.png)

**Key points (from the simulation):**

- At 1 kHz: **−3.0 dB** (one section), **−6.0 dB** (buffered pair), **−9.5 dB** (unbuffered pair).
- At 100 kHz: **−40 dB** (one section) vs **−81 dB** (two sections, 40 dB/decade).
- The unbuffered pair starts rolling off almost a decade below 1 kHz: a soft knee.

## Question 2: A 12 V, 200 kHz PWM stage feeds a 22 µH / 22 µF output filter to make 6 V. Why is the ripple tiny, yet the output rings for a long time after a load step at light load?

* **Source & Skill Tag:** [1] §6.2.2 Ideal performance with LC filters; §6.2.3A Sinewave from digital square wave | Power Electronics & BMS
* **1. Direct Answer:**
An LC lowpass falls at −40 dB/decade above its resonance `f_0 = 1/(2π√(LC)) = 7.2 kHz`, so the 200 kHz switching component is attenuated by about (200/7.2)² ≈ 770: the simulated ripple is only **24.6 mV p-p** at light load and **40.9 mV p-p** at 0.9 A. But an LC filter has no damping of its own: its damping comes from the load. With only 10 mA drawn (600 Ω load vs a characteristic impedance `√(L/C)` = **1 Ω**), Q is several hundred, and a load step from 10 mA to 0.9 A makes the output dip **0.73 V** and ring at **7.2 kHz** for many cycles. A real converter's control loop and output-capacitor ESR damp this; in an open-loop LC filter (class-D audio, PWM DAC) you add a damping network (series RC across C, or a resistor parallel to L).

* **2. Step-by-Step Calculation:**
1. `f_0 = 1/(2π√(22 µH × 22 µF)) = 7.23 kHz`; `Z_0 = √(L/C) = 1.00 Ω` (both from the simulation).
2. Inductor ripple current: `ΔI = (12 − 6) V × 2.5 µs/22 µH = 0.68 A p-p`.
3. Capacitor ripple: `ΔV ≈ ΔI/(8 f C) = 0.68/(8 × 200 kHz × 22 µF) ≈ 19 mV p-p` (simulated **24.6 / 40.9 mV**, including a little residual ringing and ESR).
4. Load step 0.89 A: initial dip ≈ `ΔI × Z_0 = 0.89 V` (less, because L already carries current) → simulated **0.73 V**.
5. Damping: Q ≈ R_load/Z_0 = 600 at light load (rings for hundreds of cycles), 6.7 at 6.67 Ω.

* **3. Tricky Points Top Companies Ask:**
- **The LC resonance is inside a converter's control loop:** it's the double pole that makes voltage-mode buck converters need Type III compensation.
- **Light load is the worst case** for an undamped filter; check transients at minimum load.
- **Ceramic output capacitors** have almost no ESR, so the zero that used to help stability disappears.
- **Class-D audio filters** must be damped or the speaker impedance peak (and its absence when unplugged) makes the response peak.
- **Inductor saturation** at the peak current (I_load + ΔI/2) collapses L and raises ripple.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**LC filters attenuate with (f/f_0)², and borrow their damping from the load.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_2.svg)
KiCad source: `schematics/kicad/q6_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: PWM LC output filter, load-step ringing and steady-state ripple at light and heavy load](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_2.png)

**Key points (from the simulation):**

- Switching ripple: **24.6 mV p-p** (600 Ω) and **40.9 mV p-p** (6.67 Ω) from a 12 V square wave.
- Load step 10 mA → 0.9 A: **0.73 V** dip and a long ring at **7.2 kHz**.
- `f_0 = 7.23 kHz`, `Z_0 = 1.00 Ω`.

## Question 3: A 1 kΩ + 100 nF RC lowpass should attenuate 200 MHz interference by 100 dB. On the spectrum analyser it only gives about 58 dB. Why?

* **Source & Skill Tag:** [1] §6.2.1A Degradation of ultimate attenuation: non-ideal components | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Real components stop being ideal at high frequency. The capacitor has series inductance (ESL, about 1 nH for an 0603 MLCC plus its vias) and ESR: above its self-resonance `1/(2π√(ESL·C)) ≈ 16 MHz` it behaves like an inductor, and its impedance rises again. The resistor has about 0.1 pF across it, which bypasses it at hundreds of MHz. The filter therefore reaches its best attenuation (**−94 dB**) at the capacitor's self-resonance and then gets worse: only **−58 dB** at 200 MHz instead of the ideal **−102 dB**. Fixes: use smaller/lower-ESL capacitors in parallel (and short, wide connections to the ground plane), add a ferrite bead or a second RC/LC stage, and keep input and output physically apart so they don't couple around the filter.

* **2. Step-by-Step Calculation:**
1. Ideal: `|H| ≈ 1/(2π f RC)`; at 200 MHz `1/(2π × 2×10⁸ × 10⁻⁴) = 8 × 10⁻⁶` → **−102 dB** (simulated −102.0 dB).
2. Self-resonance: `1/(2π√(1 nH × 100 nF)) = 15.9 MHz`; there `|Z_C| = ESR = 20 mΩ` → `20 mΩ/1 kΩ` → **−94 dB** (simulated −93.8 dB).
3. Above resonance: `|Z_C| ≈ 2π f × ESL`: at 200 MHz 1.26 Ω; and the resistor's 0.1 pF is 8 kΩ, so the series path is ~1 kΩ ∥ 8 kΩ.
4. `|H| ≈ 1.26/890 ≈ 1.4 × 10⁻³` → about −57 dB (simulated **−58.0 dB**).
5. Two capacitors (100 nF + 1 nF) in parallel push the minimum higher in frequency; a bead in series adds tens of ohms there.

* **3. Tricky Points Top Companies Ask:**
- **The capacitor's mounting inductance** (pads, vias, trace to the plane) often exceeds its own ESL; put vias right at the pads.
- **Parallel capacitors of different values** can create an anti-resonance between them; check the combined impedance.
- **Coupling around the filter** (input trace near output trace, or through a shared ground) limits attenuation regardless of the parts.
- **Measure with a VNA or spectrum analyser** in the real layout; datasheet impedance curves are for the bare part.
- **For RF interference, use a pi filter** (C–bead–C) with low-ESL feedthrough capacitors at enclosure walls.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Above self-resonance a capacitor is an inductor.**" Filters bottom out at the SRF.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_3.svg)
KiCad source: `schematics/kicad/q6_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: RC lowpass with ideal parts vs an MLCC with ESR and ESL and a resistor with parasitic capacitance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_3.png)

**Key points (from the simulation):**

- Up to 5 MHz the real and ideal filters agree (−70 dB).
- Best attenuation **−94 dB** at the 16 MHz self-resonance of the capacitor.
- At 200 MHz only **−58 dB**, versus **−102 dB** for ideal parts.

## Question 4: A 1 MHz 3-pole LC Butterworth filter designed for 50 Ω measures fine on the network analyser, but on the scope (1 MΩ input) it peaks by 4 dB. Driven from an op-amp it rolls off early. Why?

* **Source & Skill Tag:** [1] §6.2.2 Ideal performance with LC filters; §6.2.3 Several simple examples | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A passive LC filter's response depends on its terminations: the source and load resistances provide the damping that gives the Butterworth shape. Designed for 50 Ω in and 50 Ω out, it's flat to 700 kHz (**−0.48 dB**) and **−3.0 dB** at 1 MHz. With a 1 MΩ load the last capacitor is undamped and the response **peaks +3.8 dB** at 850 kHz. With a 0 Ω source (an op-amp output) the first capacitor is shorted out by the source, and the response is **−7.0 dB** at 1 MHz. So a passive filter must be terminated as designed: add a 50 Ω resistor at the scope (or use the scope's 50 Ω input), and put a 50 Ω series resistor after an op-amp. If the terminations can't be controlled, use an active filter instead.

* **2. Step-by-Step Calculation:**
1. Design (g = 1, 2, 1): `C = 1/(2π f_c R) = 3.18 nF`, `L = 2R/(2π f_c) = 15.9 µH`.
2. Correctly terminated: passband loss 6 dB (the 50 Ω/50 Ω divider, removed in the plot); −3 dB at 1 MHz (simulated **−3.01 dB**).
3. 1 MΩ load: the L–C3 pair resonates at `1/(2π√(15.9 µH × 3.18 nF)) = 708 kHz`, damped only by the source → peak **+3.76 dB** at 850 kHz (simulated, between sample points).
4. 0 Ω source: C1 is driven directly and does nothing; the L–C3 section alone with 50 Ω load gives **−7.0 dB** at 1 MHz (simulated −6.99 dB).
5. Rule: doubly terminated designs need both terminations within a few percent for ripple-free responses.

* **3. Tricky Points Top Companies Ask:**
- **"Filter calculators" assume specific terminations,** often equal source and load; singly terminated designs (source 0 Ω or load ∞) use different element values.
- **Cable capacitance** at the output acts as part of the last capacitor.
- **Active-filter alternative:** at audio frequencies, inductors are bulky and lossy; active filters don't care about the load (low output impedance).
- **Measurement artefact:** the analyser's 50 Ω ports were part of the design, which is why it looked perfect there.
- **Inductor Q** (winding resistance, core loss) also rounds the corner and reduces stopband depth.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**A passive filter's terminations are part of the filter.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_4.svg)
KiCad source: `schematics/kicad/q6_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 3-pole LC Butterworth with correct 50 Ω terminations, a 1 MΩ load and a 0 Ω source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_4.png)

**Key points (from the simulation):**

- Correct terminations: **−0.48 dB** at 700 kHz, **−3.0 dB** at 1 MHz, **−42 dB** at 5 MHz.
- 1 MΩ load: **+3.8 dB** peak near 850 kHz.
- 0 Ω source: **−7.0 dB** at 1 MHz (early roll-off).

## Question 5: Compare three buffered RC sections with a 3-pole LC Butterworth filter, both −3 dB at 1 kHz. How much better is the Butterworth at 2 kHz and 10 kHz, and what does it cost?

* **Source & Skill Tag:** [1] §6.2.1 Frequency response with RC filters; §6.2.2 Ideal performance with LC filters | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Both are 3rd-order, so both end up at −60 dB/decade, but they get there very differently. The RC cascade's three real poles must each sit at 1.96 kHz to give −3 dB at 1 kHz, so it droops early (**−1.6 dB** at 700 Hz) and has only **−9.3 dB** at 2 kHz and **−43 dB** at 10 kHz. The Butterworth's complex poles (from L–C resonance) keep the passband flat (**−0.5 dB** at 700 Hz) and then fall steeply: **−18.1 dB** at 2 kHz and **−60 dB** at 10 kHz. The cost: inductors (318 mH here is huge at 1 kHz with 1 kΩ terminations) and dependence on terminations; at low frequencies the same Butterworth response is made with op-amps (active filters, T6.2–T6.4).

* **2. Step-by-Step Calculation:**
1. RC section frequency for −3 dB overall: `f_s = f_c/√(2^(1/3) − 1) = 1.96 kHz`.
2. RC at 2 kHz: `3 × 10 log(1 + (2/1.96)²) = 9.3 dB` (simulated **−9.29 dB**); at 10 kHz: `3 × 10 log(1 + 26) = 43 dB` (simulated −42.94 dB).
3. Butterworth: `|H| = 1/√(1 + (f/f_c)^6)`: 2 kHz → `10 log(65) = 18.1 dB` (simulated **−18.13 dB**); 10 kHz → **−60.0 dB**.
4. Passband at 700 Hz: RC **−1.56 dB**, Butterworth **−0.48 dB** (simulated).
5. LC values: `C = 1/(2π × 1 kHz × 1 kΩ) = 159 nF`, `L = 2 × 1 kΩ/(2π × 1 kHz) = 318 mH`.

* **3. Tricky Points Top Companies Ask:**
- **Order sets the final slope; pole Q sets the knee.** Real poles (Q = 0.5) can't make a sharp knee.
- **Same order, different shapes:** Butterworth, Chebyshev and Bessel are just different pole placements (T6.3).
- **Anti-alias filters** need the steep knee: the RC cascade wastes a factor of 2–3 in sample rate.
- **Impedance scaling:** at RF the same Butterworth with 50 Ω uses nH and pF parts, which is why LC filters dominate there.
- **Group delay:** the RC cascade has gentler phase, so its step response doesn't overshoot (like a Bessel).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**RC poles droop, resonant poles corner.**" Same order, much sharper knee.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_5.svg)
KiCad source: `schematics/kicad/q6_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: three buffered RC sections vs a 3-pole LC Butterworth with the same −3 dB frequency](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_5.png)

**Key points (from the simulation):**

- 700 Hz: RC **−1.6 dB**, Butterworth **−0.5 dB**.
- 2 kHz: RC **−9.3 dB**, Butterworth **−18.1 dB**.
- 10 kHz: RC **−43 dB**, Butterworth **−60 dB**.

## Topic reference — T6.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §6.2.1 | Frequency response with RC filters (A. degradation of ultimate attenuation) | 391–393 | Q6.1, Q6.3, Q6.5 |
| §6.2.2 | Ideal performance with LC filters | 393 | Q6.2, Q6.4, Q6.5 |
| §6.2.3 | Several simple examples (sinewave from square wave, anti-alias filter) | 393–396 | Q6.2, Q6.4 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T6.2 Active Filters Overview; Key Performance Criteria

## Question 6: At 1.6 kHz a 0.1 H inductor is big, heavy and lossy. How does an op-amp gyrator make one from a 10 nF capacitor, and how well does it work in a parallel resonant circuit?

* **Source & Skill Tag:** [1] §6.2.4C Gyrator; §6.2.4A Negative-impedance converter, gyrator, and generalized impedance converter | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
A gyrator inverts impedance: it makes a capacitor look like an inductor. In the one-op-amp version, the input node drives a capacitor C into a resistor R to ground; a follower copies the voltage across R and feeds it back to the input through a small resistor R_L. At low frequency the input looks like R_L; as frequency rises the follower's output tracks the input more closely and less current flows, exactly like an inductor: `Z_in ≈ R_L + jω·R_L·R·C`. With R_L = 100 Ω, R = 100 kΩ and C = 10 nF that's **0.1 H** with 100 Ω of series resistance. In parallel with 100 nF it resonates at **1.59 kHz**, peaking at **−6.4 dB** versus **−6.0 dB** for a real 0.1 H coil with the same 100 Ω winding resistance; the rest of the response matches within a few tenths of a dB. Limits: one end must be grounded, the op-amp's swing and bandwidth limit current and frequency, and the noise is higher than a real inductor's.

* **2. Step-by-Step Calculation:**
1. Simulated inductance: `L = R_L × R × C = 100 Ω × 100 kΩ × 10 nF = 0.1 H`.
2. Resonance with 100 nF: `f_0 = 1/(2π√(0.1 × 100 nF)) = 1.59 kHz`.
3. Tank Q from the 100 Ω series resistance: `Q = ω_0 L/R = 1000/100 = 10`; parallel equivalent `R_p = Q² × 100 Ω = 10 kΩ`.
4. Driven through 10 kΩ, the peak is `10k/(10k + 10k)` = −6.0 dB for the real coil (simulated **−5.99 dB**); the gyrator's extra loss (finite op-amp gain, the R in parallel) gives **−6.41 dB**.
5. Off resonance the two agree within 0.3 dB (e.g. −15.75 vs −15.78 dB at 1.2 kHz).

* **3. Tricky Points Top Companies Ask:**
- **Grounded only:** this gyrator simulates an inductor to ground; a floating inductor needs two gyrators or a GIC/FDNR circuit.
- **Signal level:** the follower must swing the voltage across R; large signals or currents saturate it.
- **Q is limited** by R_L (the "winding resistance") and op-amp bandwidth; high-Q tanks are better done with state-variable filters (T6.5).
- **Noise:** the op-amp and resistors add noise a real inductor doesn't have.
- **Uses:** audio graphic equalizers, telephone line circuits, and anywhere a big low-frequency inductor would be impractical.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gyrator: L = R_L·R·C.**" 100 Ω × 100 kΩ × 10 nF = 0.1 H on a fingertip.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_6.svg)
KiCad source: `schematics/kicad/q6_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: parallel resonance with a real 0.1 H inductor vs an op-amp gyrator](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_6.png)

**Key points (from the simulation):**

- Resonance at **1.59 kHz** in both cases.
- Peak **−6.0 dB** (real coil) vs **−6.4 dB** (gyrator).
- Away from resonance the curves overlap within 0.3 dB.

## Question 7: A BMS filters its current measurement with a 1 kHz 2-pole filter before an overcurrent comparator set at 10 A. A perfectly legal 9.5 A load step trips it. Which filter type causes this, and which should be used?

* **Source & Skill Tag:** [1] §6.2.5B Key filter performance criteria: time domain | Power Electronics & BMS
* **1. Direct Answer:**
Filters with a sharp frequency response pay for it in the time domain: their step response overshoots. With the same −3 dB frequency, a 9.5 A step reads **9.54 A** peak through a Bessel filter (0.4 % overshoot), **9.91 A** through a Butterworth (4.3 %) and **10.88 A** through a 1 dB Chebyshev (14.6 %), which crosses the 10 A threshold and trips falsely. For protection and measurement paths that see steps, use a **Bessel** (or critically damped) filter: it has the best step response, at the cost of a softer cutoff. If you must keep a sharp filter, set the trip threshold above the worst overshoot, or add a short delay/qualification to the comparator.

* **2. Step-by-Step Calculation:**
1. Overshoot of a 2nd-order lowpass: `OS = exp(−π/√(4Q² − 1))`.
2. Bessel (Q = 0.577): **0.4 %** → 9.5 × 1.004 = **9.54 A** (simulated 9.541 A).
3. Butterworth (Q = 0.707): **4.3 %** → **9.91 A** (simulated 9.911 A).
4. Chebyshev 1 dB (Q = 0.957): `exp(−π/1.63) = 14.6 %` → **10.88 A** (simulated 10.884 A) → false trip.
5. Speed: time to 95 % is 473 / 467 / 352 µs: the Chebyshev is faster, but only because it overshoots.

* **3. Tricky Points Top Companies Ask:**
- **Same f_3dB, different delays:** Bessel has the most constant group delay; Chebyshev the least (T6.3).
- **Undershoot too:** after the overshoot, ringing can dip below the true value (an undervoltage comparator could false-trip on the way back).
- **Digital filters** (moving average, FIR) give exactly no overshoot and linear phase; often used after the ADC.
- **Slew-rate limits** in the op-amp add their own non-linear "overshoot" behaviour on big steps.
- **Comparator hysteresis** doesn't fix overshoot; it fixes noise around the threshold.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Sharp in frequency, ringing in time.**" Protection paths get a Bessel.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_7.svg)
KiCad source: `schematics/kicad/q6_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 9.5 A step through Bessel, Butterworth and Chebyshev 2-pole filters with a 10 A trip line](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_7.png)

**Key points (from the simulation):**

- Peaks: Bessel **9.54 A**, Butterworth **9.91 A**, Chebyshev **10.88 A**.
- Only the Chebyshev crosses the **10 A** trip line.
- Overshoot **0.4 / 4.3 / 14.6 %**, matching `exp(−π/√(4Q²−1))`.

## Question 8: A 1 kHz Sallen-Key lowpass should be −100 dB at 100 kHz, but measures only −66 dB there, and above 100 kHz the attenuation gets worse again. What's leaking?

* **Source & Skill Tag:** [1] §6.2.4E Sallen-and-Key filter; §6.2.5A Key filter performance criteria: frequency domain | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
In a unity-gain Sallen-Key lowpass the feedback capacitor C1 connects the middle node straight to the op-amp output. At high frequency C1 is a short, so the input signal flows through R1 and C1 **into the op-amp's output**, and what appears there depends on the op-amp's output impedance. With an ideal op-amp (zero output impedance at all frequencies) nothing leaks, and the response keeps falling at −40 dB/decade (−130 dB at 3 MHz). A real op-amp's loop gain falls with frequency, so its closed-loop output impedance rises toward its open-loop value (50 Ω here). The leak then sets a floor: best **−66 dB** at 100 kHz, rising to **−47 dB** at 3 MHz. Fixes: a faster op-amp, an RC lowpass after the active filter, or a multiple-feedback topology (whose stopband doesn't rely on the output impedance in the same way).

* **2. Step-by-Step Calculation:**
1. Design: R = 10 kΩ, Q = 0.707, f_0 = 1 kHz → `C1 = 2Q/(ω_0R) = 22.5 nF`, `C2 = 1/(2Qω_0R) = 11.3 nF`.
2. Ideal op-amp: −40 dB/decade → at 100 kHz −80 dB, at 3 MHz −130 dB (simulated −82.5 / −130.0 dB, slightly below because of the 1/(1+…) terms).
3. Real op-amp (GBW 1 MHz): loop gain at 100 kHz is 10, so the closed-loop output impedance is roughly `R_o/(1 + loop gain) ≈ 5 Ω`.
4. Leak: `≈ Z_out/R1 = 5 Ω/10 kΩ ≈ −66 dB` (simulated **−65.9 dB**).
5. At 3 MHz the loop gain is < 1 → Z_out ≈ 50 Ω → `50/10k` ≈ −46 dB (simulated **−46.6 dB**).

* **3. Tricky Points Top Companies Ask:**
- **"Stopband rebound"** is a classic Sallen-Key weakness in anti-alias and reconstruction filters; check the response well beyond the corner.
- **Layout coupling** (input near output) adds its own floor via stray capacitance.
- **Choose GBW ≥ 100 × f_0 × Q** as a rough rule for low-sensitivity active filters, and much more if the stopband matters.
- **A passive RC after the active stage** costs little and restores the high-frequency rejection.
- **ADC input:** the leaked signal can alias straight into the band of interest.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**At high frequency a Sallen-Key lowpass is only as good as the op-amp's output impedance.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_8.svg)
KiCad source: `schematics/kicad/q6_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 kHz Sallen-Key lowpass with an ideal op-amp vs a 1 MHz op-amp with 50 Ω output resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_8.png)

**Key points (from the simulation):**

- Ideal op-amp: keeps falling to **−130 dB** at 3 MHz.
- Real op-amp: best **−66 dB** at 100 kHz, then rises to **−47 dB** at 3 MHz.
- Up to 30 kHz the two are identical.

## Question 9: You have a 2-pole lowpass filter on the bench but no network analyser. How do you get its natural frequency and Q from a scope and a square wave?

* **Source & Skill Tag:** [1] §6.2.5 Key filter performance criteria (time domain) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Feed it a slow square wave (or a step) and look at the ringing. The **overshoot** depends only on the damping: `OS = exp(−πζ/√(1 − ζ²))`, so `ζ = −ln(OS)/√(π² + ln²(OS))` and `Q = 1/(2ζ)`. The **ring period** gives the damped frequency f_d, and `f_0 = f_d/√(1 − ζ²)`. For the simulated filter: overshoot **44.4 %** → ζ = **0.250**, **Q = 2.00**; ring period **1.033 ms** → f_d = **968 Hz** → **f_0 = 1000 Hz**, exactly the design values. This works for any underdamped 2nd-order system: control loops, power supplies, PLLs.

* **2. Step-by-Step Calculation:**
1. Measured overshoot: 0.444 → `ln(0.444) = −0.812`.
2. `ζ = 0.812/√(9.87 + 0.66) = 0.250` → `Q = 1/(2 × 0.25) = 2.00` (simulated).
3. Ring period between the first two peaks: 1.033 ms → `f_d = 968.5 Hz`.
4. `f_0 = 968.5/√(1 − 0.0625) = 1000.2 Hz` (simulated).
5. Cross-check: frequency response peak for Q = 2 is about `20 log(Q) = 6 dB` near f_0.

* **3. Tricky Points Top Companies Ask:**
- **Use a step much slower than the ringing** (square wave at f_0/10 or lower) so each edge settles before the next.
- **Small signals:** keep the step small enough that the op-amps don't slew-limit, or the ringing is distorted.
- **Q < 0.5 shows no overshoot;** then use the 10–90 % rise time instead.
- **Higher-order filters** ring with several frequencies; the method then gives an approximate dominant pair.
- **Probe ground leads** add their own ringing at tens of MHz; that's not the filter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Overshoot gives Q, ring period gives f_0.**" 44 % ≈ Q = 2, 16 % ≈ Q = 1, 4 % ≈ Q = 0.7.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_9.svg)
KiCad source: `schematics/kicad/q6_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: step response of a Q = 2, 1 kHz lowpass with overshoot and ring period marked](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_9.png)

**Key points (from the simulation):**

- Overshoot **44.4 %** → ζ = 0.250, **Q = 2.00**.
- Ring period **1.033 ms** → f_d = 968 Hz → **f_0 = 1000 Hz**.
- Both match the design (f_0 = 1 kHz, Q = 2).

## Question 10: A negative-impedance converter (NIC) can cancel a tank circuit's loss. What happens to the ring-down of a 10 kHz tank with −12 kΩ across its 10 kΩ loss, and with −9 kΩ?

* **Source & Skill Tag:** [1] §6.2.4B Negative-impedance converter | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
An NIC uses positive feedback to make its input look like a negative resistance: with an op-amp at gain +2 and a resistor R from the output back to its input, the input current flows the "wrong" way and `Z_in = −R`. In parallel with a tank whose loss is 10 kΩ, −12 kΩ leaves a net `10k ∥ (−12k) = +60 kΩ`: the tank's Q rises from **15.9** to **95.5** and it rings six times longer. With −9 kΩ the net resistance is **negative** (−90 kΩ): every cycle gains energy, the oscillation grows (**2.4 V after 3 ms**) until the op-amp's rails limit it. That's an oscillator: negative resistance exactly cancelling loss is the condition for oscillation (Barkhausen in another form, T7.2). Over-cancelling is the danger of Q-enhancement tricks.

* **2. Step-by-Step Calculation:**
1. Tank: L = 10 mH, C = 25.3 nF → f_0 = 10 kHz; `Q = R_p/(ω_0 L) = 10 kΩ/628 Ω = 15.9` (simulated **15.9** from the ring-down decrement).
2. NIC: op-amp gain 2 (10k/10k divider) and R_n from output to input: `I_in = (V − 2V)/R_n` → `Z_in = −R_n`.
3. −12 kΩ: `R_net = 10k × (−12k)/(10k − 12k) = 60 kΩ` → Q = 95.5 (simulated **95.5**).
4. −9 kΩ: `R_net = 10k × (−9k)/(1k) = −90 kΩ` → negative Q (simulated decrement gives **−143**): growing envelope.
5. Ring-down decrement: `Q = π/δ`, with δ the natural log of the ratio of successive peaks.

* **3. Tricky Points Top Companies Ask:**
- **NICs are conditionally stable:** they depend on which side has the lower impedance; swapping source and load can turn a filter into an oscillator.
- **Component drift** (±10 % in R_n or R_p) can push a Q-enhanced tank over the edge.
- **Amplitude control** is needed in any intentional negative-resistance oscillator (lamp, thermistor, AGC), otherwise it clips (T7.2).
- **Negative-resistance devices** (tunnel diodes, Gunn diodes, cross-coupled transistor pairs in LC VCOs) use the same principle.
- **Lab clue:** a filter whose Q changes with temperature or supply voltage may be relying on a marginal negative resistance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Negative R less than the loss: higher Q. More than the loss: an oscillator.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q6_10.svg)
KiCad source: `schematics/kicad/q6_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: tank ring-down alone, with −12 kΩ and with −9 kΩ from a negative-impedance converter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q6_10.png)

**Key points (from the simulation):**

- Tank alone: Q = **15.9**, the ringing is gone in about 1 ms.
- With −12 kΩ: Q = **95.5**, still ringing after 4 ms.
- With −9 kΩ: the amplitude grows instead of decaying (**2.4 V after 3 ms**).

## Topic reference — T6.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §6.2.4 | Enter active filters: an overview (NIC, gyrator, GIC, Sallen-and-Key) | 396–399 | Q6.6, Q6.8, Q6.10 |
| §6.2.5 | Key filter performance criteria (frequency domain, time domain) | 399–400 | Q6.7, Q6.8, Q6.9 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
