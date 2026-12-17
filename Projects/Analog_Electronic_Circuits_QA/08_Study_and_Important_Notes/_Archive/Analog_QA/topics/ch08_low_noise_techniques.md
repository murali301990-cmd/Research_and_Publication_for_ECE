# Low-Noise Techniques — Q&A

## T8.1 Noise Types: Johnson, Shot, 1/f, Burst and Interference

## Question 1: What is the Johnson noise of a 10 kΩ resistor at room temperature, how much do you see in a 10 kHz bandwidth, and how does it scale from 100 Ω to 1 MΩ?

* **Source & Skill Tag:** [1] §8.1.1 Johnson (Nyquist) noise (Figures 8.1, 8.2) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Any resistor at temperature T produces an open-circuit noise voltage with a flat ("white") spectral density `e_n = √(4kTR)`. At 25 °C, 4kT = 1.65 × 10⁻²⁰ J, so a 10 kΩ resistor gives **12.8 nV/√Hz**. Noise adds as power, so the rms value grows with the square root of the bandwidth: in 10 kHz, `12.8 nV × √10 000 = 1.28 µV rms`. The amplitude follows a Gaussian distribution, so a scope sees about 6× the rms as peak-to-peak. The noise scales as √R: 100 Ω gives 1.28 nV/√Hz, 1 MΩ gives 128 nV/√Hz. In the Simscape model (resistor = noiseless R + white noise source, 10 kHz noise bandwidth) the five resistors read **0.128, 0.406, 1.29, 4.05 and 12.9 µV rms**, all within 0.5 % of `√(4kTRB)`. Practical fix: keep resistances low in the signal path and limit the bandwidth to what the signal needs.

* **2. Step-by-Step Calculation:**
1. `4kT = 4 × 1.381 × 10⁻²³ × 298 K = 1.65 × 10⁻²⁰ J`.
2. `e_n = √(1.65 × 10⁻²⁰ × 10⁴) = 12.8 nV/√Hz` (Simscape: 12.89 nV/√Hz).
3. `v_rms = e_n √B = 12.8 nV × √10⁴ = 1.28 µV` (Simscape: 1.29 µV).
4. Scaling: ×100 in R → ×10 in noise: 100 Ω → 0.128 µV, 1 MΩ → 12.8 µV (Simscape 12.86 µV).
5. Peak-to-peak: in 20 ms windows (200 independent samples) the Simscape p-p averages 7.6 µV = **5.9 × rms**; over the whole 2 s record it reaches 11 µV = 8.5 × rms. The longer you watch, the bigger the p-p, because Gaussian tails are unbounded.
6. Short-circuit noise current is the Norton equivalent: `i_n = √(4kT/R)` = 1.28 pA/√Hz for 10 kΩ.

* **3. Tricky Points Top Companies Ask:**
- **Noise is not "from the current":** Johnson noise is there with no current flowing at all. Only the temperature and the resistance matter (excess noise from current flow is a separate, resistor-type-dependent effect).
- **Add powers, not voltages:** two uncorrelated noises of 3 and 4 nV/√Hz give 5 nV/√Hz. That is why a source 3× larger than the others dominates the total.
- **Reactances are noiseless:** an ideal capacitor or inductor adds no noise, but an RC low-pass limits the bandwidth, so the total noise on C is `√(kT/C)`, independent of R (64 µV rms on 1 pF).
- **Peak-to-peak needs a probability:** quote "6.6 × rms is exceeded 0.1 % of the time" rather than a bare p-p number.
- **Cooling helps only as √T:** going from 300 K to 77 K reduces Johnson noise by only 2×.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 kΩ = 4 nV/√Hz; scale by √R.**" 10 kΩ ≈ 13 nV/√Hz, 1 MΩ ≈ 130 nV/√Hz; rms = density × √bandwidth.

* **5. Circuit Diagram:** ![KiCad schematic for Question 1](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_1.svg)
KiCad source: `schematics/kicad/q8_1.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Johnson noise trace, histogram and rms versus resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_1.png)

**Key points (from the simulation):**

- 10 kΩ: **1.29 µV rms** in 10 kHz (theory 1.28 µV), i.e. 12.89 nV/√Hz.
- The histogram is Gaussian with σ equal to the rms value.
- rms grows as √R: 0.128 µV (100 Ω) to 12.9 µV (1 MΩ), right on the √(4kTRB) line.
- p-p in a 20 ms scope window ≈ 5.9 × rms.

## Question 2: A photodiode delivers a 1 µA dc current into a 100 kΩ resistor. On the bench the noise is higher than the resistor's Johnson noise predicts. Why, and at what current does the extra noise take over?

* **Source & Skill Tag:** [1] §8.1.2 Shot noise, §8.1.1 Johnson noise | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A current made of individual charges arriving at random has **shot noise** `i_sh = √(2qI)`: 0.57 pA/√Hz at 1 µA. Flowing through 100 kΩ, that is 57 nV/√Hz, more than the resistor's own 40.6 nV/√Hz Johnson noise, so the total rises to √(57² + 40.6²) ≈ 70 nV/√Hz. In the Simscape model the measured densities are **40.6** (resistor alone), **44.2** (0.1 µA), **69.1** (1 µA) and **183** nV/√Hz (10 µA), matching the rss totals. The two are equal when the dc voltage across the resistor is `I·R = 2kT/q ≈ 51 mV` (0.51 µA here). So it is not a faulty part: above ~50 mV across the load resistor, the signal's own shot noise dominates, and no choice of resistor will remove it. That is the fundamental limit of a photodetector.

* **2. Step-by-Step Calculation:**
1. Shot noise: `i_sh = √(2 × 1.602 × 10⁻¹⁹ × 1 µA) = 0.566 pA/√Hz` → × 100 kΩ = 56.6 nV/√Hz.
2. Johnson noise of 100 kΩ: `√(4kTR) = 40.6 nV/√Hz`.
3. Total: `√(56.6² + 40.6²) = 69.7 nV/√Hz` (Simscape 69.1).
4. Ratio: shot²/Johnson² = `2qIR²/(4kTR) = I·R/(2kT/q)` → equal at I·R = 51.4 mV → I = 0.514 µA.
5. Signal-to-noise for the shot-limited case: `I/√(2qIB) = √(I/(2qB))` → at 1 µA in 10 kHz: 1 µA/57 pA = 85 dB. It improves only as √I.

* **3. Tricky Points Top Companies Ask:**
- **Shot noise needs independent carriers:** current through a metallic resistor is smoothed (no full shot noise); current crossing a junction (photodiode, BJT base, diode) shows it.
- **In a feedback current source, shot noise is reduced** by emitter degeneration (see Q8.14).
- **The DC voltage tells you who wins:** less than 50 mV across the load resistor → Johnson-limited; more → shot-limited. Raising R then improves SNR only as long as Johnson dominates.
- **Shot noise is white up to very high frequencies** (until the carrier transit time), so bandwidth limiting is the only cure.
- **Dark current has shot noise too:** a photodiode's leakage adds `√(2qI_dark)` even with no light.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**√(2qI): 0.57 pA/√Hz per √µA; shot beats Johnson above 50 mV across R.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 2](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_2.svg)
KiCad source: `schematics/kicad/q8_2.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: shot noise plus Johnson noise for 0 to 10 µA through 100 kΩ](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_2.png)

**Key points (from the simulation):**

- Resistor alone: **4.1 µV rms** in 10 kHz (40.6 nV/√Hz).
- 1 µA: **6.9 µV rms** (69 nV/√Hz); 10 µA: **18.3 µV rms** (183 nV/√Hz), now almost all shot noise.
- The crossover is at I·R = 2kT/q = 51 mV, i.e. 0.51 µA through 100 kΩ.

## Question 3: A BMS current-sense amplifier is specified at 10 nV/√Hz, but its 1/f corner is 100 Hz. What noise does it add in the 0.1–10 Hz band used for coulomb counting, and in a 1–10 kHz band?

* **Source & Skill Tag:** [1] §8.1.3 1/f noise (flicker noise) (Figures 8.3, 8.4), §8.1.5 Band-limited noise | Power Electronics & BMS
* **1. Direct Answer:**
Below its corner frequency f_c, the noise density rises as `e_n = e_w √(1 + f_c/f)`: the noise *power* per hertz goes as 1/f, so every decade holds the same noise power. In 0.1–10 Hz the white figure alone would predict `10 nV × √9.9 = 31 nV rms`, but the 1/f part dominates and the band holds about **217 nV rms** in theory. The Simscape model (white source plus a stack of RC sections with their own noise currents, which builds a 1/f spectrum) measures **210 nV rms**, with **1.49 µV p-p** of slow wander in 60 s. In 1–10 kHz the 1/f part hardly matters: **954 nV rms**, almost the 949 nV of the white noise alone. On a 100 µΩ shunt, 210 nV is about 2 mA of noise in the coulomb-counter band. Fix: use a zero-drift (chopper/auto-zero) amplifier, which has no 1/f region, for low-frequency current measurement.

* **2. Step-by-Step Calculation:**
1. Noise power density: `e_n² = e_w² (1 + f_c/f)`, e_w = 10 nV/√Hz, f_c = 100 Hz.
2. Integrate from f_L to f_H: `v² = e_w² [f_c ln(f_H/f_L) + (f_H − f_L)]`.
3. 0.1–10 Hz: `v² = 10⁻¹⁶ × (100 × ln 100 + 9.9) = 4.70 × 10⁻¹⁴` → **217 nV** (Simscape 210 nV).
4. 1–10 kHz: `v² = 10⁻¹⁶ × (100 × ln 10 + 9000) = 9.23 × 10⁻¹³` → **961 nV** (Simscape 954 nV).
5. Simscape density: 90.6 nV/√Hz at 1 Hz (theory 100), 36.8 at 10 Hz (33), 14.7 at 100 Hz (14.1), 10.8 at 1 kHz and 10.0 at 10 kHz.
6. Current error on a 100 µΩ shunt: `210 nV / 100 µΩ = 2.1 mA rms`.

* **3. Tricky Points Top Companies Ask:**
- **Equal noise per decade:** 0.1–1 Hz, 1–10 Hz and 10–100 Hz each contribute `e_w² f_c ln 10`. Extending a measurement to longer times always adds noise, slowly.
- **The datasheet "en at 1 kHz" hides the corner:** compare the 0.1–10 Hz p-p figure, not the 1 kHz density, for dc-precision work.
- **1/f looks like drift on a scope:** a 60 s window shows wandering, not hiss; people mistake it for thermal drift.
- **Carbon-composition and thick-film resistors add current-dependent 1/f "excess noise"**; metal-film and wirewound are much better at low frequency.
- **Chopper amplifiers move the signal above f_c** but add switching ripple and input-current spikes; filter accordingly.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Below the corner, every decade adds the same noise.**" For dc work, integrate 1/f; the white figure is only for the audio band and up.

* **5. Circuit Diagram:** ![KiCad schematic for Question 3](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_3.svg)
KiCad source: `schematics/kicad/q8_3.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1/f plus white noise spectrum and the 0.1-10 Hz band in time](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_3.png)

**Key points (from the simulation):**

- The simulated spectrum follows `10 nV √(1 + 100 Hz/f)` from 0.1 Hz to 30 kHz.
- 0.1–10 Hz: **210 nV rms** (white noise alone: 31 nV), 1.49 µV p-p in 60 s.
- 1–10 kHz: **954 nV rms**, essentially the white figure.

## Question 4: An amplifier's output occasionally jumps between two levels, about 0.5 mV apart at the output, at random times. What is this noise, how do you recognise it, and what do you do about it?

* **Source & Skill Tag:** [1] §8.1.4 Burst noise (Figures 8.5, 8.6) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
This is **burst ("popcorn") noise**: a random telegraph signal caused by a defect that traps and releases carriers, so the input offset switches between two (sometimes more) values at random. In the Simscape model, 5 µV input steps with a mean dwell of about 5 ms (428 transitions in 2 s) ride on 10 nV/√Hz white noise in a ×101 amplifier: the output shows clear **0.51 mV** steps. You recognise it by: (1) a **bimodal histogram** (two humps instead of one Gaussian); (2) a spectrum that is flat at low frequency and falls as **1/f²** above a corner `f = 1/(πτ)` ≈ 64 Hz; the input density is **217 nV/√Hz** at 10 Hz but only 18 nV/√Hz at 1 kHz. It is a part-quality problem: swap the part (another lot or vendor), choose devices from processes known to be clean, and screen critical parts at low frequency.

* **2. Step-by-Step Calculation:**
1. Output step: `101 × 5 µV = 0.505 mV`. White part: `101 × 10 nV × √10 kHz = 101 µV rms`, so the steps stand out 5× above the hiss.
2. Telegraph signal with mean dwell τ in each state: one-sided PSD `S(f) = (ΔV² τ/2) / (1 + (πfτ)²)`.
3. Low-frequency level: `√(ΔV² τ/2) = √((5 µV)² × 5 ms/2) = 250 nV/√Hz` (Simscape 217 nV/√Hz at 10 Hz; the simulated mean dwell was 4.67 ms).
4. Corner: `f = 1/(π × 5 ms) = 63.7 Hz`; above it, density falls 20 dB/decade; it reaches the 10 nV white floor near 1.6 kHz (Simscape: 18 nV/√Hz at 1 kHz, 10.5 at 5 kHz).

* **3. Tricky Points Top Companies Ask:**
- **Averaging doesn't fix it well:** the energy is at low frequency, so a long average still contains the slow steps.
- **It varies part to part:** two op-amps from the same reel can differ by 10×. Test several samples before trusting a "clean" result.
- **Looks like a cable or connector fault:** intermittent steps are often blamed on mechanics; a bimodal histogram with the input shorted proves it is the amplifier.
- **Lower bias current often makes it worse** in BJT stages; it is linked to surface defects and contamination.
- **It can appear only at some temperatures**, so test hot and cold.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Two humps in the histogram = popcorn.**" Gaussian noise has one hump; steps between levels make two.

* **5. Circuit Diagram:** ![KiCad schematic for Question 4](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_4.svg)
KiCad source: `schematics/kicad/q8_4.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: burst noise steps, bimodal histogram and Lorentzian spectrum](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_4.png)

**Key points (from the simulation):**

- The output shows **0.51 mV** steps at random times on top of 101 µV rms hiss.
- The histogram has two separate humps (bimodal).
- The spectrum is flat (≈ 217 nV/√Hz input) to ~64 Hz, then falls as 1/f² to the 10 nV/√Hz floor.

## Question 5: A 1 MΩ sensor input trace runs next to a mains (230 V, 50 Hz) track with about 1 pF of coupling. How much hum appears, why would a 10 kΩ input pick up 100× less, and what does a grounded guard or shield do?

