"""Model answers for the 200 power-supply interview flash cards (questions in power_questions.py).

Each entry: a = short model answer, f = key formulas, t = interview trap, kw = regex matched against
handbook question titles for 'Read in the handbook' links (optional). Written in batches.
"""

ANSWERS = {
    # ---------------------------------------------------------------- 1. Passive components (1–20)
    1: dict(a="Power rating is the heat the body can dissipate (at a stated ambient, usually 70 °C, derated to zero near 155 °C). "
              "Working-voltage rating is the most voltage the film and spacing can hold before arcing or drift, independent of power. "
              "Check both: the limit you hit first depends on R.",
            f=["P = V²/R", "Critical R = V_max² / P_rated"],
            t="A 10 MΩ 0603 at 400 V dissipates only 16 mW but far exceeds its 50–75 V working voltage.",
            kw=r"resistor|burn out|SMD"),
    2: dict(a="The load appears in parallel with the lower resistor, so the output drops. The divider is a source with "
              "V_th = V_in·R2/(R1+R2) behind R_th = R1∥R2. Keep R_load ≥ 10 × R_th for < ~10 % error (≥ 100× for 1 %).",
            f=["V_out = V_th · R_L/(R_th + R_L)", "R_th = R1 ∥ R2"],
            t="Measuring a 1 MΩ divider with a 10 MΩ DMM already gives a several-percent error.",
            kw=r"divider"),
    3: dict(a="Find V_th as the open-circuit voltage as usual. For R_th you can't just turn sources off, because a dependent source "
              "stays active: zero the independent sources, apply a test voltage V_x at the terminals, compute the current I_x, and "
              "R_th = V_x/I_x. Alternatively R_th = V_oc/I_sc.",
            f=["R_th = V_test / I_test", "R_th = V_oc / I_sc"],
            t="Killing the dependent source along with the independent ones gives a wrong R_th.",
            kw=r"Thévenin|Thevenin"),
    4: dict(a="Maximum power is delivered when R_load = R_source (conjugate match for AC). But then half the power is burned in "
              "the source, so efficiency is only 50 %. Power supplies aim for R_source ≪ R_load to maximise efficiency and "
              "regulation; matching is used only in RF and transmission lines to avoid reflections.",
            f=["P_max = V²/(4R_s) at R_L = R_s", "η = R_L/(R_L + R_s)"],
            t="Maximum power transfer is not maximum efficiency.",
            kw=r"power transfer|matched"),
    5: dict(a="C charged to V is connected to an identical uncharged C. Charge is conserved, so both end at V/2, but the stored "
              "energy drops from ½CV² to ¼CV²: half is lost. The loss happens in the wire resistance and radiation, and it "
              "is the same whatever the resistance; with zero resistance the circuit would oscillate instead.",
            f=["Q conserved: V_f = V·C1/(C1+C2)", "E_lost = ½·(C1C2/(C1+C2))·V²"],
            t="Saying 'with ideal wires no energy is lost' is wrong: the loss is independent of R.",
            kw=r"charg"),
    6: dict(a="Exactly half the energy the source supplies: the source gives Q·V = CV², the capacitor stores ½CV², and ½CV² "
              "is dissipated in R. It does not depend on the value of R (R only sets how fast). Charging through an inductor "
              "and diode (resonant charging) avoids this loss.",
            f=["E_source = CV²", "E_R = E_C = ½CV²"],
            t="A smaller resistor doesn't reduce the loss, it just makes it faster and hotter.",
            kw=r"inductor and a diode|resonant charg|charge a capacitor"),
    7: dict(a="Class 2 dielectrics (X5R, X7R) are ferroelectric: their permittivity falls with DC field. Small, low-voltage "
              "parts can lose 50–80 % of their capacitance at rated voltage (e.g. a 10 µF 6.3 V 0603 keeps ~3 µF at 5 V). "
              "Always read the maker's DC-bias curve; larger cases and higher voltage ratings lose less.",
            f=["Ripple ΔV = ΔI/(8 f C_eff)"],
            t="An LCR meter measures at ~1 V, so you never see the loss on the bench.",
            kw=r"MLCC|X5R|ceramic"),
    8: dict(a="C0G/NP0 (class 1) is stable: ±30 ppm/°C, no DC-bias or ageing loss, very low loss and no piezo noise. X7R "
              "changes ±15 % over temperature plus bias and ageing; Y5V can lose over 80 %. Filters, oscillators and timing "
              "need a predictable C, so use C0G (practical up to ~100 nF in small cases).",
            f=["f_c = 1/(2πRC) moves directly with C"],
            t="Y5V/Z5U 'µF' parts can be a fraction of their label at temperature and bias.",
            kw=r"C0G|timing|filter"),
    9: dict(a="ESR is the series resistance (dielectric and plate losses) and sets ripple heating and the impedance floor; ESL "
              "is the series inductance of the body and mounting. At f_SR = 1/(2π√(ESL·C)) the capacitance and ESL cancel and "
              "|Z| = ESR. Above it the part behaves as an inductor: |Z| ≈ 2πf·ESL.",
            f=["Z = ESR + j(ωESL − 1/ωC)", "f_SR = 1/(2π√(ESL·C))"],
            t="Above f_SR, more µF doesn't help: only lower ESL (smaller loop, more vias) does.",
            kw=r"decoupl|self-reson|capacitor stop"),
    10: dict(a="Class 2 ceramics are piezoelectric: AC voltage makes them flex, so ripple in the audio band makes the board 'sing', "
               "and board vibration generates noise voltage (microphonics). Mitigate with C0G or film parts, larger or "
               "soft-termination/interposer packages, lower ripple, placing caps on both sides to cancel, or moving switching "
               "frequency out of the audio band.",
             t="Burst-mode regulators at light load often produce kHz ripple that makes MLCCs whine."),
    11: dict(a="The liquid electrolyte slowly evaporates through the seal; the rate roughly doubles every 10 °C, so life halves "
               "(Arrhenius rule). As electrolyte is lost, capacitance falls and ESR rises. ESR also rises steeply at low "
               "temperature (thicker electrolyte), so ripple and hold-up are worst when cold.",
             f=["Life ≈ L₀ · 2^((T_rated − T)/10)"],
             t="Ripple current self-heating counts too: the core temperature, not the ambient, sets the life.",
             kw=r"electrolytic|hold-up"),
    12: dict(a="Same RC, different τ relative to the signal. Differentiator (high-pass output across R): τ ≪ pulse width, so "
               "the output is spikes at each edge. Integrator (low-pass output across C): τ ≫ pulse width, so the output is a "
               "small ramp/triangle around the average.",
             f=["Diff: V_out ≈ RC·dV_in/dt", "Int: V_out ≈ (1/RC)∫V_in dt"],
             t="Both only approximate their ideal when V_out is small compared with V_in.",
             kw=r"differentiat|integrat"),
    13: dict(a="f_c ≪ f_sig (τ long): the square wave passes almost unchanged but centred around 0 V (±2.5 V), with slight "
               "tilt (droop) on the flat tops. f_c ≫ f_sig (τ short): only the edges get through, giving +5 V and −5 V spikes "
               "that decay to 0 with τ.",
             f=["Droop ≈ T_half / τ (for small droop)"],
             t="The DC level is always lost: a high-pass output averages to zero.",
             kw=r"high-pass|AC-coupl|square"),
    14: dict(a="A capacitor's voltage can't jump (it would need infinite current); an inductor's current can't jump (it would "
               "need infinite voltage). So at t = 0⁺ an uncharged capacitor looks like a short and a fluxed inductor like a "
               "current source; at t = ∞ (DC) a capacitor is open and an inductor is a short.",
             f=["i = C dv/dt", "v = L di/dt"],
             t="The capacitor's current and the inductor's voltage can jump instantly.",
             kw=r"inductor|time constant"),
    15: dict(a="I_sat is the peak current where the core starts saturating and inductance falls (typically by 20–30 %); "
               "exceeding it makes the current spike. I_rms is the thermal rating: the RMS current giving a set temperature rise "
               "(e.g. 40 °C) from DCR and core loss. Design the peak below I_sat and the RMS below I_rms.",
             f=["I_peak = I_out + ΔI_L/2", "P_cu = I_rms²·DCR"],
             t="Ferrites saturate hard; powdered-iron cores roll off softly. I_sat also falls when hot.",
             kw=r"saturat|inductor"),
    16: dict(a="The inductor keeps its current flowing when the switch opens (v = L di/dt), so the voltage rises until something "
               "conducts: the switch breaks down or arcs. Give the current a path: a freewheel diode across the load (slow "
               "decay), diode + zener/TVS (fast decay, higher clamp), an RC snubber or MOV for AC.",
             f=["V = L·di/dt", "Energy ½LI² must be absorbed"],
             t="A plain diode slows relay release; add a zener for fast release.",
             kw=r"flyback|relay coil|inductive"),
    17: dict(a="A transformer only couples changing flux. With DC, after the brief inrush the primary acts as just its winding "
               "resistance: the current rises (τ = L/R) until the core saturates and only DCR limits it, so the winding "
               "overheats and nothing useful appears on the secondary (only a spike at switch-on).",
             f=["I = V/R_winding (steady state)", "V·t ≤ N·A·B_sat before saturation"],
             t="This is why a DC offset in an AC drive (half-wave loads) saturates transformers.",
             kw=r"transformer"),
    18: dict(a="The secondary voltage scales by the turns ratio n = N2/N1 and the current by 1/n, so the primary sees "
               "Z_load/n², i.e. Z_load·(N1/N2)². A step-down transformer makes a small load look large on the primary.",
             f=["Z_pri = Z_sec·(N1/N2)²"],
             t="Impedance scales with the square of the turns ratio, not the ratio itself.",
             kw=r"transformer"),
    19: dict(a="Series RLC: impedance is minimum (= R) at f₀, current peaks; Q = X₀/R = (1/R)√(L/C). Parallel RLC: impedance "
               "is maximum (= R) at f₀, voltage peaks; Q = R/X₀ = R√(C/L). Higher Q means a narrower bandwidth f₀/Q in both.",
             f=["f₀ = 1/(2π√(LC))", "Series Q = X₀/R; parallel Q = R/X₀", "BW = f₀/Q"],
             t="Swapping the Q formulas for series and parallel is the classic mistake.",
             kw=r"tank|trap|resonan"),
    20: dict(a="Each capacitor is a series RLC. Between the self-resonance of the big one (inductive there) and the small one "
               "(still capacitive), the big cap's ESL and the small cap's C form a parallel LC tank, giving a high-impedance "
               "peak. Fix: keep ESL low, use closely spaced values or 3+ values, add damping (ESR), or use one value in quantity.",
             f=["f_anti ≈ 1/(2π√(ESL_big · C_small))"],
             t="Adding a '1 nF for high frequency' can make noise worse near the anti-resonance.",
             kw=r"decoupl|self-reson"),
    # ---------------------------------------------------------------- 2. Diodes and protection (21–40)
    21: dict(a="V_f falls by about 2 mV/°C at constant current (roughly −2 to −2.5 mV/°C for silicon). This is used for "
               "temperature sensing, and it is why paralleled diodes hog current: the hotter one drops less and takes more.",
             f=["ΔV_f ≈ −2 mV/°C × ΔT"],
             t="Paralleling diodes without ballast resistors invites current hogging.",
             kw=r"diode"),
    22: dict(a="From the diode equation, r_d = V_T/I_D ≈ 26 mV/I_D at 25 °C (V_T = kT/q). At 1 mA r_d ≈ 26 Ω; at 10 mA ≈ 2.6 Ω. "
               "Real diodes add a little bulk series resistance.",
             f=["r_d = n·V_T / I_D ≈ 26 mV / I_D"],
             t="V_f changes ~60 mV per decade of current: a diode is not a fixed 0.7 V.",
             kw=r"small-signal resistance|diode"),
    23: dict(a="PN: V_f ≈ 0.7 V, low leakage, slow reverse recovery (µs for rectifier types). Schottky: metal-semiconductor, "
               "V_f ≈ 0.3–0.45 V, almost no recovery, but higher leakage and lower voltage ratings. Ultrafast PN: optimised for "
               "t_rr ≈ 25–75 ns at high voltage, V_f ≈ 1 V; used where Schottkys can't take the voltage.",
             t="SiC Schottky diodes give fast recovery at 650–1200 V, at higher cost.",
             kw=r"Schottky|diode"),
    24: dict(a="When a conducting PN diode is reverse-biased, stored charge must be swept out first, so it conducts in reverse "
               "for t_rr. In an SMPS that reverse current flows through the switch: extra turn-on loss (Q_rr·V), current spikes, "
               "ringing and EMI. Use Schottky, ultrafast or SiC diodes, or synchronous rectification.",
             f=["P_rr ≈ Q_rr · V · f_sw"],
             t="The MOSFET body diode is a slow PN diode: its Q_rr matters in half-bridges.",
             kw=r"recovery|diode"),
    25: dict(a="Schottky leakage rises exponentially with temperature (roughly ×2 every 10 °C) and with reverse voltage. Leakage × "
               "V_R heats the junction, which raises leakage further: if the heatsink can't remove it, it runs away. Derate "
               "V_R, check leakage at T_max and keep the diode cool.",
             f=["P_leak = I_R(T) · V_R"],
             t="Datasheet 25 °C leakage looks negligible; at 125 °C it can be milliamps.",
             kw=r"Schottky"),
    26: dict(a="The capacitor supplies the load between charging peaks. Half-wave recharges once per cycle, so f_r = f_line; "
               "a full-wave bridge recharges twice, f_r = 2f_line, giving half the ripple for the same C.",
             f=["ΔV ≈ I_load / (f_r · C)", "Half-wave f_r = f; bridge f_r = 2f"],
             t="Ripple formula ignores the charging time, so it slightly overestimates ripple.",
             kw=r"rectifier|ripple|bridge"),
    27: dict(a="A clipper/limiter cuts off the part of the waveform beyond a level (diode to a reference), changing the shape. "
               "A clamper (capacitor + diode) shifts the whole waveform's DC level so its peak sits at a reference (DC "
               "restoration), keeping the shape.",
             t="A clamper needs a series capacitor; a clipper needs a series resistor.",
             kw=r"clamp|limiter"),
    28: dict(a="Choose R_s so that at minimum input and maximum load the zener still carries its minimum current: "
               "R_s = (V_in,min − V_Z)/(I_L,max + I_Z,min). Check zener power at maximum input with no load. If the load "
               "draws more than R_s can supply, the zener stops conducting and the output falls out of regulation.",
             f=["R_s = (V_in,min − V_Z)/(I_L,max + I_Z,min)", "P_Z,max = V_Z·(V_in,max − V_Z)/R_s"],
             t="Worst-case zener dissipation is at no load and maximum input, not full load.",
             kw=r"zener"),
    29: dict(a="Below about 5 V breakdown is Zener (tunnelling) with a negative tempco; above about 6 V it is avalanche with "
               "a positive tempco. Around 5–6 V they cancel, so ~5.6 V zeners (or a 6.2 V + diode) have the lowest drift.",
             t="Low-voltage zeners also have soft knees and high dynamic resistance.",
             kw=r"zener"),
    30: dict(a="Both use reverse breakdown. A zener is built for precise, continuous regulation at small currents. A TVS is "
               "built for very large, short surge currents (amps to hundreds of amps for µs–ms) with a large junction, and is "
               "specified by peak pulse power and clamping voltage, not precision.",
             t="A TVS used as a continuous regulator overheats; a zener used for surge fails.",
             kw=r"TVS|zener"),
    31: dict(a="Unidirectional: for lines that stay one polarity (DC supplies, logic); it clamps positive surges at V_C and "
               "negative ones at a forward drop. Bidirectional: for signals that swing both ways (audio, AC, CAN, RS-485 "
               "common-mode) so normal negative excursions don't make it conduct.",
             t="A unidirectional TVS on a ±10 V signal clamps every negative half-cycle.",
             kw=r"TVS"),
    32: dict(a="V_RWM (standoff): the highest normal operating voltage with negligible leakage; pick it ≥ the max line voltage. "
               "V_BR: where it starts conducting (at 1 mA). V_C: the voltage at the specified peak pulse current; this is what "
               "the protected part actually sees and must be below its absolute maximum.",
             f=["V_RWM < V_BR < V_C", "V_C ≈ V_BR + I_PP · R_dyn"],
             t="Choosing by V_BR alone: at surge current V_C can be 1.5× higher.",
             kw=r"TVS"),
    33: dict(a="ESD arrives at the connector with ns rise times. Any trace inductance between the connector and the TVS adds "
               "L·di/dt to the clamp voltage and lets the pulse couple into other traces before it is clamped. Put the TVS at "
               "the connector, route connector → TVS → IC, and give the TVS a short, wide path to ground/chassis.",
             f=["V_extra = L · di/dt (≈ 1 nH × 10 A/ns = 10 V)"],
             t="A TVS next to the IC instead of the connector lets the ESD current flow across the board.",
             kw=r"ESD|clamp"),
    34: dict(a="An ideal-diode controller drives a MOSFET as a rectifier: it turns the FET on while current flows forward "
               "(senses V_DS ≈ −20 mV) and off fast when it reverses. Drop is I·R_DS(on) (tens of mV) instead of 0.4–0.7 V. "
               "Used for OR-ing redundant supplies and reverse-battery protection.",
             f=["P = I² · R_DS(on)  vs  P = V_f · I (diode)"],
             t="Turn-off speed matters: slow controllers let reverse current discharge the bus.",
             kw=r"OR-ing|battery backup|ideal diode"),
    35: dict(a="A zener from the rail drives the SCR gate through a resistor; when the rail exceeds V_Z + V_GT the SCR fires "
               "and shorts the rail, blowing an upstream fuse (or tripping a current limit). Add a gate-cathode resistor and "
               "small capacitor against false triggering, and size the SCR for the fuse's I²t.",
             f=["V_trip ≈ V_Z + V_GT"],
             t="A crowbar latches: power must be cycled, and it needs a fuse or current limit upstream.",
             kw=r"crowbar|overvoltage"),
    36: dict(a="A polymer PTC heats up at overcurrent and its resistance jumps, limiting current; it resets when cooled. "
               "Limitations: slow trip (seconds), trip current falls with temperature, resistance stays higher after tripping, "
               "it leaks a holding current, and it ages. eFuses trip in µs with precise limits and reporting; fuses are "
               "precise and cheap but one-shot.",
             t="A PTC is not fast enough to protect semiconductors from a hard short.",
             kw=r"fuse"),
    37: dict(a="An NTC thermistor is cold (high resistance) at switch-on, limiting the capacitor inrush, then self-heats to a low "
               "resistance in normal running. If power is cycled quickly it is still hot (low R) and provides almost no "
               "limiting. Fixes: bypass relay with a resistor, or active inrush limiting.",
             f=["I_inrush ≈ V_peak / R_NTC(cold)"],
             t="NTCs also waste power continuously; a bypass relay fixes both problems.",
             kw=r"inrush"),
    38: dict(a="A metal-oxide varistor is a bidirectional voltage-dependent resistor that clamps mains surges (lightning, "
               "switching) and can absorb large energy cheaply. Each surge degrades its grains, so its clamping voltage "
               "falls and leakage rises; at end of life it can overheat or short. Use a thermal fuse/thermally protected MOV.",
             t="MOVs wear out: they need fusing and thermal protection, unlike TVS diodes.",
             kw=r"MOV|varistor|surge"),
    39: dict(a="Add a series resistor to limit the current into the IC's internal ESD diodes (to the injection-current spec, "
               "often 1–5 mA), and external Schottky clamps to the rails or a TVS/zener for larger faults. Make sure the "
               "supply rail can absorb injected current (or add a zener on the rail).",
             f=["R_series ≥ (V_fault − V_CC − 0.3) / I_inj,max"],
             t="Current injected into V_CC can lift the whole rail if the regulator can't sink.",
             kw=r"clamp|injection|ESD"),
    40: dict(a="The driven pin pushes current through the unpowered IC's ESD diode into its V_CC rail, partly powering it "
               "('phantom powering'). It can half-start, latch up, hold the bus, corrupt memory or be damaged, and the rail "
               "may not reach a proper power-on reset. Use parts with power-off protection (Ioff), series resistors, or "
               "isolate/disable drivers when the other side is off.",
             t="An LED glowing faintly with the board 'off' is the classic symptom.",
             kw=r"back-power|clamp|injection"),
    # ---------------------------------------------------------------- 3. BJT & MOSFET (41–60)
    41: dict(a="Cutoff: B-E not forward biased, I_C ≈ 0 (off switch). Active: B-E forward, B-C reverse; I_C = β·I_B, used for "
               "amplification. Saturation: both junctions forward biased; I_C is set by the external circuit, V_CE ≈ 0.1–0.3 V "
               "(on switch), and I_B > I_C/β.",
             f=["Active: I_C = β·I_B", "Saturated switch: I_B ≈ I_C/10 (forced β ≈ 10)"],
             t="In saturation I_C < β·I_B: β no longer sets the current.",
             kw=r"BJT|bipolar|transistor"),
    42: dict(a="In saturation both junctions are forward biased. V_CE(sat) = V_BE − V_BC, the difference of two forward drops, "
               "so it can be only 0.1–0.2 V even though each junction drops ~0.6–0.7 V.",
             f=["V_CE(sat) = V_BE − V_BC"],
             t="Deep saturation stores charge in the base, which slows turn-off.",
             kw=r"saturat|BJT"),
    43: dict(a="Raising V_CE widens the collector-base depletion region and narrows the effective base, so I_C rises slightly "
               "with V_CE. Extrapolated, the I_C–V_CE lines meet at −V_A (Early voltage, ~50–200 V). This gives a finite "
               "output resistance r_o = V_A/I_C, which limits gain and current-source accuracy.",
             f=["r_o = V_A / I_C", "Max intrinsic gain ≈ g_m·r_o = V_A/V_T"],
             t="r_o falls as bias current rises: high-current mirrors are less accurate.",
             kw=r"Early|current mirror|current source"),
    44: dict(a="At constant V_BE a BJT's I_C rises ~9 %/°C (V_BE falls 2 mV/°C), so the hottest device takes more current and "
               "heats further: it hogs current. Add emitter ballast resistors. A MOSFET switched hard on has R_DS(on) rising with "
               "temperature, so the hot one takes less current and they share naturally.",
             f=["ΔV_BE ≈ −2 mV/°C", "Ballast: R_E·I_E ≳ 50–100 mV"],
             t="MOSFETs only share well when fully on, not in linear mode.",
             kw=r"thermal runaway|parallel"),
    45: dict(a="Below the zero-temperature-coefficient point of the V_GS–I_D curve (low V_GS, linear-mode operation), V_th "
               "falls with temperature faster than mobility drops, so current rises with temperature. A hot spot on the die "
               "then takes more current: localised runaway (Spirito effect). Seen in hot-swap, e-fuses and linear regulators.",
             t="Modern low-R_DS(on) trench MOSFETs have small linear SOA: check the DC SOA line at temperature.",
             kw=r"SOA|linear mode|hot-swap"),
    46: dict(a="Two matched transistors with equal V_BE: a reference current set in the diode-connected device is copied to "
               "the output. Finite β causes an error of ~2/β; Early effect makes I_out vary with V_CE. Fixes: β-helper "
               "transistor, emitter degeneration resistors, Wilson or cascode mirrors for high output resistance.",
             f=["I_out ≈ I_ref / (1 + 2/β)", "Error from V_CE: ΔI/I ≈ ΔV_CE / V_A"],
             t="Mismatched temperatures between the two devices spoil the copy: keep them thermally coupled.",
             kw=r"current mirror"),
    47: dict(a="Voltage gain ≈ 1 (slightly less), output follows the input minus V_BE. Input impedance ≈ β·(R_E ∥ R_L), high; "
               "output impedance ≈ r_e + R_source/β, low. It is a current/impedance buffer, not a voltage amplifier.",
             f=["A_v ≈ R_E/(r_e + R_E) ≈ 1", "Z_in ≈ β(r_e + R_E∥R_L)", "Z_out ≈ r_e + R_s/β"],
             t="It can oscillate with capacitive loads and source inductance: add a base stopper resistor.",
             kw=r"emitter follower|follower"),
    48: dict(a="In an inverting stage with gain −A, the feedback capacitance C_bc (C_gd) appears at the input multiplied by "
               "(1 + A). That large input capacitance with the source resistance forms a low-frequency pole and limits "
               "bandwidth. Cures: cascode, lower source impedance, lower gain per stage.",
             f=["C_in,Miller = C_bc·(1 + |A_v|)", "f_pole ≈ 1/(2π·R_s·C_in)"],
             t="The same effect creates the Miller plateau during MOSFET switching.",
             kw=r"Miller|cascode"),
    49: dict(a="Enhancement mode: normally off; needs V_GS > V_th (positive for N-channel) to form a channel; almost all power "
               "MOSFETs. Depletion mode: normally on at V_GS = 0; needs negative V_GS to turn off; used for start-up circuits, "
               "current sources and normally-on switches.",
             t="Depletion devices are 'on' at power-up: design what happens before the gate driver wakes.",
             kw=r"MOSFET|FET"),
    50: dict(a="The intrinsic p-n junction from source (body) to drain. In an N-channel MOSFET it conducts when the drain goes "
               "below the source: in synchronous rectifiers and bridges during dead time, with reverse/freewheeling current. "
               "It has a high V_f (~0.7–1 V) and reverse recovery charge.",
             t="A single MOSFET can't block both polarities: back-to-back FETs are needed for true bidirectional blocking.",
             kw=r"body diode|MOSFET"),
    51: dict(a="Linear/ohmic (V_DS < V_GS − V_th): the channel acts like a voltage-controlled resistor, I_D ∝ V_DS; used as a "
               "switch (R_DS(on)). Saturation (V_DS > V_GS − V_th): the channel pinches off and I_D depends mainly on V_GS "
               "(square law); used for amplifiers and current sources.",
             f=["Sat: I_D = ½·k·(V_GS − V_th)²", "Ohmic: R ≈ 1/(k(V_GS − V_th))"],
             t="MOSFET 'saturation' means the opposite of BJT saturation.",
             kw=r"MOSFET|R_DS|FET"),
    52: dict(a="Electron mobility in silicon is about 2–3× hole mobility, so an N-channel needs about a third of the die area "
               "for the same R_DS(on). P-channels are bigger, have more gate charge and cost more for the same resistance.",
             f=["R_DS(on) ∝ 1/µ"],
             t="That's why high-side N-MOSFETs with bootstrap/charge-pump drivers dominate at high current.",
             kw=r"MOSFET|high-side"),
    53: dict(a="The SOA graph limits V_DS and I_D by R_DS(on), current, power (thermal) and second-breakdown lines for given "
               "pulse widths. In hot-swap/inrush and linear regulators the FET sits at high V_DS and current at the same time "
               "for ms, so the DC/long-pulse SOA (at real temperature) decides whether it survives.",
             f=["Energy check: P·t vs SOA line at T_case"],
             t="SOA curves are given at 25 °C case: derate them for hot boards.",
             kw=r"SOA|hot-swap|inrush"),
    54: dict(a="A logic-level MOSFET has R_DS(on) specified at V_GS = 4.5 V (or 2.5 V). A standard part is specified at 10 V; at "
               "3.3 V it may be only partly on (high R_DS(on), heating) or, near V_th max, barely on at all.",
             f=["Check R_DS(on) at your actual V_GS, not V_th"],
             t="V_th (e.g. 2 V) is where 250 µA flows, not where the FET is a good switch.",
             kw=r"logic-level|gate|MOSFET"),
    55: dict(a="V_th decreases with temperature, roughly −2 to −5 mV/°C. Hot MOSFETs turn on earlier, which matters for noise "
               "margin against Miller turn-on and for linear-mode thermal runaway.",
             f=["ΔV_th ≈ −(2…5) mV/°C"],
             t="At 150 °C a 2 V V_th part may turn on near 1.5 V: false turn-on risk rises.",
             kw=r"threshold|gate"),
    56: dict(a="Low-to-high (3.3 V → 12 V): an NPN or N-MOSFET pulls the gate/base of a PNP or P-MOSFET down, with a pull-up to "
               "12 V on the P-device gate. Or use an open-drain N-MOSFET with a pull-up to 12 V (inverting). Mind the P-FET's "
               "V_GS max (add a zener/divider if 12 V exceeds it) and the edge speed set by the pull-up.",
             t="Driving a 12 V P-FET gate directly from 3.3 V never turns it off.",
             kw=r"level shift|high-side|P-MOSFET"),
    57: dict(a="Two BJTs cascaded so the emitter current of the first drives the second: β_total ≈ β₁·β₂. Drawbacks: V_BE "
               "doubles (~1.2–1.4 V), V_CE(sat) can't go below ~V_BE (0.7–1 V) because the driver can't saturate the output, so "
               "it dissipates more, and turn-off is slow because the output base has no active discharge.",
             f=["β ≈ β₁·β₂", "V_CE(sat) ≈ V_BE2 + V_CE(sat)1 ≈ 0.9 V"],
             t="A MOSFET usually beats a Darlington as a low-loss switch.",
             kw=r"Darlington"),
    58: dict(a="A common-emitter (or source) stage feeding a common-base (gate) stage. The CB transistor holds the first stage's "
               "collector nearly fixed, so the Miller multiplication of C_bc disappears (wider bandwidth) and the output "
               "resistance rises (higher gain). The top device takes most of the voltage swing, allowing higher supply voltage.",
             f=["Gain ≈ g_m·(β·r_o) (much higher r_out)"],
             t="Cascodes need headroom: one more V_CE(sat)/V_DS(sat) per stacked device.",
             kw=r"cascode|Miller"),
    59: dict(a="During reset, boot or when the GPIO is high-impedance the gate would float; leakage or dV/dt coupling through "
               "C_gd can turn the FET partly on and burn it or energise the load. A 10–100 kΩ gate-source pull-down keeps it "
               "off by default (and discharges the gate).",
             t="Put the pull-down at the FET (gate to source), not at the MCU end of a long trace.",
             kw=r"gate|pull-down|MOSFET"),
    60: dict(a="Connect gate to source (V_GS = 0): a JFET then conducts I_DSS, a fixed current set by the device, for V_DS above "
               "pinch-off. A source resistor (gate to the bottom of it) gives V_GS < 0 and sets a lower, adjustable current.",
             f=["I_D = I_DSS(1 − V_GS/V_P)²", "Self-bias: V_GS = −I_D·R_S"],
             t="I_DSS varies 3:1 between parts: adjust R_S or select parts.",
             kw=r"JFET|current source"),
    # ---------------------------------------------------------------- 4. Op-amps (61–80)
    61: dict(a="With negative feedback and the output not saturated: (1) the output does whatever makes V+ = V− (virtual short); "
               "(2) the inputs draw no current. All the standard gain formulas come from these two rules.",
             f=["Non-inverting: G = 1 + R_f/R_g", "Inverting: G = −R_f/R_in"],
             t="They fail when the output clips, slews or runs out of loop gain at high frequency.",
             kw=r"op-amp|amplifier"),
    62: dict(a="V_OS: the input voltage needed to make the output zero; multiplied by the noise gain. I_B: the DC current the "
               "inputs need; it flows through source/feedback resistances and adds error. Cancel I_B by making the DC "
               "resistance seen by both inputs equal (R_comp = R_in ∥ R_f on the + input); then only offset current I_OS remains.",
             f=["V_out,err = V_OS·(1 + R_f/R_g) + I_B·R_f", "R_comp = R_in ∥ R_f"],
             t="Matching resistances doesn't help for CMOS/bias-compensated op-amps (I_B not matched).",
             kw=r"offset|bias current"),
    63: dict(a="GBW is a small-signal limit: closed-loop bandwidth ≈ GBW / noise gain. Slew rate is a large-signal limit: "
               "the maximum dV/dt of the output, set by internal current charging the compensation capacitor. Large fast "
               "signals hit SR before GBW.",
             f=["BW ≈ GBW / (1 + R_f/R_g)", "dV/dt_max = SR"],
             t="A '10 MHz' op-amp can still distort a 100 kHz signal if the amplitude is large.",
             kw=r"slew|bandwidth|GBW"),
    64: dict(a="A sine V_p·sin(2πft) has a maximum slope 2πf·V_p. Undistorted while that is below SR, so full-power bandwidth "
               "f_FP = SR/(2π·V_p).",
             f=["f_FP = SR / (2π·V_peak)"],
             t="Example: 0.5 V/µs at 10 V peak gives only ~8 kHz.",
             kw=r"slew"),
    65: dict(a="Many RRI op-amps use two input pairs (NMOS for the top, PMOS for the bottom). Near the hand-over region (often "
               "~1–2 V below V+) both pairs' offsets differ, so V_OS jumps as the common-mode voltage crosses it, causing "
               "distortion. Use zero-crossover RRI parts or keep the common-mode range away from it (e.g. inverting configs).",
             t="Non-inverting buffers sweep common-mode with the signal: that's where it shows.",
             kw=r"rail-to-rail|op-amp"),
    66: dict(a="In some older JFET/bipolar op-amps, driving an input beyond its common-mode range makes an input stage "
               "transistor saturate, and the output suddenly swings to the opposite rail. In a loop this can latch. Keep inputs "
               "within CM range (clamp them) or choose op-amps specified as free of phase reversal.",
             t="Sensors that can exceed the rail at power-up trigger it.",
             kw=r"phase reversal|op-amp"),
    67: dict(a="The op-amp's output resistance with C_L forms an extra pole inside the loop, eroding phase margin until it rings "
               "or oscillates. Fixes: isolation resistor (10–100 Ω) between output and C_L, feedback taken before or after "
               "with an in-loop compensation (R_iso + small C_f from output to −input), or an op-amp rated for capacitive loads.",
             f=["Extra pole f_p ≈ 1/(2π·R_out·C_L)"],
             t="Voltage-follower configuration (highest loop gain) is the most sensitive.",
             kw=r"capacitive load|oscillat|op-amp"),
    68: dict(a="Create a mid-supply reference (divider + capacitor, or a buffered V_ref) and tie the + input to it through a "
               "resistor; AC-couple the signal in. For a non-inverting stage put a capacitor in series with R_g so DC gain is 1 "
               "(output sits at V_ref). AC-couple the output too.",
             f=["V_bias = V_CC/2", "High-pass corners: 1/(2π·R·C) at each coupling cap"],
             t="Supply noise on an unbypassed divider reference goes straight to the output.",
             kw=r"single-supply|AC-coupl|op-amp"),
    69: dict(a="CMRR: how well a differential input rejects a voltage common to both inputs. PSRR: how well the output rejects "
               "supply changes. Both are high at DC (80–120 dB) but fall about 20 dB/decade with the open-loop gain, so they are "
               "poor at high frequency (switching ripple, RF).",
             f=["CMRR(dB) = 20 log(A_diff/A_cm)"],
             t="DC CMRR/PSRR specs say nothing about 500 kHz buck ripple: decouple and filter.",
             kw=r"CMRR|PSRR|differential"),
    70: dict(a="In the 3-op-amp in-amp, the input stage gives differential gain G but common-mode gain 1, so CMRR improves by "
               "G before the difference stage, whose resistors are laser-trimmed. Inputs are high impedance, so source "
               "impedance doesn't unbalance the resistors. A single difference amp relies only on resistor matching and is loaded "
               "by its source impedance.",
             f=["CMRR_total ≈ CMRR_diff·G_input"],
             t="Source impedance imbalance destroys a plain difference amp's CMRR.",
             kw=r"instrumentation|differential|in-amp"),
    71: dict(a="A difference amp only rejects common mode when R2/R1 = R4/R3 exactly. Any mismatch converts common mode to "
               "output. With tolerance ε per resistor, worst-case CMRR ≈ (1 + G)/(4ε): 1 % resistors at G = 1 give only ~34 dB.",
             f=["CMRR ≈ (1 + G) / (4ε)"],
             t="Use matched resistor networks (0.01–0.1 %) or an integrated difference amp.",
             kw=r"differential|CMRR|ratio"),
    72: dict(a="An ideal integrator has infinite DC gain: offset voltage and bias current are integrated until the output "
               "saturates. A large resistor across C limits DC gain to −R_f/R_in, turning it into a low-pass filter that "
               "integrates above f = 1/(2πR_fC). A reset switch is the alternative.",
             f=["V_out = −(1/RC)∫V_in dt", "DC gain = −R_f/R_in"],
             t="Without R_f, the output drifts to a rail even with zero input.",
             kw=r"integrat"),
    73: dict(a="An ideal differentiator's gain rises 20 dB/decade forever, amplifying high-frequency noise, and its feedback "
               "network adds a pole that makes the loop unstable. A series input resistor limits high-frequency gain and a small "
               "feedback capacitor rolls it off, giving a band-limited, stable differentiator.",
             f=["V_out = −RC·dV_in/dt", "Limit: f_max ≈ 1/(2π·R_s·C)"],
             t="A pure op-amp differentiator rings or oscillates even with no input signal.",
             kw=r"differentiat"),
    74: dict(a="An op-amp with a diode inside its feedback loop: the loop gain divides the diode drop by A_OL, so it rectifies "
               "millivolt signals accurately. Full-wave versions add a summing stage. Plain diodes lose ~0.6 V and can't "
               "rectify small signals at all.",
             f=["Effective V_f ≈ V_f / A_OL"],
             t="Speed is limited: the op-amp output must slew through 2 diode drops at each zero crossing.",
             kw=r"rectifier|superdiode|precision"),
    75: dict(a="A comparator with positive feedback: the output state shifts the threshold, so there are two thresholds and a "
               "hysteresis band that rejects noise. Inverting type: signal to the − input; the + input is fed from V_ref "
               "through R1 and from the output through R2. Superposition at the + input gives one threshold for each "
               "output state.",
             f=["V_T± = (V_ref·R2 + V_out±·R1)/(R1 + R2)",
                "Hysteresis = (V_OH − V_OL)·R1/(R1 + R2)"],
             t="Too little hysteresis still chatters; too much shifts the trip point.",
             kw=r"Schmitt|hysteresis|comparator"),
    76: dict(a="Op-amps are compensated for stability (slow), saturate their internal stages when overdriven and take µs to "
               "recover, have limited slew rate, and may have input clamp diodes that load the signal. A comparator is built "
               "for open-loop switching with ns delays and logic-compatible outputs.",
             t="Some op-amps have back-to-back input diodes: a large differential input draws big current.",
             kw=r"comparator"),
    77: dict(a="An open-drain output only pulls low; a pull-up sets the high level. Advantages: level translation (pull up to a "
               "different rail), wired-OR/AND of several outputs, easy fault signalling. Cost: the rise time is set by the "
               "pull-up and load capacitance, so it's slower and draws current when low.",
             f=["t_rise ≈ 2.2·R_pu·C_load (10–90 %)"],
             t="Strong pull-ups speed it up but exceed the sink current or raise V_OL.",
             kw=r"open-drain|pull-up|comparator"),
    78: dict(a="A TIA converts photodiode current to voltage: V_out = −I·R_f with the op-amp holding the diode at virtual "
               "ground. The diode's capacitance C_d at the input with R_f creates a zero in the noise gain that erodes phase "
               "margin; add a feedback capacitor C_f ≈ √(C_in/(2π·R_f·GBW)) for ~45–65° margin.",
             f=["V_out = −I_ph·R_f", "C_f ≈ √(C_in / (2π·R_f·GBW))", "BW ≈ 1/(2π·R_f·C_f)"],
             t="Bigger R_f gives more gain and less noise but less bandwidth.",
             kw=r"transimpedance|photodiode|TIA"),
    79: dict(a="A SAR ADC's sample capacitor kicks charge back at each acquisition. Put a small RC (e.g. 10–50 Ω and a C ≥ 10–20× "
               "the sample cap) right at the input: the C supplies the charge, the R isolates the op-amp from that capacitive "
               "load. The driver must settle to ½ LSB within the acquisition time.",
             f=["Settling: t_acq ≥ (N+1)·ln2·τ_RC (to ½ LSB)", "C_filter ≥ 20 × C_sample"],
             t="Too big an R can't settle in time; too small an R makes the op-amp oscillate.",
             kw=r"ADC|SAR|kickback"),
    80: dict(a="It continuously measures and cancels its own offset (chopping the input or auto-zeroing with a nulling "
               "amplifier), giving µV offset, almost no drift and no 1/f noise. Trade-offs: chopping ripple and spurs at the "
               "chopper frequency, charge injection glitches, higher wideband noise and limited bandwidth.",
             t="Signals near the chopping frequency can alias or intermodulate.",
             kw=r"chopper|auto-zero|zero-drift|offset"),
    # ---------------------------------------------------------------- 5. LDOs & references (81–100)
    81: dict(a="A reference (bandgap) feeds an error amplifier, which compares it with a fraction of V_out from the feedback "
               "divider and drives the pass element (transistor) until they're equal. The pass element drops the excess "
               "voltage V_in − V_out as heat.",
             f=["V_out = V_ref·(1 + R1/R2)", "P = (V_in − V_out)·I_out + V_in·I_Q"],
             t="It's a feedback loop: it needs compensation and can oscillate with the wrong output capacitor.",
             kw=r"LDO|regulator"),
    82: dict(a="NPN Darlington (classic 78xx): dropout ~2 V, stable, low I_Q waste. PNP: dropout ~0.3–0.5 V, but base current "
               "goes to ground (high I_GND, worse near dropout). PMOS: low dropout set by R_DS(on)·I, tiny I_Q, gate needs no "
               "DC current. NMOS: lowest dropout and fastest, but needs a gate drive above V_out (bias rail or charge pump).",
             f=["V_dropout(MOS) ≈ I_out·R_DS(on)"],
             t="'LDO' with a PNP pass element can burn tens of mA of ground current near dropout.",
             kw=r"LDO|regulator"),
    83: dict(a="An NMOS pass device is a source follower: V_out = V_gate − V_GS. To get V_out close to V_in, the gate must sit "
               "above V_in by V_GS (1–2 V). So it needs a separate higher bias rail or an internal charge pump.",
             t="Without the bias rail the dropout becomes V_GS (> 1 V), not the R_DS(on) drop.",
             kw=r"LDO|charge pump"),
    84: dict(a="I_Q: current the regulator uses itself at no load. I_GND: total current out of the ground pin at a given load "
               "(I_Q + drive current). In a PNP LDO the pass transistor's base current flows to ground; near dropout the PNP "
               "saturates, β collapses and the error amp drives a lot of base current, so I_GND spikes.",
             f=["I_GND = I_Q + I_out/β (PNP)"],
             t="Battery standby budgets must use I_GND at real load, not the headline I_Q.",
             kw=r"LDO|quiescent"),
    85: dict(a="PSRR is set by loop gain: high (60–80 dB) at low frequency, falling above the loop bandwidth (tens of kHz). "
               "At high frequency the output capacitor and layout dominate. PSRR also collapses as headroom approaches dropout "
               "(pass device leaves saturation/linear region) and usually worsens at high load current.",
             t="An LDO right after a 500 kHz buck removes much less ripple than its DC PSRR suggests.",
             kw=r"PSRR|LDO"),
    86: dict(a="Many LDOs (especially older PNP/PMOS designs) rely on the zero formed by the output capacitor's ESR to add phase "
               "near crossover. Too little ESR: no zero, low phase margin, oscillation. Too much ESR: the zero is too low and "
               "the high-frequency gain stays high, also unstable, and transient steps grow (ESR × ΔI).",
             f=["f_zero = 1/(2π·ESR·C_out)"],
             t="Datasheets give a stable ESR window vs load current: stay inside it.",
             kw=r"LDO|ESR"),
    87: dict(a="A ceramic capacitor's ESR (a few mΩ) is below the required minimum, so the compensating zero disappears and "
               "the LDO can oscillate or ring badly, especially at light load. Fix: use a 'cap-free/any-cap' LDO, add a small "
               "series resistor (0.2–1 Ω) with the ceramic, or use the specified tantalum/electrolytic.",
             t="It may look fine on the bench at one load and oscillate at another temperature or load.",
             kw=r"LDO|ceramic|ESR"),
    88: dict(a="Pass dissipation is (V_in − V_out)·I_out plus V_in·I_GND. Junction temperature is ambient plus power times the "
               "thermal resistance junction-to-ambient for the real PCB copper.",
             f=["P = (V_in − V_out)·I_out + V_in·I_GND", "T_J = T_A + P·θ_JA"],
             t="θ_JA in the datasheet is for a JEDEC test board: your board may be much worse (or better).",
             kw=r"LDO|junction temperature|thermal"),
    89: dict(a="Put a resistor in series with the LDO input so it drops part of the excess voltage: R ≤ (V_in,min − V_out − "
               "V_dropout)/I_max, so the LDO keeps headroom at full load. The resistor takes I²R of the heat on a separate area "
               "of board. Or pre-regulate with a buck and use the LDO only for the last few hundred mV.",
             f=["R ≤ (V_in,min − V_out − V_DO) / I_max", "P_R = I²R"],
             t="At light load the resistor drops less, so the LDO still sees the full input voltage.",
             kw=r"LDO|series resistor"),
    90: dict(a="Line regulation: change of V_out for a change of V_in (at fixed load), e.g. mV/V or %/V. Load regulation: change "
               "of V_out from no load to full load (at fixed V_in), set by loop gain and the output resistance of traces.",
             f=["Line reg = ΔV_out/ΔV_in", "Load reg = ΔV_out/ΔI_out"],
             t="PCB trace resistance after the sense point adds 'load regulation' the LDO can't fix: sense at the load.",
             kw=r"regulation|LDO"),
    91: dict(a="When the load steps, the loop needs time (≈ 1/bandwidth) to respond; until then the output capacitor supplies "
               "or absorbs the difference, so V_out dips (load step up) or overshoots (load step down). The size depends on "
               "ESR × ΔI, ESL × di/dt, loop bandwidth and C_out.",
             f=["ΔV ≈ ESR·ΔI + ΔI·t_response/C_out"],
             t="Light-load overshoot recovers slowly if the LDO can't sink current.",
             kw=r"transient|LDO|load step"),
    92: dict(a="C_FF across the top feedback resistor adds a zero (and pole) that raises loop gain and phase near crossover, "
               "speeding the transient response, and bypasses the divider's gain for the reference noise, so output noise is "
               "multiplied by ~1 instead of (1 + R1/R2) at higher frequencies.",
             f=["f_z = 1/(2π·R1·C_FF)"],
             t="Too big a C_FF can reduce phase margin or slow start-up: follow the datasheet range.",
             kw=r"feed-forward|LDO"),
    93: dict(a="Most LDOs have a parasitic body diode (PMOS) or path from output to input: if V_in falls below V_out the output "
               "capacitor discharges backwards through it, which can exceed the pass device's current rating and damage it. "
               "Add an external Schottky from V_out to V_in, or choose an LDO with reverse-current protection.",
             t="Large output capacitance + input short = big reverse surge.",
             kw=r"reverse current|LDO"),
    94: dict(a="A zener (or reference) sets V_ref, an op-amp compares it with a divided-down V_out and drives the base of an NPN "
               "series pass transistor (emitter follower) from the input. Add a base current-limit (sense resistor + transistor), "
               "output capacitor and loop compensation.",
             f=["V_out = V_Z·(1 + R1/R2)", "P_pass = (V_in − V_out)·I_out"],
             t="The op-amp output must reach V_out + V_BE: check its swing from the input supply.",
             kw=r"regulator|zener|emitter follower"),
    95: dict(a="Foldback current limiting reduces the allowed current as V_out falls: at a short circuit (V_out ≈ 0) the "
               "current is limited to a fraction of the full-load limit, so pass-element dissipation V_in·I_sc stays safe.",
             t="Foldback can stop start-up into constant-current or heavy capacitive loads ('lock-up').",
             kw=r"foldback|current limit"),
    96: dict(a="A bandgap adds a PTAT voltage (proportional to absolute temperature, from the ΔV_BE of two transistors at "
               "different current densities) to V_BE (which falls ~2 mV/°C). Choosing the gain so the tempcos cancel gives "
               "≈ the silicon bandgap voltage extrapolated to 0 K, about 1.2–1.25 V.",
             f=["V_ref = V_BE + K·(kT/q)·ln(N) ≈ 1.23 V"],
             t="Bandgaps have a curvature (parabolic) drift: specs are box-method ppm/°C over a range.",
             kw=r"bandgap|reference"),
    97: dict(a="Shunt reference (TL431, zener-like): sits across the load with a series resistor; simple, any output voltage, "
               "but the resistor wastes current at light load and limits the maximum load. Series reference: a regulator-like "
               "output that sources current, low quiescent, more accurate and efficient, but limited voltage options.",
             t="A shunt reference's series resistor must be sized for the maximum load plus minimum cathode current.",
             kw=r"reference|TL431|shunt"),
    98: dict(a="The TL431 regulates its REF pin to 2.5 V: with a divider from the output, V_out = 2.5·(1 + R1/R2), so it can clamp "
               "a rail or sink current like an adjustable zener. In isolated supplies its cathode drives an optocoupler LED: "
               "when V_out rises, more current flows, the opto tells the primary controller to reduce power.",
             f=["V_out = 2.495·(1 + R1/R2)", "I_K,min ≈ 1 mA for regulation"],
             t="Give the TL431 its minimum cathode current (bias resistor across the opto LED).",
             kw=r"TL431|optocoupler"),
    99: dict(a="Long-term drift: slow change of output over time (ppm/√kHr), mostly from package stress relaxation; burn-in "
               "reduces it. Thermal hysteresis: the output doesn't return to the same value after a temperature cycle (ppm), "
               "again from mechanical stress. Both matter as much as tempco for precision ADC references.",
             t="PCB flex and mounting stress shift a reference: use slots/ceramic packages and place away from board edges.",
             kw=r"reference|drift"),
    100: dict(a="Not directly: tiny differences in output voltage make one LDO supply nearly all the current (and current-limit). "
                "Use parts designed for paralleling (current-sharing, e.g. with ballast resistors and a shared reference), "
                "or add small ballast resistors (tens of mΩ) at each output and accept the load-regulation loss.",
              f=["Share error ≈ ΔV_out / R_ballast"],
              t="Two identical LDOs at 3.300 and 3.305 V: the higher one does all the work.",
              kw=r"LDO|parallel"),
    # ---------------------------------------------------------------- 6. Switching converters (101–120)
    101: dict(a="From volt-second balance in CCM (ideal): buck D = V_out/V_in; boost D = 1 − V_in/V_out; inverting buck-boost "
                "D = |V_out|/(V_in + |V_out|).",
              f=["Buck: V_out = D·V_in", "Boost: V_out = V_in/(1 − D)", "Buck-boost: V_out = −V_in·D/(1 − D)"],
              t="Real duty cycles are higher: add switch, diode and DCR drops.",
              kw=r"buck|boost"),
    102: dict(a="In steady state the inductor current ends each cycle where it started, so the average inductor voltage is zero: "
                "(V on-time) × t_on = (V off-time) × t_off. This gives the conversion ratios of every converter.",
              f=["V_L,on·D·T = V_L,off·(1 − D)·T"],
              t="A DC offset in the volt-seconds walks the inductor into saturation.",
              kw=r"buck|boost|volt-second"),
    103: dict(a="In steady state the capacitor voltage returns to the same value each cycle, so the average capacitor current is "
                "zero: all DC flows to the load and only the ripple current flows in the capacitor.",
              f=["∫ i_C dt over one period = 0"],
              t="Charge balance gives the output ripple: ΔV = ΔQ/C.",
              kw=r"buck|boost|ripple"),
    104: dict(a="CCM: inductor current never reaches zero. DCM: current falls to zero and stays there for part of the cycle "
                "(light load, small L); the conversion ratio then depends on load. BCM/CrM: the next cycle starts exactly when "
                "current hits zero (variable frequency, used in PFC and QR flyback).",
              f=["Boundary: I_out = ΔI_L/2"],
              t="DCM changes the control dynamics: the double pole becomes a single pole.",
              kw=r"buck|boost|DCM"),
    105: dict(a="In DCM each cycle transfers a fixed energy ½L·I_pk² to the output regardless of V_out. With no load to absorb it, "
                "the output capacitor keeps charging: V_out rises until something fails, unless the controller skips pulses "
                "(minimum on-time limits this) or there's a dummy load or OVP.",
              f=["P = ½·L·I_pk²·f_sw"],
              t="Open-loop or no-load testing of a boost can destroy the output capacitor.",
              kw=r"boost"),
    106: dict(a="A synchronous buck's low-side MOSFET conducts both ways, so at light load the inductor current goes negative "
                "and energy flows back from output to input (forced CCM): efficiency drops at light load. Diode emulation turns "
                "the low side off at zero current (DCM), and PFM/burst skips cycles.",
              t="Forced CCM keeps fixed frequency (good for EMI) at the cost of light-load efficiency.",
              kw=r"buck|synchronous"),
    107: dict(a="PWM: fixed frequency, low ripple, predictable EMI spectrum, but switching losses dominate at light load. PFM/burst: "
                "switches only when needed, much higher light-load efficiency, but variable frequency (possibly audible), higher "
                "ripple and a less predictable EMI spectrum.",
              t="Burst mode can make MLCCs and inductors whine in the audio band.",
              kw=r"buck|PFM|burst"),
    108: dict(a="Two half-bridges around one inductor: it runs as a buck when V_in > V_out (output leg on), a boost when V_in < V_out "
                "(input leg on), and a buck-boost/mixed mode around V_in ≈ V_out, often switching both legs or alternating to "
                "avoid a dead band. Non-inverting, high efficiency, used for battery systems.",
              t="The transition region needs care to avoid output glitches and efficiency dips.",
              kw=r"buck-boost|boost"),
    109: dict(a="SEPIC: non-inverting step-up/step-down with two inductors (or coupled) and a series coupling capacitor that "
                "transfers energy and gives DC isolation (input-output short-circuit protection, true shutdown). Downsides: the "
                "capacitor carries high RMS ripple current, more components, and a complex fourth-order control loop.",
              f=["V_out = V_in·D/(1 − D)"],
              t="The coupling capacitor must handle large ripple current: size it for I_rms, not capacitance.",
              kw=r"SEPIC"),
    110: dict(a="Ćuk: inverting step-up/down converter with an inductor in both the input and output paths and an energy-transfer "
                "capacitor. Because inductors sit in series with both input and output, both currents are continuous (low "
                "ripple, good EMI), unlike a buck (pulsed input) or boost (pulsed output).",
              f=["V_out = −V_in·D/(1 − D)"],
              t="Output is negative and the loop is fourth order.",
              kw=r"Ćuk|Cuk"),
    111: dict(a="A boost's inductor and diode (or the synchronous FET's body diode) form a direct path from V_in to V_out. With the "
                "switch off, V_out ≈ V_in − V_f: the load stays powered and a short on the output draws uncontrolled current.",
              t="Shutdown pin ≠ load disconnect on a basic boost.",
              kw=r"boost"),
    112: dict(a="Add a switch in the path: an input or output PMOS/back-to-back MOSFET load switch, or use a synchronous boost with "
                "true load disconnect (body diode of the synchronous FET can be reversed/back-gated), or use a SEPIC whose coupling "
                "capacitor blocks DC.",
              t="A single PMOS still conducts through its body diode: orient or double it.",
              kw=r"boost|load switch"),
    113: dict(a="A flyback is an isolated buck-boost. Its 'transformer' is really a coupled inductor: energy is stored in the core's "
                "air gap while the primary switch is on (secondary diode blocked), then released to the secondary when the switch "
                "turns off.",
              f=["E = ½·L_p·I_pk²", "V_out ≈ V_in·(N_s/N_p)·D/(1 − D) (CCM)"],
              t="Primary and secondary never conduct at the same time, unlike a real transformer.",
              kw=r"flyback"),
    114: dict(a="The leakage inductance's energy can't transfer to the secondary. At turn-off it rings with the switch capacitance "
                "and produces a voltage spike on top of V_in + reflected voltage. An RCD clamp (or TVS/zener) absorbs it to keep "
                "the MOSFET below its V_DS rating.",
              f=["P_clamp ≈ ½·L_leak·I_pk²·f_sw·V_c/(V_c − V_reflected)"],
              t="Clamp voltage set too close to the reflected voltage makes the clamp burn a lot of power.",
              kw=r"flyback|clamp|snubber"),
    115: dict(a="Flyback: stores energy in a gapped core, simplest, no output inductor, multiple outputs easy, best below ~100–150 W. "
                "Forward: true transformer action (energy passes directly), needs an output inductor and a core-reset scheme "
                "(reset winding, active clamp or RCD) because the magnetising flux must return to zero each cycle; better for "
                "higher power and lower ripple.",
              t="A forward converter's duty cycle is limited by reset time (often ≤ 50 %).",
              kw=r"flyback|forward"),
    116: dict(a="All drive the transformer in both directions, using the core better. Push-pull: two switches, centre-tapped primary, "
                "low-side drive, suits low input voltage. Half-bridge: two switches and a capacitor divider, each switch sees V_in, "
                "medium power. Full-bridge: four switches, full V_in across the primary, highest power (kW).",
              t="Push-pull switches see 2 × V_in plus spikes; flux walking can saturate the core.",
              kw=r"push-pull|half-bridge|full-bridge|isolated"),
    117: dict(a="An LLC uses a resonant tank (L_r, C_r and magnetising L_m) driven by a half/full bridge near resonance. Operating "
                "above the lower resonance keeps the current lagging, so the switch's body diode conducts before turn-on and "
                "the MOSFET turns on at zero voltage (ZVS): no C_oss loss, low EMI, high frequency and efficiency.",
              f=["f_r = 1/(2π√(L_r·C_r))", "Gain controlled by frequency"],
              t="Below the lower resonance ZVS is lost (capacitive region): hard switching and possible failure.",
              kw=r"LLC|ZVS|resonant"),
    118: dict(a="A switched-capacitor converter moves charge between capacitors to give fixed ratios (2:1, 1:2, −1). Charging a "
                "capacitor to a different voltage always loses energy, so for ratios other than the native one the efficiency "
                "is roughly V_out/(ratio × V_in), like a linear regulator in series.",
              f=["η ≈ V_out / (k·V_in) for a k× pump"],
              t="Good at fixed ratios, poor for regulation across a wide range.",
              kw=r"charge pump"),
    119: dict(a="Shifting each phase by 360°/N makes the ripple currents of the phases partly cancel at the output (and input): "
                "the effective ripple frequency is N × f_sw, ripple amplitude falls, and each phase carries 1/N of the current, "
                "so components are smaller and transients faster.",
              t="Ripple cancels completely only at specific duty cycles (D = k/N).",
              kw=r"multiphase|buck"),
    120: dict(a="A buck draws pulsed input current. With N interleaved phases the pulses are staggered, so the input capacitor sees "
                "a smoother current with a lower RMS value at N × f_sw: fewer, smaller input capacitors and less conducted EMI.",
              f=["Single phase: I_Cin,rms ≈ I_out·√(D(1 − D))"],
              t="Phases must share current well, or cancellation and thermal balance suffer.",
              kw=r"multiphase|input capacitor|buck"),
    121: dict(a="Higher f_sw shrinks inductors and capacitors (ripple ∝ 1/f) and allows faster loops, but switching, gate-drive "
                "and C_oss losses rise in proportion to f, and faster edges/higher harmonics make EMI harder. The optimum is "
                "where conduction + core losses balance switching losses for the size you need.",
              f=["P_sw ∝ f_sw", "ΔI_L ∝ 1/(L·f_sw)"],
              t="Avoid placing f_sw harmonics in protected bands (e.g. AM 530–1800 kHz in automotive).",
              kw=r"buck|switching loss|EMI"),
    122: dict(a="Controllers can't make arbitrarily short pulses (blanking, driver delays): t_on,min of 50–150 ns. Since "
                "t_on = D/f_sw = V_out/(V_in·f_sw), a high V_in to low V_out ratio at high f_sw needs a shorter pulse than "
                "possible; the converter then skips pulses or loses regulation.",
              f=["t_on = V_out / (V_in · f_sw) ≥ t_on,min"],
              t="48 V → 1 V at 2 MHz needs a 10 ns pulse: lower f_sw or use two stages.",
              kw=r"buck"),
    123: dict(a="When V_in approaches V_out, the buck needs D → 100 %, but most controllers need a minimum off-time (to refresh "
                "the bootstrap or sense current). V_out then follows V_in minus the switch/inductor drops (dropout). Some "
                "parts allow 100 % duty with a charge pump for the high-side gate.",
              f=["V_out,max ≈ D_max·V_in − I·(R_DS(on) + DCR)"],
              t="A 5 V buck from a sagging 5 V battery input can't regulate: plan for dropout.",
              kw=r"buck|dropout"),
    124: dict(a="Output ripple has a capacitive part (the triangle ripple current charging C), an ESR part (ripple current × ESR, "
                "a triangle in phase with the current) and an ESL part (spikes at switching edges). With ceramics the capacitive "
                "term dominates; with electrolytics the ESR term.",
              f=["ΔV_C = ΔI_L/(8·f_sw·C)", "ΔV_ESR = ΔI_L·ESR", "ΔV_ESL ≈ ESL·di/dt"],
              t="MLCC DC-bias loss can triple the capacitive term.",
              kw=r"buck|ripple"),
    125: dict(a="The input capacitor supplies a square-wave current (I_out while the high side is on, zero otherwise), whose RMS "
                "is large: up to I_out/2 at D = 50 %. The output capacitor only sees the small triangular inductor ripple "
                "(ΔI_L/√12) because the inductor smooths the current.",
              f=["I_Cin,rms = I_out·√(D(1 − D))", "I_Cout,rms = ΔI_L/√12"],
              t="Input capacitors overheat when sized only for capacitance.",
              kw=r"input capacitor|buck"),
    # ---------------------------------------------------------------- 7. Gate drivers & switching (126–145)
    126: dict(a="Driving the gate with constant current: V_GS rises (charging C_gs, Q_gs) until V_th and then the plateau; "
                "during the plateau V_DS falls while the charge goes into C_gd (Q_gd, Miller); after that V_GS rises again to "
                "the drive voltage, fully enhancing the channel. Q_g is the total charge to reach the drive voltage.",
              f=["Q_g = Q_gs + Q_gd + Q_rest", "t_switch ≈ Q_gd / I_gate"],
              t="Switching loss happens mainly during Q_gs2 and the Miller plateau, not all of Q_g.",
              kw=r"gate charge|gate|MOSFET"),
    127: dict(a="During the plateau the drain voltage is swinging, so the gate current is all absorbed by C_gd (dV_DS/dt × C_gd) "
                "and V_GS stays at the level needed to carry the load current (V_th + I_D/g_fs). Only after V_DS has fallen "
                "can V_GS rise further.",
              f=["I_g = C_gd · dV_DS/dt", "V_plateau ≈ V_th + I_D/g_fs"],
              t="Higher load current raises the plateau voltage and slows switching.",
              kw=r"Miller|gate"),
    128: dict(a="Each cycle the driver delivers Q_g at V_GS and dumps it on discharge, so the driver/gate resistors dissipate "
                "Q_g·V_drive per cycle. It splits between the driver's internal resistance and the external/internal gate "
                "resistors.",
              f=["P_drive = Q_g · V_drive · f_sw", "Average gate current I_g = Q_g · f_sw"],
              t="It is not ½CV²f with C_iss: C_iss is nonlinear, use Q_g from the datasheet.",
              kw=r"gate|driver"),
    129: dict(a="Turn-on: V–I overlap during current rise (t_ri) and voltage fall (t_fv), plus C_oss discharge and the opposite "
                "diode's reverse recovery. Turn-off: voltage rise and current fall overlap. Plus gate-drive loss.",
              f=["P_sw ≈ ½·V·I·(t_on + t_off)·f_sw", "+ Q_rr·V·f + ½·C_oss·V²·f"],
              t="Diode reverse recovery often dominates hard-switched turn-on loss.",
              kw=r"switching loss|switch"),
    130: dict(a="The MOSFET's output capacitance is charged to V_in at turn-off; at hard turn-on that stored energy is dumped "
                "inside the channel every cycle. It doesn't depend on load current, so it dominates at light load and high "
                "frequency, and is why soft/zero-voltage switching is used at high V and f.",
              f=["P_Coss ≈ ½·C_oss,eq·V_in²·f_sw (use E_oss from datasheet)"],
              t="C_oss is strongly nonlinear: use the energy-related E_oss, not C_oss at one voltage.",
              kw=r"C_oss|switching loss|ZVS"),
    131: dict(a="When the high side turns on, the switch node's fast dV/dt pushes current through the low-side C_gd into its gate; "
                "if V_GS rises above V_th, both conduct (shoot-through). Prevent with a strong low-impedance turn-off path "
                "(separate turn-off pin, small R_g,off), negative gate bias, a low C_gd/C_gs ratio MOSFET, slower dV/dt or "
                "Miller clamp.",
              f=["ΔV_GS ≈ C_gd/(C_gd + C_gs) · ΔV_DS (worst case)"],
              t="Hot MOSFETs have lower V_th: it gets worse at temperature.",
              kw=r"Miller|shoot-through|half-bridge|gate"),
    132: dict(a="The gate resistor slows turn-on (limiting dV/dt, EMI and the opposite diode's recovery current) while the "
                "diode bypasses it at turn-off, discharging the gate fast. That speeds turn-off (lower loss), increases dead-time "
                "margin against shoot-through and holds the gate low against Miller turn-on.",
              t="A diode's forward drop leaves the gate at ~0.7 V: add a resistor in series with the diode or a PNP pull-down for full discharge.",
              kw=r"gate resistor|gate"),
    133: dict(a="When the low side (or the switch node) is at ground, the bootstrap capacitor charges from V_DD through a diode. "
                "When the high side turns on, the switch node rises and the capacitor floats with it, giving the high-side driver "
                "V_DD above the source. Size C_boot to supply Q_g plus leakage with small droop.",
              f=["C_boot ≥ (Q_g + I_leak·t_on,max) / ΔV_allowed", "Typical C_boot ≥ 10 × C_iss"],
              t="Use a fast, low-leakage bootstrap diode; its recovery and leakage matter.",
              kw=r"bootstrap|high-side"),
    134: dict(a="With no off-time, the switch node never returns to ground, so the bootstrap capacitor can't recharge; it slowly "
                "discharges through leakage and driver current, V_GS falls, the MOSFET heats as R_DS(on) rises, and UVLO "
                "eventually turns it off. Fix: enforce a minimum off-time, a charge pump or an isolated supply.",
              t="Dropout at 100 % duty is exactly where a buck's bootstrap fails.",
              kw=r"bootstrap"),
    135: dict(a="During dead time the inductor current freewheels through the low-side body diode, so the switch node goes to "
                "−V_f, and parasitic inductance (L·di/dt) at the edges pushes it further negative (several volts). The HS pin "
                "of a bootstrap driver can't go too far below ground: it latches up or breaks down. Fixes: short dead time, "
                "Schottky across the low side, tight layout, gate drivers rated for negative SW.",
              f=["V_SW,min ≈ −V_f − L_par·di/dt"],
              t="Measure the SW undershoot with a short ground spring, not a long clip.",
              kw=r"dead time|SW node|half-bridge"),
    136: dict(a="If both switches of a leg are on together (overlap from delays, Miller turn-on), the supply is shorted through "
                "them: huge current pulses, heating and failure. Dead time (both off) prevents it; choose it longer than the "
                "worst-case turn-off delay + fall time minus turn-on delay (over temperature and part spread), but short enough "
                "to limit body-diode conduction loss.",
              f=["t_dead ≥ t_d(off),max + t_f,max − t_d(on),min + margin"],
              t="Too long a dead time adds diode loss and output distortion (in motor drives).",
              kw=r"shoot-through|dead time|half-bridge"),
    137: dict(a="With a common source pin, the load current's di/dt through the source lead inductance (L·di/dt) subtracts from "
                "the gate drive, slowing switching and causing oscillations. A separate Kelvin source pin returns the gate drive "
                "loop without the power current, so switching is faster and cleaner.",
              f=["V_GS,effective = V_drive − L_s·di/dt"],
              t="Connect the driver return to the Kelvin pin only, never also to power ground near the FET.",
              kw=r"Kelvin|gate|source"),
    138: dict(a="Si MOSFET: cheap, best below ~200 V and up to ~600 V with superjunction. IGBT: high voltage/current, low "
                "conduction loss at high current, but tail current limits frequency (~20 kHz). SiC MOSFET: 650–1700 V, fast, low "
                "loss, high temperature, ideal for EV inverters/chargers. GaN HEMT: < 650 V, fastest, no Q_rr, high-frequency "
                "compact supplies.",
              t="SiC/GaN's fast edges make EMI, gate drive and layout much harder.",
              kw=r"IGBT|SiC|GaN"),
    139: dict(a="GaN HEMTs have no p-n body diode, so no stored charge (Q_rr = 0). But they still conduct in reverse during dead "
                "time: the channel turns on when the drain goes below source by about V_th plus the negative off-gate voltage, "
                "giving a reverse drop of 2–3 V or more. That loss at high current makes short dead times essential.",
              f=["V_reverse ≈ V_th + |V_GS,off| + I·R"],
              t="A negative turn-off gate voltage makes GaN's dead-time loss worse.",
              kw=r"GaN"),
    140: dict(a="Check isolation rating (basic/reinforced, V_IORM, surge), CMTI (≥ 100 kV/µs for SiC), propagation delay and "
                "its matching, peak drive current, UVLO and features (Miller clamp, DESAT, soft turn-off). Optocoupler drivers "
                "are robust but slower, drift with age and have lower CMTI; capacitive/magnetic isolators are faster, more stable "
                "and higher CMTI.",
              t="Propagation-delay mismatch between drivers eats into the dead time.",
              kw=r"gate driver|isolat"),
    141: dict(a="The maximum rate of change of voltage between the isolated sides (kV/µs) the driver can withstand without output "
                "glitches or latching. In a half-bridge the high-side driver's reference swings with the switch node, so CMTI must "
                "exceed the switching dV/dt with margin (SiC/GaN: 50–200 kV/µs).",
              f=["CMTI > dV/dt of the switch node"],
              t="Isolation-barrier capacitance also couples common-mode current: keep it low.",
              kw=r"CMTI|isolat|gate driver"),
    142: dict(a="When on, V_CE (V_DS) should be low; in a short circuit the device desaturates and V_CE rises. A DESAT pin senses "
                "V_CE through a high-voltage diode after a blanking time; if it exceeds a threshold (≈ 7–9 V for IGBT) the "
                "driver turns off softly within the short-circuit withstand time (~2–10 µs; SiC only ~2–3 µs).",
              f=["Trip when V_CE > V_DESAT after t_blank"],
              t="SiC's short-circuit time is much shorter than an IGBT's: the DESAT circuit must react faster.",
              kw=r"DESAT|short-circuit|IGBT"),
    143: dict(a="The gate loop's inductance (driver, traces, package) with the MOSFET's gate capacitance forms an LC tank that "
                "rings at switching edges, possibly crossing V_th and causing false turn-on or oscillation in parallel FETs. A "
                "gate resistor (or a ferrite bead, lossy at high frequency) damps it; keep the gate loop small.",
              f=["Damped when R_g ≥ 2√(L_loop/C_iss)"],
              t="Parallel MOSFETs need individual gate resistors to stop them oscillating against each other.",
              kw=r"gate|ringing"),
    144: dict(a="Use the same part and batch, a symmetrical layout (equal source inductance and drain paths), individual gate "
                "resistors per device, a Kelvin/common source return, good thermal coupling, and drive them hard so they share "
                "statically (positive R_DS(on) tempco). Dynamic sharing during switching depends on layout symmetry and V_th spread.",
              t="Sharing is good in the on-state but poor during switching if source inductances differ.",
              kw=r"parallel"),
    145: dict(a="E_AS is the single-pulse avalanche energy the MOSFET can absorb when an unclamped inductive load drives it into "
                "breakdown (rated at a starting T_J and current, falling with temperature); E_AR is the repetitive rating. "
                "Designs should normally clamp below breakdown rather than rely on it.",
              f=["E ≈ ½·L·I²·V_BR/(V_BR − V_DD)"],
              t="Avalanche ratings drop sharply at high junction temperature.",
              kw=r"avalanche|flyback diode|relay coil"),
    # ---------------------------------------------------------------- 8. Control & magnetics (146–160)
    146: dict(a="Voltage mode: the error amplifier output is compared with a fixed ramp; simple, good noise immunity, but the LC "
                "double pole needs Type III compensation and line response is slow. Peak current mode: an inner loop compares "
                "the inductor current with the error signal; inherent current limiting, the plant becomes single-pole (Type II "
                "is enough), better line rejection and easy paralleling, but noise-sensitive and needs slope compensation.",
              t="Current mode needs leading-edge blanking to ignore the turn-on current spike.",
              kw=r"current-mode|control loop|loop compensation"),
    147: dict(a="In peak current mode at D > 50 %, a small perturbation in inductor current grows each cycle instead of decaying "
                "(subharmonic instability). Adding an artificial ramp to the sensed current (or subtracting from the control "
                "voltage) with slope ≥ half the inductor's down-slope makes it decay.",
              f=["S_e ≥ ½·S_f (S_f = inductor down-slope)", "Commonly S_e = S_f for one-cycle damping"],
              t="Too much slope compensation turns it back into voltage-mode behaviour.",
              kw=r"slope compensation|current-mode"),
    148: dict(a="An oscillation at half the switching frequency: alternate cycles have wide and narrow duty cycles, so the inductor "
                "current alternates between large and small ripple. It appears in peak current mode at D > 50 % without enough "
                "slope compensation (a double pole at f_sw/2 with low damping).",
              f=["Appears at f_sw/2"],
              t="On a scope it looks like jitter on the switch node at high duty or low input voltage.",
              kw=r"subharmonic|current-mode"),
    149: dict(a="In boost, buck-boost and flyback converters, increasing D first reduces output current (the switch is on longer "
                "so the diode conducts less) before the inductor current builds up: the response initially goes the wrong way. "
                "That zero adds gain and phase lag, so crossover must be well below it (≈ 1/5 of f_RHPZ).",
              f=["Boost: f_RHPZ = R_L·(1 − D)² / (2π·L)"],
              t="The RHPZ moves lower at high load and low input voltage: design the loop for that corner.",
              kw=r"right-half-plane|RHP|boost"),
    150: dict(a="Type II (integrator + one zero + one pole) gives up to ~90° phase boost: enough for current-mode converters and "
                "for voltage mode with ESR-dominant outputs. Type III (two zeros + poles) gives up to ~180° boost, needed to cancel "
                "the LC double pole in voltage mode with low-ESR ceramics.",
              t="Type III with an op-amp also needs the feedback divider in the loop; with a transconductance amp it's awkward.",
              kw=r"Type II|Type III|loop compensation|control loop"),
    151: dict(a="Typical targets: phase margin ≥ 45° (aim 50–70° over line, load and temperature) and gain margin ≥ 10 dB "
                "(6 dB minimum), with crossover about 1/10–1/5 of f_sw (below any RHP zero).",
              f=["PM ≥ 45°", "GM ≥ 10 dB", "f_c ≈ f_sw/10"],
              t="Margins must hold at every corner: low V_in, full load, cold capacitors, aged ESR.",
              kw=r"phase margin|control loop|stability"),
    152: dict(a="Break the loop with a small injection resistor at the feedback path, inject a swept sine from a frequency "
                "response analyser through an isolation (injection) transformer across it, and measure the signals on both sides "
                "(ratio and phase) with two probes. The FRA computes loop gain and phase at each frequency.",
              f=["T(f) = V_return / V_inject (measured across R_inj)"],
              t="Keep injection small (tens of mV) so the converter stays linear.",
              kw=r"loop gain|Bode|control loop"),
    153: dict(a="The injection point must be where impedance looking one way is low and the other way high, so the injected signal "
                "isn't loaded and the measurement equals the true loop gain. The output side (low impedance) into the top of "
                "the divider (high impedance) satisfies that. 10–50 Ω is small enough not to change the DC operating point.",
              t="Injecting at the error-amp output or inside a current loop gives a different (wrong) loop.",
              kw=r"loop gain|injection"),
    154: dict(a="COT turns the high side on for a fixed time whenever the feedback (output ripple) falls below the reference; "
                "hysteretic switches on/off at two thresholds. There's no error amplifier or compensation delay, so a load step "
                "immediately triggers more pulses: response within one cycle. Frequency varies with load (adaptive COT keeps "
                "it near constant).",
              t="Variable frequency can complicate EMI filtering.",
              kw=r"constant on-time|COT|hysteretic"),
    155: dict(a="COT relies on output ripple that is in phase with the inductor current (from ESR) to trigger cleanly. With "
                "ceramics the ripple is mostly capacitive and lags 90°, so the comparator triggers erratically (jitter, "
                "double-pulsing, subharmonic). Fix: ripple injection (an RC network across the inductor feeding FB) or internal "
                "ramp-compensated COT.",
              t="'Works with tantalum, oscillates with ceramics' is the classic COT symptom.",
              kw=r"constant on-time|COT|ceramic"),
    156: dict(a="The TL431 on the secondary compares the divided output with 2.5 V and drives the optocoupler LED; the opto "
                "transistor pulls the primary controller's feedback/COMP pin. Compensation sits around the TL431 (R/C from cathode "
                "to REF) plus the opto's pole; set the LED bias resistor for minimum TL431 current and choose the pull-up for "
                "the right CTR operating point.",
              f=["Gain ≈ CTR·R_pullup / R_LED", "Opto pole ≈ 1/(2π·R_pullup·C_opto)"],
              t="CTR drops with age and temperature: check stability at minimum and maximum CTR.",
              kw=r"TL431|optocoupler|isolated"),
    157: dict(a="A current transformer's magnetising inductance accumulates flux each switching cycle; without reset the core "
                "walks into saturation and the reading collapses. Reset it during the off-time with a diode + zener/resistor "
                "(so V_reset·t_off ≥ V_on·t_on) or with a reset winding.",
              f=["Volt-seconds: V_reset·t_off ≥ V_sense·t_on"],
              t="High duty cycle leaves little reset time: CTs limit maximum duty.",
              kw=r"current transformer|saturat"),
    158: dict(a="Ferrite: high permeability, low core loss at 100 kHz–MHz, but low B_sat (~0.3–0.5 T) and hard saturation; used "
                "in transformers/inductors at high frequency. Powdered iron: distributed gap, soft saturation, cheap, high loss "
                "at high frequency. Amorphous/nanocrystalline: high B_sat (1–1.5 T), very high permeability, low loss at low-"
                "medium frequency (CM chokes, high-power).",
              t="Ferrite's B_sat falls by ~20–30 % at 100 °C: size for hot conditions.",
              kw=r"ferrite|core|inductor"),
    159: dict(a="Skin effect: at high frequency current crowds to a conductor's surface (skin depth δ ≈ 66 mm/√f in copper, 0.21 mm "
                "at 100 kHz), raising AC resistance. Proximity effect: fields from neighbouring turns/layers push current into "
                "one side of each conductor, raising resistance much more in multi-layer windings.",
              f=["δ ≈ 66/√f mm (copper, f in Hz)"],
              t="Proximity loss grows steeply with the number of layers.",
              kw=r"skin|proximity|winding"),
    160: dict(a="Litz wire (many insulated strands, each thinner than δ, twisted so each takes every position) and foil windings "
                "reduce skin and proximity resistance. Interleaving (primary/secondary/primary layers) reduces the MMF and leakage "
                "field between layers, cutting proximity loss and leakage inductance.",
              t="Litz only helps up to the frequency where its strand size and bundle become ineffective (~1 MHz).",
              kw=r"Litz|winding|transformer"),
    161: dict(a="Core loss is hysteresis and eddy-current loss in the magnetic material, set by flux swing ΔB and frequency, "
                "and estimated with the Steinmetz equation. Copper loss is I²R in the winding: DC resistance plus AC (skin, "
                "proximity) resistance at the ripple frequency. Large ripple raises core loss; large DC current raises copper loss.",
              f=["P_core = k·f^α·B̂^β·V_core (α ≈ 1–2, β ≈ 2–3)", "P_cu = I_DC²·R_DC + I_AC,rms²·R_AC"],
              t="Minimum total loss is near where core and copper losses are similar.",
              kw=r"core|inductor"),
    162: dict(a="The gap stores most of the energy (the gap's reluctance dominates) and lets the core carry DC bias without "
                "saturating: it lowers and stabilises the inductance (less dependent on material µ and temperature) and raises "
                "the saturation current. A flyback stores all its energy this way.",
              f=["L ≈ N²·µ₀·A_e / l_gap", "E = ½·L·I²"],
              t="Fringing flux at the gap heats nearby windings: keep turns away or distribute the gap.",
              kw=r"air gap|flyback|saturat"),
    163: dict(a="Magnetostriction in inductor cores and loose windings, and the piezoelectric effect in class-2 MLCCs, turn "
                "current/voltage ripple into vibration. It becomes audible when the excitation is in 20 Hz–20 kHz: burst/PFM "
                "mode, load pulsing, or low-frequency instability. Fixes: keep switching frequency and modulation above audio "
                "(forced PWM), varnished/shielded inductors, C0G or soft-termination capacitors, fix loop instability.",
              t="Coil whine at light load usually means burst mode: disable it or clamp the minimum frequency.",
              kw=r"audible|whine|burst"),
    164: dict(a="Soft-start ramps the reference (or current limit) over milliseconds so the output rises slowly, limiting inrush "
                "into the output capacitors and avoiding overshoot. Too fast into a big capacitive load: the charging current "
                "(C·dV/dt) hits current limit or hiccup, the output may never start, or upstream supplies sag.",
              f=["I_charge = C_out · V_out / t_ss"],
              t="Downstream loads that turn on during the ramp add to the charging current.",
              kw=r"soft-start|inrush"),
    165: dict(a="If the output is already partly charged (by another rail or a backup) at start-up, a synchronous buck that "
                "starts with a low duty cycle can sink current from the output through the low-side FET, pulling the rail down "
                "and possibly back-feeding the input or damaging loads. Pre-bias-safe controllers keep the low side off until the "
                "soft-start reference exceeds the output voltage.",
              t="Multi-rail systems with leakage paths create pre-bias: check every regulator handles it.",
              kw=r"pre-bias|synchronous|buck"),
    # ---------------------------------------------------------------- 9. Automotive (166–185)
    166: dict(a="A load dump happens when the battery disconnects while the alternator is charging: the alternator's field takes "
                "~hundreds of ms to collapse, so the bus spikes. Unsuppressed (ISO 16750-2 test A, formerly ISO 7637-2 pulse 5a): "
                "for 12 V systems peaks of roughly 79–101 V for up to ~400 ms. Suppressed (test B, 5b): the alternator's "
                "central clamp limits it to about 35 V (≈ 58 V for 24 V systems). Check the OEM spec for which applies.",
              f=["Energy ≈ ∫V·I dt: hundreds of mJ to J into the clamp"],
              t="Most modern vehicles have central suppression, but some OEMs still require test A on the ECU.",
              kw=r"load dump|automotive|surge"),
    167: dict(a="Pick V_RWM above the maximum continuous voltage including jump start (> 24–26 V for 12 V systems), then check "
                "that the clamping voltage at the load-dump current stays below downstream ratings and that the energy (from "
                "the source resistance and pulse duration) is within the TVS's rating, using its power-vs-pulse-width curve at "
                "high temperature. Automotive load-dump TVS (SM8S-class) or an active surge stopper are typical.",
              f=["I_pk ≈ (V_s − V_C)/R_i", "E ≈ V_C·I_pk·t_d / 2 (approx.)"],
              t="V_RWM too low and the TVS conducts during jump start, overheating in seconds.",
              kw=r"TVS|load dump|automotive"),
    168: dict(a="When the starter engages, battery voltage dips sharply (ISO 16750-2 starting profile: down to ~3–4.5 V for tens "
                "of ms, then ~5–6 V while cranking). To keep running: a buck-boost or pre-boost front end, low-dropout regulators, "
                "a hold-up capacitor behind a reverse diode, and UVLO thresholds below the profile's minimum.",
              t="A plain buck with 1 V dropout loses its 5 V rail during every crank.",
              kw=r"cold crank|crank|hold-up|automotive"),
    169: dict(a="Jump starting with a 24 V source (or a charger in boost mode) puts about 24–26 V on a 12 V system for up to about "
                "a minute. Every part on the battery line (TVS standoff, capacitors, regulators, MOSFETs, LED drivers) must "
                "survive it continuously, so 12 V ECU input parts are usually rated ≥ 40 V.",
              t="Size the TVS standoff above the jump-start voltage, not just above 14 V.",
              kw=r"jump start|automotive"),
    170: dict(a="Series diode: simple but drops 0.5–0.7 V. PMOS high-side: drain to battery, source to load, gate to ground via "
                "a resistor with a zener clamping V_GS; on reversal V_GS = 0 so it's off and its body diode blocks. NMOS + charge "
                "pump/ideal-diode controller: lower R_DS(on) and faster reverse-current blocking (also dynamic reverse "
                "protection), at the cost of a controller.",
              f=["Loss: P = I²·R_DS(on) (vs V_f·I for a diode)"],
              t="The body diode must point the right way: it conducts forward before the FET turns on.",
              kw=r"reverse polarity|reverse-battery|reverse battery"),
    171: dict(a="A PMOS that's simply enhanced while the battery is positive conducts in both directions. During a fast negative "
                "transient (ISO pulse 1) or a brief reversal, a charged hold-up capacitor discharges backwards through it before "
                "the gate turns off, and microcuts drain hold-up energy. Use an ideal-diode controller that turns the FET off on "
                "reverse current, or an additional blocking diode.",
              t="Reverse-polarity protection ≠ reverse-current blocking.",
              kw=r"reverse polarity|reverse-battery|hold-up"),
    172: dict(a="ISO 7637-2 supply-line transients: pulse 1 = negative spike when a parallel inductive load is disconnected "
                "(~−75 to −150 V, ms); pulse 2a = positive spike when current in series wiring inductance is interrupted "
                "(~+37 to +112 V, 50 µs); pulse 2b = DC motors acting as generators after ignition off (~+10 V, 0.2–2 s); pulses "
                "3a/3b = fast negative/positive bursts from switching processes and relay arcing (ns rise, ~100–150 V).",
              t="Levels depend on the standard edition and OEM: always check the customer specification.",
              kw=r"ISO|transient|automotive"),
    173: dict(a="Sensor supplies and I/O lines leave the ECU on harnesses that can short to battery (up to 16–24 V+) or to "
                "ground. Protection: current-limited/short-protected supplies (tracking LDOs with STB capability), series "
                "resistors and clamps on inputs, high-side switches with OC/OT shutdown, and diagnostics that report the fault.",
              t="An output that survives STG may still be destroyed by STB current flowing backwards into the regulator.",
              kw=r"short|automotive|high-side"),
    174: dict(a="A smart high-side switch integrates the MOSFET, charge pump, current sensing and protection: current limiting, "
                "overtemperature shutdown with restart, active clamp for inductive turn-off (demagnetising energy into the FET), "
                "open-load and short detection and a current-sense diagnostic output.",
              f=["Clamp energy E ≈ ½·L·I² (check E_AS of the switch)"],
              t="Repetitive inductive clamping can exceed the switch's energy rating over life.",
              kw=r"high-side|smart|inductive"),
    175: dict(a="Large currents in shared ground wires and chassis paths create voltage differences (often 1–2 V) between ECUs' "
                "grounds. Single-ended analog signals referenced to the other ECU's ground then have offset errors, and CAN "
                "transceivers must tolerate common-mode offsets (typically −2 to +7 V). Use differential/ratiometric sensing, "
                "separate sensor grounds and transceivers with wide common-mode range.",
              t="A sensor reading that shifts when the headlights turn on is ground offset.",
              kw=r"ground|automotive|CAN"),
    176: dict(a="KL30 (terminal 30): permanent battery positive, always present. KL15 (terminal 15): switched by the ignition "
                "(run position). KL31 (terminal 31): chassis ground / battery negative. ECUs that must wake while parked use KL30 "
                "with low sleep current; others are powered from KL15.",
              t="KL30-connected ECUs drain the battery if they don't sleep properly.",
              kw=r"automotive"),
    177: dict(a="Use regulators with µA quiescent current (or switch them off), let an SBC/wake logic keep only the CAN/LIN "
                "transceiver and wake inputs alive, disconnect dividers and pull-ups with switches, avoid always-on LEDs, put the "
                "MCU in deep sleep, and check leakage of TVS diodes, capacitors and MOSFETs at hot temperature.",
              f=["Budget: Σ (I_Q + leakage) < 100 µA"],
              t="A single 100 kΩ divider on 14 V already costs 140 µA.",
              kw=r"standby|sleep|quiescent"),
    178: dict(a="AEC-Q100 is the stress-test qualification for automotive ICs; AEC-Q200 for passive components (AEC-Q101 for "
                "discrete semiconductors). Q100 ambient grades: Grade 0 −40 to +150 °C, Grade 1 −40 to +125 °C, Grade 2 −40 to "
                "+105 °C, Grade 3 −40 to +85 °C. Q200 uses similar grades (plus grade 4: 0 to +70 °C).",
              t="AEC qualification is a minimum; OEMs often add their own mission-profile tests.",
              kw=r"AEC|automotive"),
    179: dict(a="Monitor the input (before the hold-up capacitor/diode) with a comparator or supervisor; when it drops below a "
                "threshold, interrupt the MCU, which saves data while a hold-up capacitor keeps the rails alive long enough "
                "(t = C(V₁² − V₂²)/(2P)). Thresholds and hold-up must cover the write time of the memory.",
              f=["t_hold = C(V₁² − V₂²)/(2P)", "t_hold > t_detect + t_write"],
              t="Monitoring the regulated rail gives the warning too late.",
              kw=r"brown|hold-up|power-fail"),
    180: dict(a="A standard watchdog resets the MCU if it isn't serviced before a timeout. A window watchdog also resets if it is "
                "serviced too early, catching code running too fast or stuck in a tight loop. In ASIL designs the SBC/safety PMIC "
                "provides the (often question-answer) watchdog, monitors voltages and controls safe-state/fail-safe outputs "
                "independently of the MCU.",
              t="Kicking the watchdog from a timer interrupt defeats it: service it from the main control flow.",
              kw=r"watchdog|ASIL|functional safety"),
    181: dict(a="Define the power-up order and slopes the SoC/MMIC requires (core before I/O, analog last, tracking within a "
                "voltage difference). Use regulators with power-good outputs chained to enables, a sequencer IC or PMIC with "
                "programmable delays/tracking, and controlled power-down (reverse order, discharge resistors). Check behaviour "
                "on brown-outs and partial failures.",
              t="Forgetting the power-down sequence: back-powering through I/O during shutdown.",
              kw=r"sequenc|power-good"),
    182: dict(a="Clearance (through air) prevents arc-over from transient overvoltages; creepage (along the surface) prevents "
                "tracking from contamination and moisture over life. At 400–800 V with pollution degree 2–3, standards (IEC "
                "60664-1, ISO 6469, IEC 62368) require several mm, more for reinforced isolation. Use slots, coating and "
                "insulation-rated parts.",
              t="Creepage, not clearance, usually sets the spacing on PCBs at these voltages.",
              kw=r"creepage|clearance|isolation|800 V"),
    183: dict(a="The DC-link capacitor can hold hundreds of joules at 400–800 V after the contactors open. Regulations (e.g. "
                "ECE R100/ISO 6469) require the voltage to drop below 60 V within a short time (typically ≤ 5 s, often 2 s) for "
                "crash and service safety, so an active discharge switch and resistor (plus a passive bleeder) are used.",
              f=["E = ½CV²", "V(t) = V₀·e^(−t/RC) (passive)"],
              t="A passive bleeder fast enough for 2 s would burn too much power continuously: hence active discharge.",
              kw=r"DC-link|discharge|800 V"),
    184: dict(a="Use a high-impedance resistor divider (several resistors in series for voltage rating and creepage) feeding an "
                "isolated amplifier or isolated ΣΔ modulator with reinforced isolation, or a fully isolated sensor. Keep the "
                "high-voltage section on one side of an isolation slot and verify accuracy over temperature and divider drift.",
              f=["V_meas = V_DC·R_bot/(R_top + R_bot)"],
              t="Divider resistors drift under high voltage stress: use parts rated for the voltage per element.",
              kw=r"isolat|DC-link|high voltage"),
    185: dict(a="Derating means using parts well below their maximum ratings to improve reliability: e.g. capacitors ≤ 50–80 % of "
                "rated voltage, resistors ≤ 50 % power, MOSFET V_DS ≤ 80 % including spikes, junction temperature ≤ T_J,max − "
                "25 °C, and electrolytics' life checked at the real core temperature. Company/OEM guidelines set the numbers.",
              t="Derating must include worst-case transients and ambient, not just nominal operation.",
              kw=r"derat"),
    # ---------------------------------------------------------------- 10. Layout, EMC & testing (186–200)
    186: dict(a="Buck: the hot loop is the input capacitor → high-side switch → low-side switch → back to the capacitor (pulsed "
                "input current). Boost: switch → output diode/synchronous FET → output capacitor (pulsed output current). Place "
                "that capacitor right next to the switches, with the shortest, widest loop and a solid ground plane below.",
              f=["V_spike = L_loop · di/dt"],
              t="The inductor is not in the hot loop; the capacitor placement is what matters.",
              kw=r"hot loop|layout|buck|boost"),
    187: dict(a="The switch node (between the switches and inductor) swings the full input voltage with very fast edges. Its "
                "copper acts as an antenna and capacitively couples noise (C·dV/dt) into nearby traces and the ground plane. "
                "Make it just big enough for current and heat, and keep sensitive traces (FB, sense) away from it.",
              f=["i_coupled = C_stray · dV/dt"],
              t="A large SW pour for 'cooling' raises radiated EMI.",
              kw=r"SW node|layout|EMI"),
    188: dict(a="Usually use one solid ground plane and partition placement instead: keep power-stage return currents in their "
                "own area, connect the controller's AGND to PGND at one quiet point (as the datasheet shows), and route "
                "sensitive signals away from power return paths. Splits often create long return paths and worse EMI.",
              t="A slot in the plane under a fast signal forces its return current around the slot: a loop antenna.",
              kw=r"ground plane|AGND|layout"),
    189: dict(a="Route FB from the output capacitor (sense point) back to the IC on the quiet side, away from the SW node and "
                "inductor, keep it short and narrow, put the divider resistors close to the FB pin (the high-impedance node), "
                "and shield it with ground. Pick up V_out at the load or output cap, not at the inductor.",
              t="A long, high-impedance FB node next to SW couples switching noise into regulation (jitter).",
              kw=r"feedback|FB|layout"),
    190: dict(a="Bring two separate sense traces from the inner edges of the shunt's pads (or dedicated sense terminals) to the "
                "amplifier, routed together as a tight pair, away from the high-current path. The current flows in the outer "
                "connections; the sense traces carry no current so their resistance adds no error.",
              f=["Error avoided: I·R_trace in the current path"],
              t="Joining the sense trace to the power trace a few mm away adds that copper's resistance to the reading.",
              kw=r"shunt|Kelvin|current sens"),
    191: dict(a="Differential-mode noise flows out on one supply wire and back on the other (from ripple current); common-mode "
                "noise flows out on both and returns through ground/chassis via stray capacitance (from dV/dt on switch nodes "
                "and heatsinks). Filter DM with X capacitors and series (DM) inductance; filter CM with a common-mode choke and "
                "Y capacitors to chassis.",
              t="CM noise dominates at higher frequencies; it comes from switch-node capacitance to chassis.",
              kw=r"common-mode|differential-mode|EMI|CISPR"),
    192: dict(a="Spread spectrum dithers the switching frequency (e.g. ±5–10 %) so each harmonic's energy is spread over a band. "
                "A receiver with a fixed resolution bandwidth then sees a lower peak (several dB to 10+ dB), helping meet "
                "quasi-peak/peak limits. Total energy is the same, and it can add low-frequency ripple.",
              t="The modulation frequency must not land in an audio band or a sensitive system frequency.",
              kw=r"spread-spectrum|spread spectrum|EMC|CISPR"),
    193: dict(a="An RC snubber across the switch (or diode) damps the LC ringing formed by parasitic inductance and C_oss at "
                "switching edges. Measure the ring frequency f₀; add a capacitor until it halves (giving C_par = C_added/3) to "
                "find L; then set R ≈ √(L/C_par) (characteristic impedance) and C_snub ≈ 3–4 × C_par.",
              f=["Z₀ = √(L_par / C_par)", "R_snub ≈ Z₀", "P_snub ≈ C_snub·V²·f_sw"],
              t="A snubber costs C·V²·f of power: make C only as big as damping needs.",
              kw=r"snubber|ringing"),
    194: dict(a="A drum-core inductor's magnetic flux returns through the air around it, so the AC ripple field radiates and "
                "couples into nearby traces and cables. Shielded and molded (metal-composite) inductors keep the flux inside "
                "the core.",
              t="Even shielded inductors leak at the gap: keep sensitive circuits away from the inductor.",
              kw=r"inductor|EMI"),
    195: dict(a="The long ground lead and probe tip form a loop that picks up the switching magnetic field and, with the probe "
                "capacitance, rings: you see spikes that aren't on the rail. Measure across the output capacitor with the probe "
                "tip and a short ground spring (or a coax/50 Ω tip adapter), 20 MHz bandwidth limit for the ripple number, and "
                "AC coupling.",
              t="Clipping the ground lead onto a nearby ground still adds a big loop.",
              kw=r"probe|ripple|scope"),
    196: dict(a="R_θJA: junction to ambient, measured on a specified (JEDEC) board and still air; your board differs, so it's "
                "only a comparison figure. R_θJC: junction to case, useful with a heatsink. Ψ_JT: a characterisation parameter "
                "relating the measured top-of-package temperature to T_J (T_J = T_top + Ψ_JT·P), which is much more reliable "
                "for estimating T_J from a thermocouple or IR measurement on the real board.",
              f=["T_J = T_A + P·R_θJA", "T_J = T_top + P·Ψ_JT"],
              t="Using R_θJC to estimate T_J from the top temperature is wrong: most heat leaves through the pad.",
              kw=r"thermal|junction temperature"),
    197: dict(a="Thermal vias conduct heat from the exposed pad through the board to inner planes and the bottom copper, "
                "spreading it over a larger area and greatly lowering θ_JA. Tent, plug or fill them so solder isn't wicked down "
                "the vias during reflow (voids, poor pad joint, solder balls on the other side).",
              f=["θ per via ≈ 100–200 K/W (0.3 mm, 1.6 mm board); many in parallel"],
              t="Too few vias or untented vias cause voids under the pad and a hot part.",
              kw=r"thermal|via|QFN"),
    198: dict(a="Line regulation: sweep V_in at fixed load, measure V_out with a DMM at the output terminals. Load regulation: "
                "step the load from no load to full load at fixed V_in. Transient: switch an electronic load (fast slew) and "
                "capture V_out on a scope (AC-coupled, short ground). Efficiency: measure V and I at input and output with "
                "Kelvin connections at each load point.",
              f=["η = (V_out·I_out)/(V_in·I_in)"],
              t="Sense voltages at the board terminals: cable drops otherwise look like poor regulation.",
              kw=r"regulation|transient|efficiency"),
    199: dict(a="CISPR 25 is the automotive component-level emissions standard. Conducted tests measure noise voltage (via "
                "5 µH/50 Ω artificial networks) on supply lines and current (with a current probe) on harnesses; radiated tests "
                "use antennas in an absorber-lined chamber with a standard harness. Limits cover bands from about 150 kHz to "
                "2.5 GHz in classes 1–5 (5 strictest), with peak/quasi-peak/average detectors.",
              t="AM broadcast (530–1800 kHz) is a classic failure band for switching regulators.",
              kw=r"CISPR|EMC|EMI"),
    200: dict(a="Capture V_in, V_out, SW node, inductor current and fault/PG pins together on a scope triggered on the shutdown. "
                "Then check: over-current limit (peak inductor current at transients, saturating inductor), UVLO (input sag "
                "from source impedance/cables at load steps), thermal shutdown (IC/FET temperature, cycles of seconds), OVP, and "
                "noise on FB/EN/CS pins from layout (ground bounce, SW coupling).",
              t="Hiccup timing tells you which protection tripped: ms = current limit, seconds = thermal.",
              kw=r"shut|UVLO|debug"),
}
