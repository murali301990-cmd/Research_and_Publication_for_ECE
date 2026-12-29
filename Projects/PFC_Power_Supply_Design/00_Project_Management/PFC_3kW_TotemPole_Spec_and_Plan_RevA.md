# 3 kW Totem-Pole PFC: Design Spec and Plan (RevA)

Date: 2026-12-27. Status: direction chosen by the user ("3 kW totem-pole").

## Intent
Learn a complete PFC front end by building it: a calculated design, a tested Simulink/Simscape model and a
mouse-only hands-on PDF in the style of the circuit labs (001-011).

## Specification
| Item | Value |
|---|---|
| Input | 180-264 V AC, 230 V nominal, 50 Hz |
| Output | 400 V DC, 3 kW |
| Topology | Bridgeless totem-pole boost, continuous conduction mode |
| Fast leg | SiC or GaN class switches, 100 kHz; slow leg: silicon, 50 Hz |
| Choke | 150 uH |
| Bus capacitor | 1100 uF (5 x 220 uF, 450 V), 10 ms hold-up to 320 V |
| Targets | PF > 0.99, current THD < 5 % (harmonics 2-40), IEC 61000-3-2 Class A |

## Approaches considered
| Approach | Trade-off |
|---|---|
| **3 kW totem-pole, CCM (chosen)** | Highest efficiency; needs fast switches and careful zero crossings. No measured data in the four TI files |
| 480 W two-phase interleaved CrCM + LLC (TIDA-01495) | TI test data to compare with; lower power, diode bridge |
| Classic diode-bridge CCM boost | Simplest control; two extra diode drops all the time |

## Not in this version
EMI filter, inrush/pre-charge circuit, gate-drive and PCB design, firmware, the isolated DC/DC stage.

## Deliverables
| File | Where |
|---|---|
| `PFC_3kW_TotemPole.slx` + paired `build_PFC_3kW_TotemPole.m`, `PFC_3kW_TotemPole_HandsOn.m` | `02_Simulations_and_Calculations/MATLAB_Simulink/PFC_3kW_TotemPole/` |
| `PFC_3kW_TotemPole_HandsOn_RevA.html` (PDF removed 2026-12-29) | `08_Study_and_Important_Notes/HTML` |
| Template, figures, run output, builder | `08_Study_and_Important_Notes/_Tool_Reference/HandsOn/` |

## Plan
1. **Numbers.** Hand calculations for the power stage, both loops and losses. Check: recalculated by the guide builder.
2. **Model.** Built in steps by script, exactly as the guide builds it by mouse. Check: each step simulates.
3. **Verification.** PF, THD, every harmonic 2-40 against Class A, bus ripple, 180/230/264 V, load step,
   efficiency. Check: switching model and equation model agree.
4. **Guide.** Every "you should get" number is matched to the tested run by the builder. Check: every page looked at.
5. **Register** in `EE_Projects_TOC.json` and sync to GitHub.

## Conditions most likely to cause trouble (each gets a run)
- Low line 180 V at full load: highest current.
- High line 264 V: only 27 V between line peak and bus.
- Slow leg that switches late at the zero crossing: current spike.
- Load removed suddenly: the bus must stay below the 450 V capacitor rating.
- Voltage loop too fast: third-harmonic distortion.