* **Source & Skill Tag:** [1] §8.1.6 Interference, §8.16.1 Interfering signals (capacitive coupling) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The stray capacitance acts as a 3.2 GΩ impedance at 50 Hz, so it behaves like a **current source** of `2π × 50 × 1 pF × 230 V = 72 nA rms` into whatever impedance the node has. Into 1 MΩ that is **72 mV rms** of hum (Simscape: **72.26 mV**), far larger than any noise. The same current into 10 kΩ gives only **0.72 mV** (Simscape 0.7225 mV): capacitive pickup is proportional to the node impedance. A grounded guard trace, ground pour or shield between the two conductors diverts the coupled current to ground; leaving 1 % of the capacitance (0.01 pF) brings the 1 MΩ node down to **0.72 mV** too (Simscape 0.723 mV). Fixes in order: keep high-impedance nodes short and far from high-dv/dt or mains conductors, surround them with a grounded guard, lower the impedance where you can, and filter.

* **2. Step-by-Step Calculation:**
1. `X_C = 1/(2π × 50 Hz × 1 pF) = 3.18 GΩ` ≫ 1 MΩ, so the current is set by C alone.
2. `I = 230 V / 3.18 GΩ = 72.3 nA rms`.
3. `V = I × R`: 1 MΩ → 72.3 mV rms (102 mV peak); 10 kΩ → 0.723 mV.
4. Shield leaving 0.01 pF: `I = 0.723 nA` → 0.723 mV on 1 MΩ.
5. Johnson noise of 1 MΩ in a 25 kHz bandwidth is only 20 µV rms, about 3500× less than the unshielded hum.

* **3. Tricky Points Top Companies Ask:**
- **Electric (capacitive) coupling scales with impedance, magnetic coupling does not:** halving the node resistance halves capacitive hum; a loop-area problem stays the same (see Q8.44).
- **The shield must be connected to the circuit's reference** (usually at one point); a floating shield couples straight through.
- **Fast digital edges are worse than mains:** 3.3 V in 1 ns through 1 pF injects 3.3 mA spikes; guard rings matter more for dv/dt than for 50 Hz.
- **High-impedance inputs in hand-held probes** (pH, piezo, electrometer) need the full guard/shield treatment; a finger nearby adds picofarads.
- **Filtering after the fact can't remove 50 Hz in-band** from a 50 Hz-band signal; fix the coupling.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**1 pF to the mains = 72 nA = 72 mV on 1 MΩ.**" Capacitive pickup is a current; lower the impedance or shield the field.

* **5. Circuit Diagram:** ![KiCad schematic for Question 5](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_5.svg)
KiCad source: `schematics/kicad/q8_5.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 50 Hz pickup through 1 pF into 1 MΩ, 10 kΩ and a shielded node](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_5.png)

**Key points (from the simulation):**

- 1 MΩ node, 1 pF: **72.3 mV rms** of 50 Hz hum (102 mV peak).
- 10 kΩ node, same 1 pF: **0.72 mV rms**, 100× less.
- 1 MΩ node behind a grounded shield (0.01 pF left): **0.72 mV rms**.

## Topic reference — T8.1: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.1 | "Noise" (introduction) | 473–474 | background |
| §8.1.1 | Johnson (Nyquist) noise | 474–475 | Q8.1, Q8.2 |
| §8.1.2 | Shot noise | 475–476 | Q8.2 |
| §8.1.3 | 1/f noise (flicker noise) | 476–477 | Q8.3 |
| §8.1.4 | Burst noise | 477 | Q8.4 |
| §8.1.5 | Band-limited noise | 477–478 | Q8.3 |
| §8.1.6 | Interference | 478 | Q8.5 |
| §8.16.1 | Interfering signals | 579–582 | Q8.5 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.2 SNR, Noise Figure and Noise Temperature

## Question 6: A sensor delivers 2 µV rms at 100 Hz from a 5 kΩ source into an amplifier with 4 nV/√Hz of voltage noise. In a 1 kHz bandwidth, what is the SNR, and how much of it does the amplifier cost?

* **Source & Skill Tag:** [1] §8.2.1 Noise power density and bandwidth, §8.2.2 Signal-to-noise ratio | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Add the uncorrelated noise densities as powers: the source resistor gives `√(4kT·5 kΩ) = 9.07 nV/√Hz`, the amplifier 4 nV/√Hz, total **9.92 nV/√Hz**. Over 1 kHz that is `9.92 × √1000 = 314 nV rms`, so `SNR = 20 log(2 µV / 314 nV) = 16.1 dB`. With a noiseless amplifier it would be 16.8 dB, so this amplifier costs only **0.76 dB** (its noise figure at this source resistance). The Simscape model (sine + noisy 5 kΩ + 4 nV/√Hz source, 1 kHz noise bandwidth) measures **2.00 µV signal, 314.5 nV rms noise, SNR 16.07 dB**. Once the amplifier noise is well below the source's own Johnson noise, the only ways to improve SNR are a bigger signal or a narrower bandwidth.

* **2. Step-by-Step Calculation:**
1. Source noise: `√(1.65 × 10⁻²⁰ × 5000) = 9.07 nV/√Hz`.
2. Total: `√(9.07² + 4²) = 9.92 nV/√Hz`.
3. rms in 1 kHz: `9.92 nV × 31.6 = 314 nV` (Simscape 314.5 nV).
4. SNR: `20 log(2 µV/314 nV) = 16.1 dB` (Simscape 16.07 dB).
5. Source alone: `9.07 × 31.6 = 287 nV` → 16.8 dB (Simscape 287.9 nV, 16.83 dB). Difference = 0.76 dB.
6. Narrowing B to 10 Hz (e.g. a lock-in, T8.8) gains 10 log(100) = 20 dB.

* **3. Tricky Points Top Companies Ask:**
- **SNR in dB uses 20 log for voltages, 10 log for powers;** never mix them.
- **Quote the bandwidth with every SNR:** noise grows as √B, so an SNR without a bandwidth is meaningless.
- **The source's noise came with the signal:** the best possible amplifier cannot beat the source's own SNR.
- **rss, not sum:** 9.07 + 4 = 13 nV/√Hz would overstate the noise by 31 %.
- **Real "noise" also includes hum and spurs;** check the spectrum, not only the rms.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**An amplifier at half the source noise costs only 1 dB.**" Noise adds as power: 9 and 4 nV/√Hz make 9.9.

* **5. Circuit Diagram:** ![KiCad schematic for Question 6](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_6.svg)
KiCad source: `schematics/kicad/q8_6.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 2 µV signal in noise and its noise spectrum](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_6.png)

**Key points (from the simulation):**

- Signal 2.00 µV rms, noise **314.5 nV rms** in 1 kHz → **SNR 16.07 dB**.
- Source alone: 287.9 nV, SNR 16.83 dB; the amplifier costs 0.76 dB.
- The noise spectrum is flat at 9.92 nV/√Hz.

## Question 7: An amplifier has e_n = 4 nV/√Hz and i_n = 1 pA/√Hz. How does its noise figure vary with source resistance, where is it best, and why is it worse at both ends?

* **Source & Skill Tag:** [1] §8.2.3 Noise figure (Figure 8.7), §8.5.3 Noise resistance | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Noise figure compares the total input noise with the source's own Johnson noise: `NF = 10 log[1 + (e_n² + i_n²R_s²)/(4kTR_s)]`. At low R_s the fixed e_n swamps the tiny source noise; at high R_s the i_n·R_s term grows faster (∝ R_s) than the source noise (∝ √R_s). The minimum is at the **noise resistance** `R_s = e_n/i_n = 4 kΩ`, where both amplifier terms are equal. The Simscape model (noisy R_s plus 4 nV/√Hz and 1 pA/√Hz sources) gives **10.33 dB at 100 Ω, 3.07 dB at 1 kΩ, 1.76 dB at 4 kΩ, 3.55 dB at 20 kΩ and 8.56 dB at 100 kΩ**, within 0.06 dB of the formula. So choose (or transform to) an amplifier whose e_n/i_n is close to your source resistance.

* **2. Step-by-Step Calculation:**
1. `4kTR_s` at 4 kΩ: `1.65 × 10⁻²⁰ × 4000 = 6.59 × 10⁻¹⁷ V²/Hz` (8.1 nV/√Hz).
2. Amplifier at 4 kΩ: `e_n² + (i_nR_s)² = (16 + 16) × 10⁻¹⁸` → ratio 0.485 → NF = 10 log 1.485 = **1.72 dB** (Simscape 1.76 dB).
3. 100 Ω: source 1.28 nV/√Hz, amplifier 4.0 nV/√Hz → NF = 10 log(1 + 16/1.65) = 10.3 dB.
4. 100 kΩ: source 40.6 nV/√Hz, i_nR_s = 100 nV/√Hz → NF = 10 log(1 + 10 016/1650) = 8.5 dB.
5. In general `NF_min = 10 log(1 + 2e_ni_n/4kT)` at R_s = e_n/i_n (1.72 dB here).

* **3. Tricky Points Top Companies Ask:**
- **Don't add resistance to "improve" NF:** NF falls when you add series resistance, but the absolute noise (and SNR) gets worse. Optimise SNR, not NF.
- **NF depends on R_s, frequency and bias current;** a datasheet NF without them is meaningless.
- **Noise matching is not power matching:** the optimum R_s = e_n/i_n has nothing to do with the input resistance.
- **Transformers can move R_s to the optimum** (Q8.20); paralleled transistors lower e_n for low R_s (Q8.19).
- **Reactive sources** (piezo, capacitive sensors) have no Johnson noise of their own at most frequencies, so NF is the wrong metric; use total input noise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Best NF where e_n = i_n·R_s, i.e. R_s = e_n/i_n.**" Below it voltage noise wins; above it current noise wins.

* **5. Circuit Diagram:** ![KiCad schematic for Question 7](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_7.svg)
KiCad source: `schematics/kicad/q8_7.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input noise and noise figure versus source resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_7.png)

**Key points (from the simulation):**

- NF minimum **1.76 dB at 4 kΩ** (= e_n/i_n).
- 100 Ω: **10.33 dB** (e_n dominates); 100 kΩ: **8.56 dB** (i_n·R_s dominates).
- Total input noise at 100 kΩ: 108 nV/√Hz, versus 40.3 nV/√Hz from the source alone.

## Question 8: A receiver has a 1 dB noise-figure, 20 dB LNA and 6 dB of cable or filter loss somewhere in the 50 Ω chain. Does it matter whether the loss is before or after the LNA?

* **Source & Skill Tag:** [1] §8.2.3 Noise figure, §8.2.4 Noise temperature | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Yes, enormously. A matched resistive loss at room temperature has a noise factor equal to its loss (6 dB → F = 4), and a later stage's excess noise is divided by the gain ahead of it (Friis: `F = F₁ + (F₂ − 1)/G₁`). Loss **before** the LNA: `F = 4 + 0.26 × 4 = 5.0` → **7.0 dB**. Loss **after** the LNA: `F = 1.26 + 3/100 = 1.29` → **1.1 dB**. The Simscape model (noisy 50 Ω source, noisy pad resistors, LNA input noise, 20 dB available gain) gives **1.05 dB** for the LNA alone, **7.04 dB** with the pad first and **1.15 dB** with the pad after. Put the LNA as close to the antenna or sensor as possible and keep lossy cables, connectors, filters and switches after it.

* **2. Step-by-Step Calculation:**
1. 6 dB pad: loss L = 4 (power). At the source temperature its noise factor is F = L = 4.
2. LNA: NF 1 dB → F = 1.259; available gain 20 dB → G = 100.
3. Pad first: `F = 4 + (1.259 − 1) × 4 = 5.04` → **7.02 dB** (Simscape 7.04 dB).
4. LNA first: `F = 1.259 + (4 − 1)/100 = 1.289` → **1.10 dB** (Simscape 1.15 dB).
5. The bad order costs about 6 dB of SNR, as much as giving up three-quarters of the transmit power.

* **3. Tricky Points Top Companies Ask:**
- **Loss before the first gain stage adds to NF dB for dB** at room temperature.
- **PCB traces count:** a long lossy microstrip, a poor connector or an RF switch in front of the LNA costs NF one-for-one.
- **The second stage still matters if G₁ is low:** with only 6 dB of LNA gain, a 10 dB-NF mixer behind it would dominate.
- **Hot attenuators are noisier:** a lossy part's noise temperature is its physical temperature × (L − 1).
- **Preselect filters are a trade:** needed against blocking signals, but their insertion loss is pure NF.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Gain first, loss later.**" Every dB of loss in front of the LNA is a dB of noise figure.

* **5. Circuit Diagram:** ![KiCad schematic for Question 8](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_8.svg)
KiCad source: `schematics/kicad/q8_8.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: system noise figure for three orders of pad and LNA](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_8.png)

**Key points (from the simulation):**

- LNA alone: **1.05 dB**.
- 6 dB pad before the LNA: **7.04 dB** (Friis 7.02 dB).
- Pad after the LNA: **1.15 dB** (Friis 1.10 dB).

## Question 9: How do you measure the noise temperature of a very quiet amplifier without trusting any calibrated noise source? Explain the Y-factor method with a hot and a cold source resistor.

* **Source & Skill Tag:** [1] §8.2.4 Noise temperature (Figure 8.8), §8.12.3 Measurement with a noise source | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A resistor's noise power is proportional to its absolute temperature, so a resistor at two known temperatures is a calibrated noise source. Measure the total output noise power with the source resistor at room temperature (T_h = 296 K) and in liquid nitrogen (T_c = 77 K). The amplifier adds a fixed power that looks like extra temperature T_e: `P ∝ T_source + T_e`. The ratio `Y = P_hot/P_cold` gives `T_e = (T_h − Y·T_c)/(Y − 1)` with no need to know the gain. In the Simscape model (1 kΩ source at 23 °C and −196 °C, amplifier 1 nV/√Hz) the input densities are **4.17 and 2.29 nV/√Hz**, **Y = 3.32** (5.21 dB), so **T_e = 17.2 K** (true value 18.1 K), i.e. **NF = 0.25 dB**. Graphically, the two points on a power-versus-temperature line extrapolate to −T_e.

* **2. Step-by-Step Calculation:**
1. Amplifier noise as a temperature: `T_e = e_n²/(4kR_s) = (1 nV)²/(4 × 1.38 × 10⁻²³ × 1000) = 18.1 K`.
2. Expected Y: `(296 + 18.1)/(77 + 18.1) = 3.30`.
3. Simscape: Y = 3.321 → `T_e = (296.15 − 3.321 × 77.15)/(3.321 − 1) = 17.2 K`.
4. NF: `10 log(1 + 17.2/290) = 0.25 dB`.
5. Sensitivity: a 1 % error in Y gives about 3 K error in T_e here, so average long enough (the power estimate improves as 1/√(B·t)).

* **3. Tricky Points Top Companies Ask:**
- **Gain drops out:** only a ratio of two powers is needed, so the method is self-calibrating.
- **Use a true-rms detector and a defined bandwidth,** and stay linear; a clipping instrument underestimates P_hot.
- **Only the resistor may change temperature:** cold leads change the source resistance and add thermocouple EMFs.
- **Commercial noise sources** (calibrated avalanche diodes with an ENR rating) use the same Y-factor maths.
- **Noise temperature suits very quiet amplifiers:** 0.25 dB NF is hard to read; 17 K is not.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Hot over cold = Y; T_e = (T_h − Y T_c)/(Y − 1).**" Two temperatures, one ratio, no calibration.

* **5. Circuit Diagram:** ![KiCad schematic for Question 9](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_9.svg)
KiCad source: `schematics/kicad/q8_9.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: amplifier noise with the source hot and cold, and the Y-factor extrapolation](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_9.png)

**Key points (from the simulation):**

- Hot (296 K): **4.17 nV/√Hz**; cold (77 K): **2.29 nV/√Hz**.
- **Y = 3.32 (5.21 dB)** → **T_e = 17.2 K**, NF = 0.25 dB (true T_e 18.1 K).
- The power-versus-temperature line crosses zero at −T_e.

## Question 10: A 1 A load is measured with a 10 mΩ shunt and a ×50 amplifier with 50 nV/√Hz input noise. What is the noise figure, and what current resolution do you actually get in a 10 kHz bandwidth?

* **Source & Skill Tag:** [1] §8.2.3 Noise figure, §8.2.2 Signal-to-noise ratio | Power Electronics & BMS
* **1. Direct Answer:**
The shunt's Johnson noise is only `√(4kT × 0.01 Ω) = 12.8 pV/√Hz`, so the amplifier's 50 nV/√Hz dominates completely: **NF = 71.8 dB**. That number is correct but useless. What matters is current resolution: in 10 kHz the amplifier adds `50 nV × 100 = 5 µV rms` at the input (**250 µV rms** at the ×50 output), equal to **0.50 mA rms** of apparent current in the 10 mΩ shunt. The Simscape model reads exactly that: 0.5000 V dc output, 250.1 µV rms of noise (50.01 nV/√Hz input), 0.500 mA rms, SNR 66 dB at 1 A. To improve it: a larger shunt (more signal, more loss), a quieter amplifier, or less bandwidth (averaging).

* **2. Step-by-Step Calculation:**
1. Shunt noise: `√(1.65 × 10⁻²⁰ × 0.01) = 12.8 pV/√Hz` (Simscape 12.87 pV/√Hz).
2. NF: `20 log(50 nV/12.8 pV) = 71.8 dB`.
3. Input noise in 10 kHz: `50 nV × √10⁴ = 5 µV rms`; output ×50 = 250 µV rms (Simscape 250.1 µV).
4. As current: `5 µV / 10 mΩ = 0.50 mA rms`; signal at 1 A is 10 mV → SNR = 20 log(10 mV/5 µV) = 66 dB.
5. Averaging down to a 10 Hz bandwidth cuts the noise by √1000 → 16 µA rms.

* **3. Tricky Points Top Companies Ask:**
- **NF only makes sense for resistive sources near the amplifier's noise resistance;** for shunts, thermocouples and bridges quote input-referred noise and resolution.
- **Offset and drift matter more than noise for dc current;** use zero-drift amplifiers and Kelvin connections.
- **Ground currents in the sense lines** add far more than 13 pV/√Hz; route the sense pair as a tight differential pair from the shunt pads.
- **Switching ripple is not noise:** a converter's ripple in the shunt signal is deterministic; filter it or sample synchronously.
- **A bigger shunt costs power:** 10 mΩ at 10 A already dissipates 1 W.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**For low-ohm sources, forget NF: divide e_n√B by R_shunt.**" That is your current noise.

* **5. Circuit Diagram:** ![KiCad schematic for Question 10](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_10.svg)
KiCad source: `schematics/kicad/q8_10.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current-sense amplifier noise versus shunt Johnson noise](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_10.png)

**Key points (from the simulation):**

- Amplifier noise: **250 µV rms** at the output = **0.50 mA rms** of apparent current.
- Shunt Johnson noise alone: 0.064 µV rms at the output (12.8 pV/√Hz).
- NF = **71.8 dB**; SNR at 1 A = **66 dB** in 10 kHz.

## Topic reference — T8.2: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.2.1 | Noise power density and bandwidth | 479 | Q8.6 |
| §8.2.2 | Signal-to-noise ratio | 479 | Q8.6, Q8.10 |
| §8.2.3 | Noise figure | 479–480 | Q8.7, Q8.8, Q8.10 |
| §8.2.4 | Noise temperature | 480–481 | Q8.8, Q8.9 |
| §8.5.3 | Noise resistance | 494–495 | Q8.7 |
| §8.12.1 | Measurement without a noise source | 555–556 | background |
| §8.12.3 | Measurement with a noise source | 556–558 | Q8.9 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.3 BJT Amplifier Noise: e_n, i_n and Noise from NF Specifications

## Question 11: Where do a bipolar transistor's input voltage noise e_n and current noise i_n come from, and how do they change with collector current from 10 µA to 1 mA?

* **Source & Skill Tag:** [1] §8.3.1 Voltage noise, e_n, §8.3.2 Current noise i_n, §8.3.3 BJT voltage noise, revisited (Figures 8.9–8.14) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Two physical sources make up the BJT noise model. (1) The collector current has full **shot noise** `√(2qI_C)`; referred to the input through the transconductance g_m = I_C/V_T it becomes a voltage `√(2qI_C)·r_e = V_T√(2q/I_C)`, which **falls as 1/√I_C**. Added to it is the Johnson noise of the base spreading resistance r_bb′, which sets a floor (1.28 nV/√Hz for 100 Ω). (2) The base current's shot noise `i_n = √(2qI_B) = √(2qI_C/β)` **rises as √I_C**. The Simscape model (real NPN block, β = 100, plus explicit shot-noise current sources and a noisy r_bb′) gives **e_n = 4.59, 1.90, 1.38 nV/√Hz** and **i_n = 0.22, 0.58, 1.80 pA/√Hz** at 10 µA, 100 µA and 1 mA, close to the formulas (4.77/1.94/1.36 nV and 0.18/0.57/1.79 pA). So bias current is the knob that trades voltage noise against current noise.

* **2. Step-by-Step Calculation:**
1. `r_e = V_T/I_C`: 2.57 kΩ at 10 µA, 257 Ω at 100 µA, 25.7 Ω at 1 mA.
2. Shot part of e_n: `√(2qI_C)·r_e`: at 1 mA, `17.9 pA × 25.7 Ω = 0.46 nV/√Hz`; at 10 µA, `1.79 pA × 2.57 kΩ = 4.6 nV/√Hz`.
3. r_bb′ part: `√(4kT × 100 Ω) = 1.28 nV/√Hz`.
4. Total e_n: 1 mA → `√(0.46² + 1.28²) = 1.36 nV/√Hz` (Simscape 1.38); 10 µA → 4.77 (Simscape 4.59).
5. i_n: 1 mA → I_B = 10 µA → `√(2q × 10 µA) = 1.79 pA/√Hz` (Simscape 1.80); 10 µA → 0.18 pA/√Hz (Simscape 0.22).
6. Measurement: e_n with R_s = 0; i_n from the extra noise with R_s = 100 kΩ after subtracting e_n and the resistor's Johnson noise.

* **3. Tricky Points Top Companies Ask:**
- **e_n and i_n are partly correlated** (both come from the same carriers); for most work treat them as independent.
- **r_bb′ sets the floor at high current:** big low-r_bb′ transistors (power types, or many small ones in parallel) win for very low source resistances.
- **These are white-noise values;** both rise at low frequency (1/f), and i_n has its own corner that moves with current.
- **β matters for i_n:** a super-β device has lower i_n at the same I_C.
- **"Noise current" flows in the source resistance;** it only matters through i_n·R_s, which is why it dominates for high-impedance sources.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Raise I_C: e_n down by √, i_n up by √.**" At 1 mA a BJT gives about 0.5 nV/√Hz plus its r_bb′ noise, and 1.8 pA/√Hz.

* **5. Circuit Diagram:** ![KiCad schematic for Question 11](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_11.svg)
KiCad source: `schematics/kicad/q8_11.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: BJT e_n and i_n versus collector current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_11.png)

**Key points (from the simulation):**

- e_n: **4.59 → 1.90 → 1.38 nV/√Hz** from 10 µA to 1 mA, flattening at the 1.28 nV/√Hz r_bb′ floor.
- i_n: **0.22 → 0.58 → 1.80 pA/√Hz**, rising as √I_C.

## Question 12: A colleague "improved" a preamp for a 10 kΩ source by raising the input transistor's current from 25 µA to 1 mA to "get lower noise". The hiss got worse. Why, and what is the right current?

* **Source & Skill Tag:** [1] §8.3.1–8.3.3 BJT voltage and current noise, §8.4.6 When operating current is not your choice | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Lower e_n only helps if e_n dominates. With a 10 kΩ source, the transistor's current noise flows through the source resistance and produces i_n·R_s, which **grows** with I_C. The total input noise is lowest when `e_n ≈ i_n·R_s`, which happens at `I_C,opt = V_T·√β / R_s ≈ 26 µA` for β = 100. In the Simscape sweep (real NPN, noisy 10 kΩ source) the total input noise is **14.1 nV/√Hz (NF 0.79 dB) at 25 µA**, but **22.6 nV/√Hz (NF 4.92 dB) at 1 mA**: about 4 dB worse, which is exactly the extra hiss heard. Go back to about 25 µA (anything from ~5 to 100 µA stays within ~0.5 dB of the best).

* **2. Step-by-Step Calculation:**
1. Source noise: `√(4kT × 10 kΩ) = 12.8 nV/√Hz`.
2. At 1 mA: e_n = 1.36 nV/√Hz, `i_nR_s = 1.79 pA × 10 kΩ = 17.9 nV/√Hz` → total `√(12.8² + 17.9² + 1.36²) = 22.1 nV/√Hz` (Simscape 22.6), NF 4.7 dB (Simscape 4.92 dB).
3. Optimum: e_n (shot part) = i_nR_s → `V_T√(2q/I_C) = R_s√(2qI_C/β)` → `I_C = V_T√β/R_s = 25.7 mV × 10/10 kΩ = 25.7 µA`.
4. At 25 µA: e_n ≈ 3.1 nV/√Hz, i_nR_s ≈ 2.9 nV/√Hz → total 13.5 nV/√Hz (Simscape 14.1), NF 0.45 dB (Simscape 0.79 dB).
5. NF at the optimum ≈ `10 log(1 + 1/√β)` plus the small r_bb′ term.

* **3. Tricky Points Top Companies Ask:**
- **"More current = less noise" is only true for low source resistance.** Always ask what R_s is.
- **The optimum is broad:** a factor of 4 either side costs well under 1 dB, so bias for other needs (bandwidth, offset) once near it.
- **The fix you'd find on the bench:** short the input — if the hiss drops a lot, the source-resistance terms dominate and the current was the problem.
- **For very high R_s (>100 kΩ) a BJT can't win;** a JFET with femtoamp i_n is the right tool (T8.4).
- **β varies by device and temperature,** so the optimum moves; check at the extremes.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**I_C,opt = V_T√β/R_s — about 26 µA for 10 kΩ, 260 µA for 1 kΩ.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 12](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_12.svg)
KiCad source: `schematics/kicad/q8_12.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: total noise and NF versus collector current for a 10 kΩ source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_12.png)

**Key points (from the simulation):**

- 25 µA: **14.1 nV/√Hz, NF 0.79 dB** (the best of the points simulated).
- 1 mA: **22.6 nV/√Hz, NF 4.92 dB** — the "improvement" costs about 4 dB.
- 5 µA and 100 µA: NF 1.30 and 1.20 dB.

## Question 13: You use a loudspeaker (8 Ω) as a microphone with a BJT preamp at 10 mA. For EMC, someone adds a 100 Ω series resistor and a capacitor at the input. What does that do to the noise, and how would you build the front end instead?

* **Source & Skill Tag:** [1] §8.3.4 A simple design example: loudspeaker as microphone (Figure 8.19), §8.3.3 BJT voltage noise, revisited | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
An 8 Ω source has only 0.36 nV/√Hz of Johnson noise, so **every ohm in series with it counts**: a 100 Ω resistor alone contributes 1.28 nV/√Hz, 3.5× the source. With r_bb′ = 40 Ω the single BJT at 10 mA already gives about 0.9 nV/√Hz; the Simscape model measures **0.96 nV/√Hz (NF 8.5 dB)** without the resistor and **1.79 nV/√Hz (NF 13.9 dB)** with the 100 Ω EMI resistor, roughly 5 dB worse. A better front end: **four transistors in parallel** (r_bb′ effectively 10 Ω, collector shot noise halved) and an EMI filter of **10 Ω plus a ferrite bead** (which is nearly lossless at audio frequencies) and a capacitor: **0.89 nV/√Hz (NF 7.8 dB)**. Use beads, small resistors and capacitors to ground for RF filtering at low-impedance inputs, never a large series resistor.

* **2. Step-by-Step Calculation:**
1. Source: `√(4kT × 8 Ω) = 0.36 nV/√Hz`.
2. One BJT at 10 mA: shot part `V_T√(2q/10 mA) = 0.15 nV/√Hz`; r_bb′ `√(4kT × 40 Ω) = 0.81 nV/√Hz` → e_n ≈ 0.82 nV/√Hz; with the source: ≈ 0.90 nV/√Hz (Simscape 0.96).
3. Add 100 Ω: `√(4kT × 100) = 1.28 nV/√Hz` → total ≈ 1.68 nV/√Hz (Simscape 1.79).
4. Four in parallel: r_bb′/4 = 10 Ω → 0.41 nV/√Hz; shot part 0.07 nV/√Hz; plus 10 Ω filter 0.41 nV/√Hz → simple sum ≈ 0.71 nV/√Hz; Simscape 0.89 (the model also includes device series resistances and base-current noise flowing in r_bb′).
5. NF = 20 log(total/0.36 nV): 8.5, 13.9 and 7.8 dB.

* **3. Tricky Points Top Companies Ask:**
- **The EMC fix can quietly ruin the noise budget:** review every series part at a low-impedance input — connector contacts, PCB traces and switch resistance included.
- **A ferrite bead's resistance is frequency dependent:** near zero at audio, hundreds of ohms at 100 MHz, so it filters RF without audio-band Johnson noise.
- **Parallel transistors need current sharing:** small emitter resistors (or separate bias) are needed; keep them small and bypassed (§8.5.8).
- **Even then you cannot beat the source:** a transformer (Q8.20) raises the source impedance to suit the amplifier.
- **Input capacitance grows with N:** four transistors quadruple C_be; fine for audio, not for RF.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**For an 8 Ω source, 8 Ω of anything else doubles the noise power.**" Use beads, not resistors.

* **5. Circuit Diagram:** ![KiCad schematic for Question 13](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_13.svg)
KiCad source: `schematics/kicad/q8_13.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input noise of three 8 Ω microphone front ends](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_13.png)

**Key points (from the simulation):**

- One BJT: **0.96 nV/√Hz**, NF 8.5 dB.
- Plus a 100 Ω EMI resistor: **1.79 nV/√Hz**, NF 13.9 dB.
- Four BJTs + 10 Ω + bead: **0.89 nV/√Hz**, NF 7.8 dB.

## Question 14: A 1 mA BJT current sink biases a sensor (or drives a laser diode). How noisy is its output current, and how does an emitter resistor change it?

* **Source & Skill Tag:** [1] §8.3.5 Shot noise in current sources and emitter followers (Figures 8.20, 8.21) | Power Electronics & BMS
* **1. Direct Answer:**
Without degeneration the collector current carries the full shot noise of 1 mA, `√(2qI) = 17.9 pA/√Hz`. An emitter resistor R_E adds local feedback: any noise current that changes the emitter current changes V_E and is fought by the fixed base voltage. Once `I·R_E ≫ 2kT/q ≈ 51 mV`, the shot noise is suppressed and the output noise approaches the much smaller Johnson noise of R_E, `√(4kT/R_E)`. The Simscape model (real NPN, explicit collector shot-noise source, noisy R_E) gives **18.4 pA/√Hz (R_E = 0), 10.9 (100 Ω), 4.02 (1 kΩ) and 1.31 pA/√Hz (10 kΩ)**, matching theory within 3 %. So for a quiet bias or laser current, drop a volt or more across the emitter resistor (and filter the base reference voltage, whose noise appears as `e_ref/R_E`).

* **2. Step-by-Step Calculation:**
1. R_E = 0: `√(2q × 1 mA) = 17.9 pA/√Hz` (Simscape 18.4 at the actual 1.07 mA).
2. With R_E, the shot noise is divided by `(r_e + R_E)/r_e`, and R_E adds `√(4kT/R_E)·R_E/(r_e + R_E)`.
3. R_E = 100 Ω (r_e = 25.5 Ω): shot 17.9 × 25.5/125.5 = 3.6 pA; Johnson 12.8 × 0.80 = 10.2 pA → 10.9 pA/√Hz (Simscape 10.9).
4. R_E = 1 kΩ: Johnson `√(4kT/1 kΩ) = 4.07 pA` dominates → 3.98 pA/√Hz (Simscape 4.02).
5. R_E = 10 kΩ (9.9 V drop): 1.28 pA/√Hz (Simscape 1.31).
6. Equivalent rule: noise ≈ shot noise × `√(2V_T/(I·R_E))` when I·R_E ≫ 2V_T.

* **3. Tricky Points Top Companies Ask:**
- **An emitter follower does not suppress shot noise** of its load current; only feedback (degeneration, op-amp loops) does.
- **The reference sets the floor:** with R_E = 1 kΩ a 10 nV/√Hz reference adds 10 pA/√Hz — more than the transistor. Filter the base with an RC.
- **Headroom trade-off:** a big emitter drop costs compliance voltage, which is precious in battery-powered or laser drivers.
- **Op-amp current sources** behave like a huge R_E, but the sense resistor's Johnson noise and the op-amp's e_n/R_sense remain.
- **Laser drivers care about low-frequency noise** (wavelength and intensity wander), so 1/f noise of the reference and resistor matters too.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Drop more than 50 mV across R_E and shot noise gives way to √(4kT/R_E).**" A volt across R_E cuts it about 4×.

* **5. Circuit Diagram:** ![KiCad schematic for Question 14](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_14.svg)
KiCad source: `schematics/kicad/q8_14.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output noise current of a 1 mA BJT sink versus emitter resistor](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_14.png)

**Key points (from the simulation):**

- R_E = 0: **18.4 pA/√Hz**, full shot noise.
- R_E = 1 kΩ (1 V drop): **4.02 pA/√Hz**; R_E = 10 kΩ: **1.31 pA/√Hz**.
- The results follow `√(4kT/R_E)` once I·R_E ≫ 51 mV.

## Question 15: A transistor datasheet gives only noise-figure curves versus source resistance (no e_n or i_n). How do you extract e_n and i_n from them?

* **Source & Skill Tag:** [1] §8.4 Finding e_n from noise-figure specifications, §8.4.1–8.4.3 Steps 1–3 (Figures 8.22–8.25) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Use the two ends of the NF-versus-R_s curve. At **low R_s**, i_n·R_s is negligible, so `e_t² = NF_lin × 4kTR_s` gives `e_n² = e_t² − 4kTR_s`. At **high R_s**, i_n·R_s dominates, so `i_n = √(e_t² − 4kTR_s − e_n²)/R_s`. Check: the minimum should sit at `R_s = e_n/i_n`. The Simscape "datasheet" (NPN at 100 µA, NF simulated at 100 Ω … 1 MΩ) reads **5.31, 1.33, 1.20, 4.86 and 13.14 dB**; inverting the 100 Ω and 1 MΩ points gives **e_n = 1.99 nV/√Hz and i_n = 0.57 pA/√Hz** (model values 1.94 nV and 0.57 pA), an optimum source resistance of **3.5 kΩ** and NF_min = 0.56 dB. The rebuilt curve passes through all five points.

* **2. Step-by-Step Calculation:**
1. 100 Ω: NF 5.31 dB → `e_t = √(4kT × 100) × 10^(5.31/20) = 1.28 × 1.84 = 2.36 nV/√Hz` → `e_n = √(2.36² − 1.28²) = 1.99 nV/√Hz`.
2. 1 MΩ: NF 13.14 dB → `e_t = 128 nV × 4.54 = 582 nV/√Hz` → `i_n = √(582² − 128² − 2²) nV / 1 MΩ = 0.57 pA/√Hz`.
3. Optimum: `R_s = e_n/i_n = 1.99 nV / 0.57 pA = 3.5 kΩ`; `NF_min = 10 log(1 + 2e_ni_n/4kT) = 0.56 dB`.
4. Repeat at other currents (contour plots) to get e_n(I_C) and i_n(I_C); repeat at other frequencies for the 1/f behaviour.

* **3. Tricky Points Top Companies Ask:**
- **Pick the points where one term dominates;** in the middle both contribute and the inversion is ill-conditioned.
- **Wideband vs spot NF:** a wideband NF averages over the 1/f region; spot NF at a stated frequency is what you need for densities.
- **Datasheet NF assumes 290 K source temperature** and a resistive source; a cooled or reactive source changes the picture.
- **Read contours carefully:** a 1 dB reading error near NF = 1 dB is a 25 % error in excess noise.
- **Verify on the bench** with the Q8.33-style measurement (gain + rms meter) at two source resistors.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Low-R_s end gives e_n, high-R_s end gives i_n; the dip sits at e_n/i_n.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 15](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_15.svg)
KiCad source: `schematics/kicad/q8_15.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: NF points versus source resistance and the curve rebuilt from e_n and i_n](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_15.png)

**Key points (from the simulation):**

- NF: **5.31 dB** (100 Ω), **1.20 dB** (10 kΩ), **13.14 dB** (1 MΩ).
- Extracted **e_n = 1.99 nV/√Hz, i_n = 0.57 pA/√Hz**; optimum R_s = 3.5 kΩ, NF_min = 0.56 dB.

## Topic reference — T8.3: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.3.1 | Voltage noise, e_n | 481–483 | Q8.11, Q8.12 |
| §8.3.2 | Current noise i_n | 483–484 | Q8.11, Q8.12 |
| §8.3.3 | BJT voltage noise, revisited | 484–486 | Q8.11, Q8.13 |
| §8.3.4 | A simple design example: loudspeaker as microphone | 486–487 | Q8.13 |
| §8.3.5 | Shot noise in current sources and emitter followers | 487–489 | Q8.14 |
| §8.4.1–8.4.3 | Steps 1–3: NF versus I_C and R_s, getting to e_n | 489–491 | Q8.15 |
| §8.4.4–8.4.5 | The spectra of e_n and i_n | 491 | background |
| §8.4.6 | When operating current is not your choice | 491–492 | Q8.12 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.4 Low-Noise Design with BJTs and JFETs; the BJT–FET Shootout

## Question 16: For which source resistances should you choose a BJT input stage (e_n = 1 nV/√Hz, i_n = 1.8 pA/√Hz) and for which a JFET (e_n = 4 nV/√Hz, i_n = 5 fA/√Hz)?

* **Source & Skill Tag:** [1] §8.5.4 Charting comparative noise, §8.7 Charting the bipolar–FET shootout (Figures 8.33, 8.53) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Chart the total input noise `e_t = √(4kTR_s + e_n² + (i_nR_s)²)` against R_s for both. The BJT's low e_n wins at low source resistance; its large i_n·R_s loses badly at high resistance, where the JFET's femtoamp current noise makes it essentially noiseless (NF → 0 dB). The curves cross at about **2.1 kΩ**. The Simscape sweep (noisy R_s, both amplifier noise models) gives at **100 Ω: BJT 1.63, JFET 4.19 nV/√Hz**; at **10 kΩ: BJT 22.1, JFET 13.3 nV/√Hz**; at **1 MΩ: BJT 1808, JFET 129 nV/√Hz** (the source alone is 128 nV/√Hz). Rule: below ~1 kΩ use bipolar (or many paralleled JFETs), above ~10 kΩ use a JFET (or CMOS for the highest impedances).

* **2. Step-by-Step Calculation:**
1. 100 Ω: source 1.28 nV/√Hz. BJT: `√(1.28² + 1² + 0.18²) = 1.64` (Simscape 1.63). JFET: `√(1.28² + 4²) = 4.20` (Simscape 4.19).
2. 10 kΩ: source 12.8. BJT: `√(12.8² + 1 + 18²) = 22.1` (Simscape 22.07). JFET: `√(12.8² + 4²) = 13.4` (Simscape 13.34).
3. 1 MΩ: BJT i_nR_s = 1.8 µV/√Hz → 1808 nV/√Hz (NF 23 dB); JFET 129 nV/√Hz (NF 0.03 dB).
4. Crossover: `e_n,BJT² + (i_n,BJT R)² = e_n,JFET²` → `(1.8 pA·R)² ≈ 15 nV²` → R ≈ 2.1 kΩ.

* **3. Tricky Points Top Companies Ask:**
- **The source impedance decides, not the "lowest e_n" headline.** A 1 nV/√Hz op-amp on a 100 kΩ source is a poor choice.
- **Frequency matters:** JFET e_n has a higher 1/f corner and BJT i_n rises at low frequency, so redo the chart at your band.
- **Capacitive sources** (piezo, photodiode, electret) look like high impedance at low frequency: JFET or CMOS.
- **Paralleling N JFETs** divides e_n by √N (and multiplies capacitance and i_n by √N), extending the JFET's range downward.
- **Bias current is DC error too:** the BJT's microamp base current through 1 MΩ is volts of offset.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Low ohms, bipolar; high ohms, FET; they meet near e_n/i_n.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 16](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_16.svg)
KiCad source: `schematics/kicad/q8_16.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: total input noise of BJT and JFET stages versus source resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_16.png)

**Key points (from the simulation):**

- 100 Ω: BJT **1.63** vs JFET **4.19 nV/√Hz**.
- Crossover at **2.1 kΩ**.
- 1 MΩ: BJT **1808** vs JFET **129 nV/√Hz** (source 128 nV/√Hz).

## Question 17: A JFET-input amplifier reads a 10 GΩ sensor perfectly on the bench, but in the 85 °C environmental chamber the output shifts by 0.6 V and gets much noisier. What is happening?

* **Source & Skill Tag:** [1] §8.6.2 Current noise of JFETs (Figure 8.48), §8.6.5 Selecting low-noise JFETs | Lab Debugging & Bring-Up
* **1. Direct Answer:**
A JFET's input current is gate leakage of a reverse-biased junction, and it **doubles about every 10 °C**: 1 pA at 25 °C becomes 64 pA at 85 °C. That leakage flows through the 10 GΩ source, producing an offset `I_G·R_s` (10 mV → **0.64 V**), and its shot noise `√(2qI_G)` rises 8×: times 10 GΩ, from 5.7 to **45 µV/√Hz**, now well above the source's own Johnson noise (12.8 → 14.1 µV/√Hz). The Simscape model reads offsets of **0.01 V and 0.64 V** and total noise of **14.1 and 47.1 µV/√Hz** at 25 °C and 85 °C. Fixes: pick a lower-leakage input (small-geometry JFET or CMOS electrometer op-amp), keep the input stage cool and its drain-gate voltage low (impact-ionisation leakage rises with V_DG), guard the input, and specify leakage at the maximum temperature.

* **2. Step-by-Step Calculation:**
1. Leakage: `I_G(85 °C) = 1 pA × 2^((85 − 25)/10) = 64 pA`.
2. Offset: `64 pA × 10 GΩ = 0.64 V` (Simscape 0.64 V); at 25 °C: 10 mV.
3. Shot noise: `√(2q × 64 pA) = 4.5 fA/√Hz` → × 10 GΩ = 45.3 µV/√Hz; at 25 °C: 0.57 fA/√Hz → 5.7 µV/√Hz.
4. Source Johnson: `√(4kTR)` = 12.8 µV/√Hz at 298 K, 14.1 µV/√Hz at 358 K.
5. Totals: `√(12.8² + 5.7²) = 14.0` (Simscape 14.1) and `√(14.1² + 45.3²) = 47.4` (Simscape 47.1) µV/√Hz.

* **3. Tricky Points Top Companies Ask:**
- **Datasheet I_B is at 25 °C:** read the temperature graph; JFET and CMOS leakage both roughly double every 10 °C.
- **Self-heating counts:** a JFET op-amp dissipating 100 mW runs 10–20 °C above ambient, doubling or quadrupling its bias current.
- **PCB leakage can dominate:** 10¹² Ω of board leakage from a 5 V trace is 5 pA; use guard rings and clean, coated boards (Q8.45).
- **High V_DG raises JFET gate current** sharply (impact ionisation); a cascode keeps V_DG small.
- **Noise and offset both scale with R_s:** reducing the source impedance (if the sensor allows) helps both.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Leakage doubles every 10 °C: +60 °C = 64×.**" On a GΩ source that is volts of offset.

* **5. Circuit Diagram:** ![KiCad schematic for Question 17](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_17.svg)
KiCad source: `schematics/kicad/q8_17.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: JFET input offset and noise at 25 °C and 85 °C with a 10 GΩ source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_17.png)

**Key points (from the simulation):**

- Offset: **0.010 V** at 25 °C, **0.64 V** at 85 °C.
- Noise: **14.1 µV/√Hz** (Johnson-dominated) → **47.1 µV/√Hz** (gate shot noise dominated).

## Question 18: A coin-cell sensor node amplifies a 1 kΩ source. How much bias current should the BJT input stage get: 10 µA, 100 µA or 1 mA? Weigh noise against battery life.

* **Source & Skill Tag:** [1] §8.5.5 Low-noise design with BJTs: two examples, §8.5.7 A design example: 40¢ "lightning detector" preamp | Power Electronics & BMS
* **1. Direct Answer:**
For a 1 kΩ source the noise optimum is near `I_C = V_T√β/R_s ≈ 260 µA`, but it is broad. The Simscape model (real NPN, noisy 1 kΩ source) gives **6.29 nV/√Hz (NF 3.8 dB) at 10 µA, 4.73 nV/√Hz (NF 1.3 dB) at 100 µA and 4.91 nV/√Hz (NF 1.7 dB) at 1 mA**. Going from 100 µA to 1 mA *adds* noise and costs 10× the current: battery life on a 230 mAh CR2032 drops from **2300 h to 230 h**. Dropping to 10 µA gives 23 000 h at a 2.5 dB noise penalty. So 100 µA is the sensible choice here; if the signal allows, duty-cycle the front end (power it only while sampling) rather than starving it.

* **2. Step-by-Step Calculation:**
1. Source: `√(4kT × 1 kΩ) = 4.06 nV/√Hz`.
2. 100 µA: e_n ≈ 1.94 nV/√Hz, i_nR_s = 0.57 pA × 1 kΩ = 0.57 nV → total ≈ 4.54 nV/√Hz (Simscape 4.73), NF 1.3 dB.
3. 10 µA: e_n ≈ 4.8 nV/√Hz → total ≈ 6.3 nV/√Hz (Simscape 6.29), NF 3.8 dB.
4. 1 mA: e_n 1.36, i_nR_s 1.79 nV → total ≈ 4.7 nV/√Hz (Simscape 4.91), NF 1.7 dB.
5. Battery: `230 mAh / I`: 23 000 h (10 µA), 2300 h (100 µA), 230 h (1 mA); power at 3 V: 0.03, 0.3, 3 mW.

* **3. Tricky Points Top Companies Ask:**
- **Diminishing returns:** within a factor of ~3 of the optimum the noise barely changes; the current changes linearly.
- **Bandwidth also needs current:** f_T and slew rate fall at low I_C, so check the signal bandwidth before starving the stage.
- **Duty cycling** wins most: 1 % on-time at 100 µA averages 1 µA.
- **Bias resistor noise** (base divider, collector load) can dominate a micropower stage; scale it with the current.
- **Supply noise rejection** drops in micropower designs; filter the cell (a low-current RC or LDO).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bias near V_T√β/R_s, then stop: past the optimum, current buys noise and burns battery.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 18](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_18.svg)
KiCad source: `schematics/kicad/q8_18.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input noise and coin-cell life versus bias current](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_18.png)

**Key points (from the simulation):**

- 10 µA: **6.29 nV/√Hz**, 23 000 h.
- 100 µA: **4.73 nV/√Hz**, 2300 h (best noise of the three).
- 1 mA: **4.91 nV/√Hz**, only 230 h.

## Question 19: To lower noise, you parallel four input BJTs (40 mA total). Their V_BE values differ by up to ±6 mV. What happens to current sharing, how do emitter ballast resistors help, and what do they cost in noise and layout?

* **Source & Skill Tag:** [1] §8.5.8 Selecting a low-noise bipolar transistor (Figures 8.43, 8.44), §8.5.9 An extreme low-noise design challenge | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Collector current depends exponentially on V_BE (×2 per 18 mV), so with a common base and emitter, a 12 mV spread splits the current unevenly: the Simscape model (four NPN blocks with I_S set by ΔV_BE = −6, −2, +2, +6 mV, 40.4 mA total) gives **12.44 / 10.65 / 9.11 / 7.80 mA (max/min 1.60)**. Small emitter resistors add local feedback: **1 Ω** (10 mV drop) improves it to 1.40, **4.7 Ω** (47 mV) to **1.18**. The noise cost is small because the four ballast resistors appear in parallel: `√(4kT × 4.7/4) = 0.14 nV/√Hz`. Layout matters as much as the resistors: place the transistors close together and thermally coupled (common copper, matched orientation), keep ballast resistors at the emitters with short, equal traces, and choose matched pairs/quads where possible; otherwise the hottest device takes more current and gets hotter.

* **2. Step-by-Step Calculation:**
1. Unballasted ratio between the ±6 mV devices: `exp(12 mV/25.7 mV) = 1.60` (Simscape 1.60).
2. With R_E: each device's ΔV_BE is opposed by `ΔI·(r_e + R_E)`; r_e ≈ 2.6 Ω at 10 mA. Effective spread shrinks by ≈ r_e/(r_e + R_E).
3. 4.7 Ω: `2.6/(2.6 + 4.7) = 0.35` → ratio ≈ e^(0.35 × 0.467) = 1.18 (Simscape 1.18).
4. Noise: parallel ballast `4.7/4 = 1.2 Ω` → `√(4kT × 1.2 Ω) = 0.14 nV/√Hz`, small next to the 0.4 nV/√Hz r_bb′ terms.

* **3. Tricky Points Top Companies Ask:**
- **Thermal runaway:** V_BE falls 2 mV/°C; a hot device takes more current, so thermal coupling and ballast are both needed for power-level paralleling.
- **Bypass the ballast for AC if the noise matters** (but then DC sharing is still set by the resistors).
- **Matched monolithic quads** solve sharing with no ballast; discrete parts from one reel still vary by several mV.
- **Trace resistance is ballast too:** 10 mm of 0.25 mm trace in 35 µm copper is ~20 mΩ — unequal trace lengths cause unequal sharing at high current.
- **Base resistors** (instead of emitter) also help sharing and stop parasitic oscillation, but add r_bb′-like noise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Drop a few r_e across each ballast resistor (tens of mV) and parallel BJTs share.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 19](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_19.svg)
KiCad source: `schematics/kicad/q8_19.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: current sharing among four paralleled BJTs versus ballast resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_19.png)

**Key points (from the simulation):**

- No ballast: **12.44 to 7.80 mA**, max/min 1.60.
- 1 Ω each: max/min 1.40; 4.7 Ω each: **1.18**.
- Ballast noise (4.7 Ω, four in parallel): 0.14 nV/√Hz.

## Question 20: A 10 Ω source (a moving-coil pickup, a low-impedance sensor) feeds an amplifier with 2 nV/√Hz and 0.5 pA/√Hz. Why does a 1:10 step-up transformer improve the SNR by about 13 dB?

* **Source & Skill Tag:** [1] §8.5.6 Minimizing noise: BJTs, FETs, and transformers, §8.10 Signal transformers | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The 10 Ω source has only 0.41 nV/√Hz of Johnson noise, far below the amplifier's 2 nV/√Hz, so directly connected the amplifier dominates: **SNR 13.8 dB, NF 14.0 dB** for a 1 µV signal in 10 kHz (Simscape). A 1:N transformer multiplies the signal **and** the source noise by N and presents the source as N²R_s = 1 kΩ, close to this amplifier's optimum `e_n/i_n = 4 kΩ`. Now the source noise (4.06 nV/√Hz at the secondary) dominates the amplifier's 2 nV/√Hz. Simscape: signal gain **10.0**, noise **0.46 nV/√Hz referred to the source**, **SNR 26.8 dB, NF 1.0 dB** — a 13 dB improvement. Transformers are the classic noise-matching tool for very low source impedances, at the cost of bandwidth, size, magnetic pickup and low-frequency distortion.

* **2. Step-by-Step Calculation:**
1. Direct: `√(0.41² + 2² + (0.5 pA × 10 Ω)²) = 2.04 nV/√Hz` (Simscape 2.04) → in 10 kHz: 204 nV → SNR `20 log(1 µV/204 nV) = 13.8 dB`.
2. With 1:10: source seen as 1 kΩ: 4.06 nV/√Hz; signal 10 µV.
3. Amplifier: `√(2² + (0.5 pA × 1 kΩ)²) = 2.06 nV/√Hz`.
4. Total at the secondary: `√(4.06² + 2.06²) = 4.55 nV/√Hz` (Simscape 4.575) → referred to the source: 0.455 nV/√Hz.
5. SNR `20 log(10 µV/(4.55 nV × 100)) = 26.8 dB` (Simscape 26.79 dB); NF = `20 log(0.455/0.407) = 1.0 dB`.
6. Best turns ratio: `N = √(R_opt/R_s) = √(4000/10) ≈ 20`.

* **3. Tricky Points Top Companies Ask:**
- **The transformer adds no gain to SNR by itself** — it changes the impedance level so the amplifier's noise becomes negligible relative to the (stepped-up) source noise.
- **Winding resistance adds Johnson noise:** the primary's resistance must be well below the source resistance.
- **Magnetic shielding** (mu-metal cans) is essential; transformers pick up hum fields.
- **Bandwidth and phase** are limited by leakage inductance and winding capacitance, and at low frequency by magnetising inductance and core saturation.
- **Modern alternative:** many paralleled low-r_bb′ BJTs reach ~0.3–0.5 nV/√Hz without a transformer (Q8.13, Q8.19).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Step the source up until its noise beats the amplifier's: N ≈ √(R_opt/R_s).**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 20](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_20.svg)
KiCad source: `schematics/kicad/q8_20.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: 1 µV signal from 10 Ω, direct and through a 1:10 transformer](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_20.png)

**Key points (from the simulation):**

- Direct: noise **0.20 µV rms** in 10 kHz, **SNR 13.8 dB**, NF 14.0 dB.
- 1:10 transformer: signal ×10, **SNR 26.8 dB** (+13.0 dB), NF 1.0 dB.

## Topic reference — T8.4: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.5.4 | Charting comparative noise | 495 | Q8.16 |
| §8.5.5 | Low-noise design with BJTs: two examples | 495–496 | Q8.18 |
| §8.5.6 | Minimizing noise: BJTs, FETs, and transformers | 496–497 | Q8.20 |
| §8.5.7 | A design example: 40¢ "lightning detector" preamp | 497–500 | Q8.18 |
| §8.5.8 | Selecting a low-noise bipolar transistor | 500–505 | Q8.19 |
| §8.5.9 | An extreme low-noise design challenge | 505–509 | Q8.19 |
| §8.6.1 | Voltage noise of JFETs | 509–511 | background |
| §8.6.2 | Current noise of JFETs | 511–512 | Q8.17 |
| §8.6.5 | Selecting low-noise JFETs | 515–517 | Q8.17 |
| §8.7 | Charting the bipolar–FET shootout | 517–519 | Q8.16 |
| §8.7.1 | What about MOSFETs? | 519–520 | background |
| §8.10 | Signal transformers | 535–537 | Q8.20 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.5 Noise in Op-Amp and Feedback Circuits; Choosing a Low-Noise Op-Amp

## Question 21: A non-inverting ×101 stage (100 Ω / 10 kΩ) is driven from a 1 kΩ source using an op-amp with e_n = 3 nV/√Hz and i_n = 1 pA/√Hz. Build the input-referred noise budget and find which term to attack first.

* **Source & Skill Tag:** [1] §8.8 Noise in differential and feedback amplifiers, §8.9 Noise in operational amplifier circuits (Figure 8.55) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
Refer every source to the op-amp input and add powers. The op-amp's e_n is 3.00 nV/√Hz; the source resistor gives `√(4kT·1 kΩ) = 4.06 nV/√Hz`; the feedback network's R₁‖R₂ = 99 Ω gives 1.28 nV/√Hz; the current noise flows through the source resistance (1 pA × 1 kΩ = 1.00 nV) and through the feedback network (0.10 nV). The rss total is **5.30 nV/√Hz**, which the Simscape model confirms: **5.21 nV/√Hz** input-referred (527 nV/√Hz at the ×101 output, 52.7 µV rms in 10 kHz). The biggest term is the source itself (4.06 nV), then e_n (3.00 nV); the feedback resistors and i_n are minor. Attack order: you cannot improve the source, so the only meaningful move is a lower-e_n op-amp, and then only to about 4 nV total.

* **2. Step-by-Step Calculation:**
1. Gain: `1 + 10 kΩ/100 Ω = 101`. Feedback parallel resistance: `100 ∥ 10 k = 99 Ω`.
2. Johnson terms: `√(4kT × 1 kΩ) = 4.06 nV`; `√(4kT × 99 Ω) = 1.28 nV` (Simscape reproduces these: R_s 4.06, R₁∥R₂ 1.28).
3. Current terms: `i_nR_s = 1 pA × 1 kΩ = 1.00 nV`; `i_n(R₁∥R₂) = 0.10 nV`.
4. Total: `√(3² + 4.06² + 1.28² + 1² + 0.1²) = 5.30 nV/√Hz` (Simscape 5.21).
5. Output: `5.21 nV × 101 = 527 nV/√Hz`; in 10 kHz: `527 nV × 100 = 52.7 µV rms`.
6. Noise figure of the stage: `20 log(5.30/4.06) = 2.3 dB`.

* **3. Tricky Points Top Companies Ask:**
- **The inverting input sees the feedback network's resistance too:** making R₁/R₂ larger (to save power) adds Johnson noise and i_nR (Q8.22).
- **i_n appears at both inputs** and the two contributions don't cancel unless correlated (they aren't); just add powers.
- **Noise gain equals signal gain for a non-inverting stage** (101 here); for an inverting stage noise gain is 1 + R₂/R₁ and exceeds the signal gain by 1.
- **Don't forget bandwidth:** the output noise extends to the stage's −3 dB bandwidth, so use the noise-equivalent bandwidth (≈ 1.57 × f₃dB for a single pole), not the −3 dB figure, when computing rms.
- **Real op-amps have 1/f noise** below a corner; integrate it over the band of interest.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Refer everything to the input, square, add, square-root.**" Then attack the biggest term.

* **5. Circuit Diagram:** ![KiCad schematic for Question 21](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_21.svg)
KiCad source: `schematics/kicad/q8_21.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: noise spectrum and budget of a non-inverting x101 stage](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_21.png)

**Key points (from the simulation):**

- Input-referred noise: **5.21 nV/√Hz** (theory 5.30), flat across 20 Hz–40 kHz.
- Budget: source 4.06, op-amp e_n 3.00, R₁‖R₂ 1.28, i_nR_s 1.00, i_n(R₁‖R₂) 0.10 nV/√Hz.
- Output: 527 nV/√Hz, i.e. 52.7 µV rms in 10 kHz.

## Question 22: A gain-of-10 stage is built with 100 Ω / 900 Ω, 1 k / 9 k, 10 k / 90 k or 100 k / 900 k feedback. How does the choice change noise, loading and bandwidth?

* **Source & Skill Tag:** [1] §8.9 Noise in operational amplifier circuits, §8.8 Noise in differential and feedback amplifiers | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
The network sets three things at once. **Noise**: the feedback resistors' Johnson noise grows as √R and i_n flows through them as i_nR, so the input-referred noise rises from **3.24 nV/√Hz (100 Ω / 900 Ω)** to **5.10, 15.4 and 96.8 nV/√Hz** for 1 k, 10 k and 100 k networks (op-amp e_n alone is 3 nV/√Hz) — Simscape results, within 3 % of theory. **Output loading**: the network is a load on the op-amp, 1 mA at a 1 V output for 1 kΩ total (100 Ω + 900 Ω) down to 1 µA for 1 MΩ; a 100 Ω network would load an amplifier too much at 10 V. **Bandwidth and stability**: the parallel resistance and the input capacitance (5 pF assumed at the inverting input and PCB) create a pole: **354 MHz, 35 MHz, 3.5 MHz, 0.35 MHz** — the 100 k network puts a pole at 350 kHz, below the op-amp's gain crossover, so it needs a feedback capacitor for stability. A good compromise for a low-noise stage is R₁ ≈ 100 Ω–1 kΩ; use 10 k and up only when power or loading demands and noise isn't critical.

* **2. Step-by-Step Calculation:**
1. R₁∥R₂ = 0.9 R₁ for a 1:9 divider: 90 Ω, 900 Ω, 9 kΩ, 90 kΩ.
2. Input noise: `√(e_n² + 4kT·R_p + (i_nR_p)²)` with e_n = 3 nV, i_n = 1 pA: R_p = 90 Ω → 3.24 nV (Simscape 3.24); 900 Ω → 4.96 (5.10); 9 kΩ → 15.4 (15.4); 90 kΩ → 97.9 (96.8).
3. Load at 1 V output: `1 V/(10 R₁)`: 1 mA, 0.1 mA, 10 µA, 1 µA.
4. Pole: `f = 1/(2πR_pC)` with 5 pF: 354 MHz, 35.4 MHz, 3.54 MHz, 354 kHz.
5. Feedback capacitor to cancel the pole: `C_f ≈ √(C_in/(2πR₂ GBW))`-style choice (check the amplifier's data sheet); typically 1–5 pF for MΩ networks.

* **3. Tricky Points Top Companies Ask:**
- **High-value feedback resistors also pick up leakage and interference:** a 1 MΩ node is a high-impedance node (Q8.5); guard it.
- **Output swing and load drive**: a low-value network can limit the output swing or heat a small op-amp; check the data sheet's load rating.
- **Thermal noise isn't the only resistor noise:** carbon-composition and thick-film parts add current noise; use metal film in low-noise circuits.
- **Match to the source impedance:** with a 1 kΩ source, a 100 Ω / 900 Ω network is the right order of magnitude; a 100 kΩ network would swamp it.
- **Stability margin:** the inverting-input capacitance forms the pole above; every pF counts for MΩ networks.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Keep R₁∥R₂ well below the source resistance and well above what the output can drive.**" 100 Ω–1 kΩ for quiet, 10 kΩ+ for power savings.

* **5. Circuit Diagram:** ![KiCad schematic for Question 22](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_22.svg)
KiCad source: `schematics/kicad/q8_22.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input-referred noise of a gain-of-10 stage at four network impedance levels](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_22.png)

**Key points (from the simulation):**

- Input noise: **3.24, 5.10, 15.4, 96.8 nV/√Hz** for 100 Ω … 100 kΩ feedback (op-amp e_n 3 nV/√Hz).
- Load at 1 V output: 1 mA … 1 µA; 5 pF pole: 354 MHz … 0.35 MHz.

## Question 23: A 5 V rail from a switcher carries 20 mV p-p of 100 kHz ripple. An op-amp stage with ×10 gain and 40 dB PSRR at 100 kHz runs from it. How much ripple appears at the output, and what does a simple RC filter on the supply achieve?

* **Source & Skill Tag:** [1] §8.9.2 Power-supply rejection ratio, §8.15 Power-supply noise | Power Electronics & BMS
* **1. Direct Answer:**
PSRR refers supply disturbances to the input as an equivalent input offset: `v_in,eq = ΔV_supply/PSRR`, which the stage then amplifies. With 40 dB (a factor of 100) and 20 mV p-p of ripple, the equivalent input is 0.2 mV p-p, and the ×10 stage turns it into **2.00 mV p-p** at the output (Simscape: **2.001 mV p-p**) — larger than any other noise in the stage. A 10 Ω + 10 µF RC filter on the op-amp's supply (corner 1.6 kHz) knocks the ripple at the rail down to **0.52 mV p-p** and the output ripple to **0.15 mV p-p**. Remember that PSRR itself falls at high frequency (typically −20 dB/decade above a few hundred hertz for a general-purpose op-amp), so the 40 dB figure at 100 kHz is optimistic for many parts: check the PSRR-versus-frequency graph, filter the supply close to the op-amp, and add a decoupling capacitor at its pins.

* **2. Step-by-Step Calculation:**
1. PSRR 40 dB → `10⁻² = 1/100`.
2. Equivalent input: `20 mV p-p / 100 = 0.2 mV p-p`.
3. Output: `0.2 mV × 10 = 2.0 mV p-p` (Simscape 2.001 mV).
4. RC filter: `f_c = 1/(2π × 10 Ω × 10 µF) = 1.6 kHz`; at 100 kHz attenuation `≈ 1/(2π × 100 kHz × 10 Ω × 10 µF) = 1/63 `, so the rail ripple 20 mV → 0.3 mV (Simscape 0.52 mV with the capacitor ESR and the square-wave harmonics).
5. Output: `0.52 mV/100 × 10 = 0.05 mV` expected from the fundamental; Simscape 0.153 mV p-p because the square wave's edges contain higher harmonics where the model's high-pass-filtered PSRR is flat.

* **3. Tricky Points Top Companies Ask:**
- **PSRR is not constant:** it is highest at dc and falls with frequency; the high-frequency ripple of switchers is exactly where PSRR is weakest.
- **Switcher ripple includes spikes** (tens of MHz) that PSRR can't help; use ferrite beads and ceramic decoupling at the op-amp pins.
- **A 10 Ω series resistor costs dc drop:** 10 Ω × 5 mA = 50 mV; check headroom, or use an LC/ferrite filter or a post-regulator LDO (T9.3).
- **Capacitance multipliers** (T8.8) give much stronger rejection at low frequencies than RC.
- **Dual-supply parts have separate PSRR for + and −;** both matter.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Supply ripple ÷ PSRR × gain = output ripple.**" 40 dB is only 1 %.

* **5. Circuit Diagram:** ![KiCad schematic for Question 23](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_23.svg)
KiCad source: `schematics/kicad/q8_23.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: supply ripple and the resulting op-amp output ripple, with and without an RC supply filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_23.png)

**Key points (from the simulation):**

- Rail ripple 20 mV p-p → output **2.00 mV p-p** (40 dB PSRR, ×10).
- After 10 Ω + 10 µF: rail **0.52 mV p-p**, output **0.15 mV p-p**.

## Question 24: Datasheet A shows 2 nV/√Hz at 1 kHz with a 200 Hz 1/f corner. Datasheet B shows 6 nV/√Hz with a 2 Hz corner. Which is quieter for a 0.1–10 Hz sensor, and which for a 1–10 kHz audio band?

* **Source & Skill Tag:** [1] §8.9.1 Guide to Table 8.3 (Figures 8.62–8.64), §8.13.3 Op-amp "low-frequency noise" with asymmetric filter | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Integrate each spectrum `e_n² = e_w²(1 + f_c/f)` over your band. For **0.1–10 Hz** the 1/f term dominates: A gives **58 nV rms**, B only **25 nV rms** (Simscape; theory 61 and 26) — **B is more than twice as quiet**, even though its 1 kHz figure is 3× worse. For **1–10 kHz** the white term dominates: A gives **192 nV rms**, B **568 nV rms** (theory 195 and 569): **A is 3× quieter**. So "lowest e_n at 1 kHz" says nothing about dc-precision performance. Ask for the 0.1–10 Hz p-p noise (about 6.6 × rms: 0.39 µV for A, 0.17 µV for B) when working near dc, and the wideband figure when working at audio.

* **2. Step-by-Step Calculation:**
1. `v² = e_w² [f_c ln(f_H/f_L) + (f_H − f_L)]`.
2. A, 0.1–10 Hz: `(2 nV)² × (200 × 4.605 + 9.9) = 4 × 930.9 = 3724 nV²` → 61.0 nV (Simscape 58.3).
3. B, 0.1–10 Hz: `(6 nV)² × (2 × 4.605 + 9.9) = 36 × 19.1 = 688 nV²` → 26.2 nV (Simscape 25.3).
4. A, 1–10 kHz: `4 × (200 × 2.303 + 9000) = 4 × 9461 → 194.5 nV` (Simscape 192.5).
5. B, 1–10 kHz: `36 × (2 × 2.303 + 9000) → 569 nV` (Simscape 567.8).
6. Spot densities at 1 kHz from the simulation: A 2.19, B 5.52 nV/√Hz.

* **3. Tricky Points Top Companies Ask:**
- **The 1/f corner is the figure of merit for dc precision**, e_w for wideband work. Always ask for both.
- **The 0.1–10 Hz p-p figure** (a 10 s scope capture) is the standard comparison for precision amplifiers.
- **Auto-zero and chopper amplifiers** have no 1/f region but add switching artefacts around their clock frequency.
- **Temperature drift and thermocouple EMFs usually exceed 1/f noise** at these frequencies; keep the layout thermally symmetric.
- **Measurement artefacts:** a 0.1–10 Hz measurement needs shielding from air currents and a stable temperature.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Low corner for dc, low floor for audio.**" Integrate the spectrum over your band before comparing.

* **5. Circuit Diagram:** ![KiCad schematic for Question 24](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_24.svg)
KiCad source: `schematics/kicad/q8_24.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: noise spectra of two op-amps with different white levels and 1/f corners](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_24.png)

**Key points (from the simulation):**

- 0.1–10 Hz: **A 58 nV, B 25 nV** rms → B wins.
- 1–10 kHz: **A 192 nV, B 568 nV** rms → A wins.

## Question 25: An inverting summer adds 8 inputs through 10 kΩ resistors with a 10 kΩ feedback resistor and a 5 nV/√Hz op-amp. Why is the output noise 2.6× higher than for a single input, and how do you reduce it?

* **Source & Skill Tag:** [1] §8.9 Noise in operational amplifier circuits (Figure 8.56 inverting amplifier noise sources), §8.8 Noise in differential and feedback amplifiers | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
In an inverting stage the op-amp's e_n is amplified by the **noise gain** `1 + R_f/R_in,parallel`, not by the signal gain. With one 10 kΩ input the noise gain is 2; with eight inputs in parallel (1.25 kΩ), it is 9. The signal gain per input is still 1, so the SNR per input falls by a factor of 4.5 on the e_n term. The Simscape model gives output noise of **23.0 nV/√Hz (1 input)** and **59.2 nV/√Hz (8 inputs)** (theory 23.0 and 60.1), a factor of 2.6 (not 4.5 because the resistor noise contributes too). To reduce it: lower the input and feedback resistor values (reduces Johnson noise, not noise gain), accept a smaller feedback ratio by using fewer inputs per op-amp or **a cascade of 2-input summers**, use a lower-e_n op-amp, or add a filter after the summer if the signals are narrowband.

* **2. Step-by-Step Calculation:**
1. Noise gain `N_g = 1 + R_f/(R_in/N)`: 1 input → 2; 8 inputs → 9.
2. e_n contribution: 5 nV × 2 = 10 nV; × 9 = 45 nV/√Hz (Simscape shows these in the plot).
3. Resistor noise at the output: `√((N + 1) × 4kT × 10 kΩ)`: N = 1: 18.1 nV; N = 8: 38.5 nV/√Hz (each resistor, input or feedback, contributes about 12.8 nV to the output at its own gain).
4. i_nR_f: `1 pA × 10 kΩ = 10 nV` for both.
5. Total: N = 1: `√(10² + 18.1² + 10²) = 23.0 nV/√Hz` (Simscape 23.04); N = 8: `√(45² + 38.5² + 10²) = 60.1` (Simscape 59.24).

* **3. Tricky Points Top Companies Ask:**
- **Signal gain and noise gain differ in an inverting stage:** noise gain is always signal gain + 1 (for a single input).
- **Each added input adds a noisy resistor and raises the noise gain;** mixers with many channels degrade in noise as N grows.
- **Virtual-ground node capacitance** (cable, op-amp input) in a summer raises the noise gain at high frequency and can cause peaking; add a feedback capacitor.
- **Instrumentation-grade mixing** uses weighted analogue sum followed by a filter, or digital summing after ADCs.
- **Unused inputs** should be tied to the summing junction through their resistor, or removed, never left floating.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Noise gain = 1 + R_f/R_in,parallel — every input you add raises it.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 25](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_25.svg)
KiCad source: `schematics/kicad/q8_25.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: output noise of an inverting summer with 1 and 8 inputs](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_25.png)

**Key points (from the simulation):**

- One input (noise gain 2): **23.0 nV/√Hz**; eight inputs (noise gain 9): **59.2 nV/√Hz**.
- The e_n term goes from 10 to 45 nV/√Hz; resistor noise from 18 to 38 nV/√Hz.

## Topic reference — T8.5: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.8 | Noise in differential and feedback amplifiers | 520–521 | Q8.21, Q8.22, Q8.25 |
| §8.9 | Noise in operational amplifier circuits | 521–525 | Q8.21, Q8.22, Q8.25 |
| §8.9.1 | Guide to Table 8.3: choosing low-noise op-amps | 525–533 | Q8.24 |
| §8.9.2 | Power-supply rejection ratio | 533 | Q8.23 |
| §8.9.3 | Wrapup: choosing a low-noise op-amp | 533 | background |
| §8.9.4 | Low-noise instrumentation amplifiers and video amplifiers | 533–534 | background |
| §8.9.5 | Low-noise hybrid op-amps | 534–535 | background |
| §8.13.3 | Op-amp "low-frequency noise" with asymmetric filter | 564–566 | Q8.24 |
| §8.15 | Power-supply noise | 578 | Q8.23 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.6 Transimpedance (Photodiode) Amplifiers: Stability and Noise

## Question 26: A photodiode with 20 pF of capacitance feeds an inverting transimpedance amplifier (R_f = 1 MΩ, op-amp GBW 10 MHz). Without a feedback capacitor it rings badly. Why, and what value of C_f fixes it?

* **Source & Skill Tag:** [1] §8.11.1 Summary of the stability problem | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The input capacitance and the large R_f form a low-pass in the **feedback path** (f_RC = 1/2πR_fC_in = 8 kHz). Together with the op-amp's own −90°, the loop approaches −180° at crossover, so the amplifier oscillates or rings. A capacitor C_f across R_f adds a zero that restores phase margin. The circuit's usable bandwidth is roughly `f_c = √(GBW·f_RC)` ≈ 282 kHz, and `C_f ≈ √(C_in/(2πR_f·GBW)) = 0.56 pF`. In the Simscape step test (0.1 µA step, expected 0.1 V): **C_f = 0 → 96 % overshoot and sustained ringing**; **0.56 pF → 16 % overshoot, 10–90 % rise 943 ns**; **3 pF → no overshoot but a 6.4 µs rise**. Use C_f near the computed value (larger if flat response matters more than speed), and remember stray PCB capacitance is of the same order.

* **2. Step-by-Step Calculation:**
1. `f_RC = 1/(2π × 1 MΩ × 20 pF) = 7.96 kHz`.
2. `f_c = √(10 MHz × 7.96 kHz) = 282 kHz`.
3. `C_f = √(20 pF/(2π × 1 MΩ × 10 MHz)) = 0.56 pF`.
4. Signal bandwidth with C_f: `1/(2πR_fC_f)` ≈ 284 kHz; rise time ≈ 0.35/f ≈ 1.2 µs (Simscape 943 ns).
5. With 3 pF: `1/(2π × 1 MΩ × 3 pF) = 53 kHz` → rise time 6.6 µs (Simscape 6.36 µs).

* **3. Tricky Points Top Companies Ask:**
- **The op-amp needs far more GBW than the signal band** because of the capacitance: GBW = f_c²/f_RC.
- **A compensation capacitor of 0.5 pF is hardly a component:** stray capacitance across R_f may already supply it; keep the layout deterministic (one resistor body, no parallel copper) or use two resistors in series to cut strays.
- **Cable capacitance counts:** a metre of coax adds ~100 pF and can turn a stable circuit unstable.
- **Decompensated op-amps** give more GBW but need a minimum noise gain; check the data sheet's stability condition.
- **Test with a square wave of light or a current source test fixture** (§8.11.13), not by guessing.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**TIA bandwidth = geometric mean of GBW and 1/2πR_fC_in; add C_f to match.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 26](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_26.svg)
KiCad source: `schematics/kicad/q8_26.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: TIA step response with different feedback capacitors](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_26.png)

**Key points (from the simulation):**

- C_f = 0: **96 % overshoot**, rings.
- C_f = 0.56 pF: **16 %**, rise 943 ns.
- C_f = 3 pF: none, but rise 6.4 µs.

## Question 27: In a 1 MΩ photodiode amplifier, the noise is fine at low frequency but rises with frequency when a long cable is added. Explain the "e_n C" noise.

* **Source & Skill Tag:** [1] §8.11.2 Amplifier input noise, §8.11.3 The e_nC noise problem (Figures 8.70, 8.71) | Lab Debugging & Bring-Up
* **1. Direct Answer:**
The op-amp's voltage noise e_n sits across the input capacitance: the loop forces e_n across C_in, which draws a noise current `e_n·2πfC_in` that must flow through R_f. Equivalently the **noise gain** rises from 1 at low frequency to `1 + C_in/C_f` once C_in and C_f dominate. With e_n = 5 nV/√Hz and R_f = 1 MΩ, the resistor gives 129 nV/√Hz. In the Simscape noise run, with C_in = 10 pF (C_f 0.7 pF) the output is **138 nV/√Hz at 100 kHz** — close to the resistor's own value; with 100 pF (C_f 2.8 pF) it is **182 nV/√Hz**, approaching the theoretical plateau of `e_n(1 + C_in/C_f) = 184 nV/√Hz`. So the long cable raised the noise gain, and thus the noise and the integrated rms (101 → 119 µV in 1 kHz–2 MHz). Fix: shorten the cable or put the amplifier at the diode, pick lower e_n, reduce C_in (bootstrap or cascode), and limit the output bandwidth.

* **2. Step-by-Step Calculation:**
1. R_f current noise: `√(4kT/R_f) = 0.129 pA/√Hz` → 129 nV/√Hz at the output.
2. e_nC current at 100 kHz: `5 nV × 2π × 100 kHz × 100 pF = 0.31 pA/√Hz` (compare 0.13 pA).
3. Noise gain: `1 + C_in/C_f`: 10 pF/0.7 pF → 15; 100 pF/2.8 pF → 37.
4. Output plateau: `e_n × noise gain` = 76 nV and 184 nV/√Hz, combined with the rolling-off resistor noise: 122 and 172 nV/√Hz at 100 kHz (theory), Simscape 138 and 182.
5. Because noise gain rises with f while bandwidth is finite, the e_nC part dominates the rms noise.

* **3. Tricky Points Top Companies Ask:**
- **The "e_nC" noise is current-noise-like but grows with f:** it dominates large-area photodiodes at high speed.
- **Choose the op-amp for e_n × C_in, not just i_n:** a very low i_n FET amplifier with high e_n may lose at 100 pF.
- **C_in includes diode, cable, op-amp (common-mode + differential) and PCB:** count them all.
- **JFET front ends** (BF862-class) give e_n ≈ 1 nV/√Hz with low i_n for exactly this job.
- **Cable shields driven by a bootstrap** reduce effective capacitance.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Every picofarad at the summing node multiplies e_n: noise gain 1 + C_in/C_f.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 27](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_27.svg)
KiCad source: `schematics/kicad/q8_27.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: TIA output noise spectrum for 10 pF and 100 pF input capacitance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_27.png)

**Key points (from the simulation):**

- 100 kHz: **138 nV/√Hz (10 pF)** and **182 nV/√Hz (100 pF)**; resistor noise 129 nV/√Hz.
- Peak: 159 and 238 nV/√Hz; rms 1 kHz–2 MHz: 101 and 119 µV.
- Theory lines (e_n noise gain plus rolled-off R_f noise) match.

## Question 28: To detect a 1 nA signal with a 20 pF photodiode, you can use R_f = 100 kΩ, 1 MΩ or 10 MΩ. Which gives the best SNR, and what do you give up?

* **Source & Skill Tag:** [1] §8.11.4 Noise in the transresistance amplifier, §8.11.6 Noise versus gain in the transimpedance amplifier | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
The signal grows as R_f but the resistor's output noise grows only as √R_f, so the input noise current `√(4kT/R_f)` **falls** as R_f increases. Simscape (op-amp e_n 5 nV/√Hz, C_f set for ~16 % overshoot): input noise current **410, 135 and 56 fA/√Hz** and SNR for 1 nA in 100 kHz of **17.7, 27.4 and 35.0 dB** for 100 kΩ, 1 MΩ and 10 MΩ. The price is bandwidth: **892, 282 and 89 kHz** (1/2πR_fC_f). Choose the largest R_f whose bandwidth (and output headroom) still meet the specification; if you need both, use a moderate R_f followed by a voltage gain stage, or a two-stage composite design.

* **2. Step-by-Step Calculation:**
1. `i_n = √(4kT/R_f)`: 100 kΩ → 406 fA; 1 MΩ → 128 fA; 10 MΩ → 41 fA/√Hz (Simscape 410, 135, 56 — the 10 MΩ case also includes e_n effects across the band).
2. Signal 1 nA: 0.1 mV, 1 mV, 10 mV.
3. SNR in 100 kHz: `1 nA/(i_n × √100 kHz)`: 17.7, 27.4, 35.0 dB.
4. C_f = √(C_in/(2πR_f GBW)): 1.78, 0.56, 0.18 pF → bandwidth 892, 282, 89 kHz.
5. Gain-bandwidth: each ×10 in R_f buys ~10 dB of SNR but costs 3× bandwidth.

* **3. Tricky Points Top Companies Ask:**
- **Output headroom limits R_f:** ambient light current or dark current times R_f must stay within the swing; use ac coupling or a dc servo.
- **Very large resistors** are not ideal (parasitic capacitance ~0.1 pF, voltage coefficient, noise); check the series.
- **Shot noise of the signal and dark current** can exceed the resistor's noise: `2qI·R_f > 4kT` when `I·R_f > 51 mV` (Q8.2).
- **For small signals use the biggest R_f then amplify,** not a small R_f and more gain.
- **C_f smaller than ~0.2 pF is impossible to control:** use a T-network only with care (it raises the noise).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bigger R_f: signal up by R, noise up by √R, bandwidth down by √R.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 28](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_28.svg)
KiCad source: `schematics/kicad/q8_28.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: input noise current and SNR versus feedback resistance](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_28.png)

**Key points (from the simulation):**

- Input noise current: **410 → 135 → 56 fA/√Hz**.
- SNR for 1 nA in 100 kHz: **17.7 → 27.4 → 35.0 dB**.
- Bandwidth: 892 → 282 → 89 kHz.

## Question 29: A photodiode has 60 pF at zero bias and 15 pF with reverse bias. How does reverse-biasing it change speed and noise, and what does it cost?

* **Source & Skill Tag:** [1] §8.11.2 Amplifier input noise (zero-bias versus reverse-biased photodiode operation) | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Capacitance falls with reverse bias, so both stability and noise improve. With R_f = 1 MΩ and C_f adjusted for the same ~16 % overshoot, Simscape gives **215 kHz bandwidth and 156 µV rms output noise at 60 pF**, against **426 kHz and 130 µV rms at 15 pF** (noise 1 kHz–1 MHz), or 0.16 nA versus 0.13 nA at the input: double the speed *and* less noise. The cost is **dark current**: reverse bias increases it (offset drift, shot noise `√(2qI_dark)`) and doubles it roughly every 10 °C. So: zero bias ("photovoltaic") for the lowest-noise, slow, dc-accurate measurements; reverse bias ("photoconductive") for speed. Layout matters too: put the amplifier right next to the diode, minimise pad area at the summing node, and filter the bias supply (its noise couples straight into the signal).

* **2. Step-by-Step Calculation:**
1. `f_c = √(GBW/(2πR_fC_in))`: 60 pF → 163 kHz; 15 pF → 326 kHz (Simscape rise-time bandwidth 215 / 426 kHz).
2. C_f: `√(C_in/(2πR_f GBW))`: 0.98 pF and 0.49 pF.
3. Noise gain: `1 + C_in/C_f`: 62 vs 31 — the smaller C_in halves the high-frequency noise gain.
4. Dark current example: 1 nA gives `√(2q·1 nA) = 18 fA/√Hz` — small next to 129 fA/√Hz of R_f here, but it dominates with GΩ feedback.

* **3. Tricky Points Top Companies Ask:**
- **The bias supply is part of the signal path:** its noise injects through C_diode; RC-filter it heavily.
- **Bias polarity matters:** reverse bias must keep the diode reverse-biased at all signal levels.
- **Avalanche or PIN diodes** behave differently; check the C–V curve of the actual part.
- **Dark current and temperature:** at 85 °C it is ~64× the 25 °C value (compare Q8.17).
- **Guard the anode** and clean flux residue; leakage in parallel mimics dark current.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Reverse bias: less C, more speed, less noise gain — but more dark current.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 29](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_29.svg)
KiCad source: `schematics/kicad/q8_29.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: bandwidth and output noise at 60 pF and 15 pF](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_29.png)

**Key points (from the simulation):**

- Bandwidth: **215 kHz → 426 kHz**.
- Output noise 1 kHz–1 MHz: **156 → 130 µV rms** (0.16 → 0.13 nA at the input).

## Question 30: Your TIA's bandwidth is far above the signal bandwidth you need (100 kHz). What does a simple output low-pass do to the noise?

* **Source & Skill Tag:** [1] §8.11.7 Output bandwidth limiting in the transimpedance amplifier (Figures 8.75, 8.76) | Power Electronics & BMS
* **1. Direct Answer:**
A TIA's output noise often **peaks** near the top of its band because the e_n noise gain rises with frequency. Whatever lies above the signal band is pure noise: filter it. In the Simscape run (R_f = 1 MΩ, C_in = 20 pF, C_f = 0.4 pF), a 1.59 kΩ + 1 nF low-pass (100 kHz) after the amplifier reduces the rms output noise from **0.166 to 0.066 mV**, a factor of **2.5** (0.17 → 0.07 nA referred to the input), with no change to the low-frequency signal. The density at 500 kHz drops from 157 to 31 nV/√Hz. Place the filter at the output, not inside the loop, buffer it if the next stage loads it, and use a higher-order filter (Sallen-Key) for a steeper cut when the signal band is close to the noise peak.

* **2. Step-by-Step Calculation:**
1. Corner: `1/(2π × 1.59 kΩ × 1 nF) = 100 kHz`.
2. The TIA's noise extends to hundreds of kHz, so most of the integrated noise lies above 100 kHz; a single pole at 100 kHz removes it.
3. Simscape: rms 0.166 → 0.066 mV (ratio 2.50).
4. For a flat spectrum, noise ∝ √bandwidth: halving the band cuts rms by √2; here the peaking makes the gain larger.
5. Noise-equivalent bandwidth of one pole is 1.57× its −3 dB frequency (Q8.33).

* **3. Tricky Points Top Companies Ask:**
- **Filtering inside the feedback loop** (larger C_f) also reduces noise but changes stability and signal bandwidth; an output filter is cleaner.
- **The filter's source impedance** adds to the TIA's output impedance; check ADC input loading and add a buffer or anti-alias driver.
- **Anti-aliasing for an ADC** needs this filter anyway: noise above fs/2 folds back.
- **Don't overdo it:** a corner too close to the signal band distorts pulses; check rise time with the step test.
- **Digital averaging** can finish the job but cannot undo aliased noise.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Bandwidth you don't need is noise you don't want: low-pass at the output.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 30](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_30.svg)
KiCad source: `schematics/kicad/q8_30.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: TIA output noise spectrum and trace with and without a 100 kHz output filter](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_30.png)

**Key points (from the simulation):**

- rms noise: **0.166 → 0.066 mV** (2.5× less).
- 500 kHz density: 157 → 31 nV/√Hz.

## Topic reference — T8.6: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.11.1 | Summary of the stability problem | 537–538 | Q8.26 |
| §8.11.2 | Amplifier input noise | 538 | Q8.27, Q8.29 |
| §8.11.3 | The e_nC noise problem | 538–539 | Q8.27 |
| §8.11.4 | Noise in the transresistance amplifier | 539–540 | Q8.28 |
| §8.11.5 | An example: wideband JFET photodiode amplifier | 540 | background |
| §8.11.6 | Noise versus gain in the transimpedance amplifier | 540–542 | Q8.28 |
| §8.11.7 | Output bandwidth limiting in the transimpedance amplifier | 542–543 | Q8.30 |
| §8.11.8–8.11.14 | Composite, bootstrapped and cascode front ends; test fixtures | 543–555 | background |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.

## T8.7 Noise Measurement, Bandwidth Limiting, RMS Noise and the 1/f Corner

## Question 31: How do you measure the input voltage noise e_n and current noise i_n of an amplifier on the bench without a calibrated noise source?

* **Source & Skill Tag:** [1] §8.12.1 Measurement without a noise source, §8.13.6 Measuring the noise current | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Measure the output noise density twice and divide by the (measured) gain. **(1) Input shorted:** the result is e_n. **(2) A large source resistor** (here 100 kΩ): the result contains e_n, the resistor's Johnson noise and i_n·R_s. Solve for i_n: `i_n = √(e_t² − e_n² − 4kTR_s)/R_s`. In the Simscape bench (amplifier with e_n = 4 nV/√Hz, i_n = 0.5 pA/√Hz) the shorted reading is **4.05 nV/√Hz** and the 100 kΩ reading **64.1 nV/√Hz**, giving **i_n = 0.49 pA/√Hz**. Choose R_s large enough that i_nR_s is comparable to or larger than the Johnson noise (here 50 vs 40.6 nV), but not so large that bandwidth or offset becomes a problem; use a metal-film resistor and shield everything.

* **2. Step-by-Step Calculation:**
1. Shorted: `e_n = 4.05 nV/√Hz` (Simscape).
2. 100 kΩ Johnson: `√(4kT × 100 kΩ) = 40.6 nV/√Hz`.
3. Total reading: 64.1 nV/√Hz.
4. `i_n = √(64.1² − 4.05² − 40.6²)/100 kΩ = √(4109 − 16 − 1648) nV / 100 kΩ = 0.49 pA/√Hz`.
5. Check: `i_nR_s = 0.5 pA × 100 kΩ = 50 nV` → `√(4² + 40.6² + 50²) = 64.6 nV`.

* **3. Tricky Points Top Companies Ask:**
- **Subtraction of squares amplifies errors:** if i_nR_s is small compared with the Johnson noise, the result is meaningless — raise R_s.
- **Measure the gain at the same frequency** and use the noise-equivalent bandwidth of the analyser/filter, not its −3 dB figure.
- **Hum and pickup** corrupt the high-impedance measurement; use a metal box and battery power.
- **The instrument's own noise floor** must be well below the amplifier's output noise; add gain first.
- **Average many spectra:** a spectrum's statistical error is about 1/√(number of averages).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Short for e_n, big resistor for i_n, subtract in quadrature.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 31](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_31.svg)
KiCad source: `schematics/kicad/q8_31.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: measured input noise with input shorted and with 100 kΩ source](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_31.png)

**Key points (from the simulation):**

- Shorted input: **4.05 nV/√Hz**.
- 100 kΩ: **64.1 nV/√Hz** → i_n = **0.49 pA/√Hz** (true value 0.5).

## Question 32: 100 nV/√Hz white noise passes through a 1 kHz low-pass. Is the output noise bandwidth 1 kHz? Compare a single RC with a second-order Butterworth.

* **Source & Skill Tag:** [1] §8.13.1 Limiting the bandwidth, §8.13.2 Calculating the integrated noise (Figures 8.96–8.99) | Core Analog & Circuit Fundamentals
* **1. Direct Answer:**
No. A real filter lets some noise through above its corner, so its **noise-equivalent bandwidth (NEB)** — the width of the ideal brick-wall filter passing the same noise power — exceeds f₃dB: `1.57·f₃dB` for one pole, `1.11·f₃dB` for a two-pole Butterworth. The Simscape outputs: **1-pole 3.90 µV rms (NEB = 1525 Hz, theory 1571)**, **2-pole 3.34 µV rms (NEB = 1118 Hz, theory 1110)**, both from 100 nV/√Hz. So rms noise is `e_n·√NEB`, not `e_n·√f₃dB`. Steeper filters approach the brick wall; for pure noise reduction a higher order helps a little, and a narrower corner helps a lot.

* **2. Step-by-Step Calculation:**
1. One pole: `NEB = ∫ 1/(1 + (f/f₀)²) df = (π/2) f₀ = 1571 Hz`.
2. rms: `100 nV × √1571 = 3.96 µV` (Simscape 3.90).
3. Butterworth, 2-pole: `NEB = 1.11 f₀ = 1110 Hz` → `100 nV × √1110 = 3.33 µV` (Simscape 3.34).
4. Without the filter (noise up to 50 kHz in this model): 22.4 µV rms.
5. Halving f₀ reduces rms noise by √2 (3 dB), not by 2.

* **3. Tricky Points Top Companies Ask:**
- **"−3 dB bandwidth" is not noise bandwidth;** using it underestimates rms by 20 % for a single pole.
- **Cascaded filters**: NEB shrinks toward f₃dB of the combined response.
- **High-pass + low-pass (band-pass)** NEB ≈ 1.57(f_H − f_L) for single poles when the corners are far apart.
- **The filter's own noise** and op-amp noise must be counted after the filter too.
- **Rolling average** in firmware also has an NEB: for N samples at fs, NEB ≈ fs/(2N).

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**One pole: noise bandwidth = 1.57 × f₃dB. Two-pole Butterworth: 1.11 ×.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 32](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_32.svg)
KiCad source: `schematics/kicad/q8_32.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: noise spectra and traces after one-pole and two-pole low-pass filters](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_32.png)

**Key points (from the simulation):**

- 1-pole: **3.90 µV rms**, NEB 1525 Hz.
- 2-pole Butterworth: **3.34 µV rms**, NEB 1118 Hz.

## Question 33: You measure noise with a bench multimeter, a handheld average-responding meter and a scope. Why do the three readings disagree, and which is right?

* **Source & Skill Tag:** [1] §8.13.5 Measuring the noise voltage, §8.13.8 Noise potpourri | Lab Debugging & Bring-Up
* **1. Direct Answer:**
Only a **true-rms** reading is the noise you should quote. An average-responding meter rectifies and averages, then multiplies by 1.11 (calibrated for a sine); for Gaussian noise the right factor is 1.25, so it **reads 0.886 of the true rms**. A scope shows peak-to-peak, which is about 6–7× rms for the time you watch. In the Simscape record of Gaussian noise: **true rms 44.7 µV, average-responding 39.6 µV (ratio 0.886), scope p-p in 20 ms 307 µV = 6.9× rms**, with 0.09 % of samples beyond 3.3σ. To estimate rms from a scope, divide p-p by about 6.6 (46 µV here); better, use the scope's rms measurement on an AC-coupled signal, with a known bandwidth limit. Check meter bandwidth: many rms meters stop at 100 kHz or lower.

* **2. Step-by-Step Calculation:**
1. For Gaussian noise: `mean|v| = σ√(2/π) = 0.798σ`.
2. Average meter: `1.11 × 0.798σ = 0.886σ` → 0.886 × 44.7 = 39.6 µV.
3. p-p: probability of |v| > 3.3σ is 0.097 % → p-p ≈ 6.6σ (observed 6.9σ in 20 ms).
4. Rms estimate from p-p: 307 µV/6.6 = 46.5 µV.
5. To correct an average-responding meter reading multiply by 1.128.

* **3. Tricky Points Top Companies Ask:**
- **Meter crest-factor limit:** a true-rms meter needs headroom; autorange can clip the peaks.
- **Meter bandwidth** truncates wideband noise: check the specification.
- **AC coupling** removes 1/f noise below the coupling corner; dc coupling includes drift.
- **p-p grows with observation time** (unbounded tails), so p-p numbers need a time window.
- **Digital scopes**: quantisation noise and the ADC's own noise add; use a preamplifier.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**True-rms is the truth; average meters read 11 % low; p-p ≈ 6.6 × rms.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 33](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_33.svg)
KiCad source: `schematics/kicad/q8_33.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: Gaussian noise trace and the readings of three instruments](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_33.png)

**Key points (from the simulation):**

- True rms **44.7 µV**; average-responding **39.6 µV**; scope p-p **307 µV**.

## Question 34: A rail measures 86 mV p-p of "ripple" with the scope at full bandwidth and 22 mV with the 20 MHz limit. Which is right, and how do you measure a supply properly?

* **Source & Skill Tag:** [1] §8.13.1 Limiting the bandwidth, §8.12.1 Measurement without a noise source | PCB Design SI & EMI/EMC
* **1. Direct Answer:**
Both are correct readings of different things. At full bandwidth you include narrow switching spikes (here 90 MHz ringing at each edge) and wideband noise; with the 20 MHz limit you mostly see the converter's ripple. The Simscape rail has 20 mV p-p of 500 kHz ripple plus 90 MHz spikes: **86 mV p-p unfiltered, 22 mV p-p with the 20 MHz low-pass**. Data sheets usually specify ripple with a 20 MHz limit; check the sensitivity of your circuit — a high-speed ADC or RF stage may care about the spikes. Measure with a short ground spring (not a 15 cm clip lead), a 50 Ω or 1× probe with DC block, at the point of load, and state the bandwidth on the plot.

* **2. Step-by-Step Calculation:**
1. 20 MHz low-pass (1 kΩ, 7.96 pF): `f = 1/(2πRC) = 20 MHz`.
2. Spikes at 90 MHz are attenuated by about 20/90 → ×0.22; 500 kHz ripple passes unchanged.
3. Simscape: 85.9 mV → 22.4 mV p-p.
4. Wideband noise 100 nV/√Hz: in 500 MHz it adds √(500e6) × 100 nV = 2.2 mV rms; in 20 MHz only 0.45 mV rms.

* **3. Tricky Points Top Companies Ask:**
- **A long probe ground lead rings** and exaggerates spikes (a ground loop antenna); use a spring or a coax connector.
- **Probe 10× noise** adds scope front-end noise ×10: use 1× for small ripple, but mind its low bandwidth.
- **AC coupling** hides dc drift; use an offset or high-pass with a known corner.
- **Compare like with like:** record bandwidth, probe, coupling and load in the report.
- **Differential probing** for floating or high-side rails.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**No ripple number without a bandwidth: say '20 MHz' or 'full'.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 34](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_34.svg)
KiCad source: `schematics/kicad/q8_34.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: the same rail with full and 20 MHz bandwidth](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_34.png)

**Key points (from the simulation):**

- Full bandwidth: **86 mV p-p**; 20 MHz limit: **22 mV p-p** (ripple 20 mV).

## Question 35: A battery-monitor front end filters each cell tap with 1 kΩ + C. A multiplexer then steps between cells (about 50 mV difference). What is the noise/settling trade-off, and what C would you pick?

* **Source & Skill Tag:** [1] §8.13.1 Limiting the bandwidth, §8.13.2 Calculating the integrated noise, §8.14 Signal-to-noise improvement by bandwidth narrowing | Power Electronics & BMS
* **1. Direct Answer:**
Larger C narrows the noise bandwidth but lengthens the settling time after every channel change. The Simscape model (1 µV/√Hz of broadband noise, 1 kΩ) gives **140 µV rms at 10 nF, 48 µV at 100 nF, 13.5 µV at 1 µF**, while settling to 0.1 mV takes **0.06 ms, 0.62 ms and 6.2 ms**. For 16 cells scanned every 100 ms (6 ms per channel) 100 nF is a good choice: under 50 µV rms of noise, settled well within a channel time. If you need lower noise, filter with an external capacitor but give the multiplexer time to settle, or sample all cells simultaneously, or average digitally. Remember that a large capacitor also raises balancing and hot-plug inrush issues.

* **2. Step-by-Step Calculation:**
1. `τ = RC`: 10 µs, 100 µs, 1 ms; corner `1/(2πτ)`: 16 kHz, 1.6 kHz, 160 Hz.
2. rms ≈ `e_n √(1.57 f_c)`: 1 µV × √(1.57 × 15.9 kHz) = 158 µV (Simscape 140); 50 µV; 15.8 µV (Simscape 48, 13.5).
3. Settling to δ: `t = τ ln(ΔV/δ) = τ ln 500 = 6.2 τ` → 62 µs, 0.62 ms, 6.2 ms.
4. Each ×10 in C: noise ÷√10 (3.2), settling ×10.

* **3. Tricky Points Top Companies Ask:**
- **Charge sharing at the multiplexer** kicks the RC node: small series resistor and a larger capacitor reduce it, at the cost of settling.
- **Bias current through the 1 kΩ** causes a dc error (and affects open-wire detection).
- **ESD and hot-plug:** cell taps see fast transients; keep series resistance and clamp diodes.
- **Differential filtering** (C across adjacent cells) rejects common-mode noise better than C to ground.
- **Data sheets give filter recommendations** for balancing and diagnostics: follow the measurement-IC maker.

* **4. Easy-to-Remember Rule of Thumb (Memory Trick):**
"**Settle in about 6 time constants; halve noise by quadrupling C.**"

* **5. Circuit Diagram:** ![KiCad schematic for Question 35](../../../_Tool_Reference/Analog_QA/diagrams/schematics/q8_35.svg)
KiCad source: `schematics/kicad/q8_35.kicad_sch`

* **6. Circuit Waveform:** ![Simscape: filtered cell tap after a channel step for three capacitors, with noise and settling summary](../../../_Tool_Reference/Analog_QA/diagrams/waveforms/q8_35.png)

**Key points (from the simulation):**

- Noise: **140 / 48 / 13.5 µV rms** for 10 nF / 100 nF / 1 µF.
- Settling to 0.1 mV: **0.06 / 0.62 / 6.2 ms**.

## Topic reference — T8.7: where to read more in [1]

| Section | Title | Page(s) | Used in |
|---|---|---|---|
| §8.12.1 | Measurement without a noise source | 555–556 | Q8.31, Q8.34 |
| §8.12.2–8.12.4 | Test circuit, noise sources | 556–561 | background |
| §8.13.1 | Limiting the bandwidth | 561–563 | Q8.32, Q8.34, Q8.35 |
| §8.13.2 | Calculating the integrated noise | 563–564 | Q8.32, Q8.35 |
| §8.13.4 | Finding the 1/f corner frequency | 566–567 | background |
| §8.13.5 | Measuring the noise voltage | 567–569 | Q8.33 |
| §8.13.6 | Measuring the noise current | 569–571 | Q8.31 |
| §8.13.8 | Noise potpourri | 574 | Q8.33 |
| §8.14 | Signal-to-noise improvement by bandwidth narrowing | 574–578 | Q8.35 |

Page numbers are the printed page numbers of [1]; "background" sections are useful reading that no question in this topic is built on.
