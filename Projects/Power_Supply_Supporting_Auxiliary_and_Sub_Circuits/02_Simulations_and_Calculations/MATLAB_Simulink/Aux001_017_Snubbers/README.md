# Circuits 001-017: snubbers and clamps (Simulink and Simscape Electrical)

Run `run_snubbers` in MATLAB (R2026b) to rebuild all 34 models, simulate, check and plot.
`run_snubbers({'003'})` runs selected circuits. Numbers are in `results.md`, waveforms in `plots/`.

- `aux_circuits.m` - one component list per circuit, lab default values, and the checks.
- `models/Aux0NN_Simscape.slx` - Simscape Foundation-library components.
- `models/Aux0NN_Simulink.slx` - integrators around the circuit equations (`aux_net.m`).

## What the models simplify
- Switches and diodes are piecewise linear (no reverse recovery, no gate charge).
- Each capacitor has 1 mOhm series resistance. Parasitics not given by a lab (C_oss, L_mag) are assumed values.
- Most circuits simulate one switching event or a few periods, not periodic steady state.
- 006/007: the transformer is reduced to the primary side (007 reset winding as a voltage level).
- 010: driven by a current step.
- 013/015: one leg only; the discharge of C_s by the other switch is not modelled, and the clamp capacitor starts preset.
- 015: the recovery resonant loop stands alone and does not return energy to the bus.
- 014: the thyristor is a diode, so the run stops before it would conduct again.
- 004: the series inductor has no separate reset path, so its energy lands on C_s and V_CE reaches about 686 V. Treat that peak as a property of this simplified netlist, not of the real circuit.

## Differences from the lab formulas
- 003: the lab adds C_oss and C_snub for the ringing frequency (4.6 MHz). They are in series in the loop; the simulation rings at 78 MHz.
- 008/009: clamp time is 13-16% longer than L*I/V, because the switch capacitance also takes and returns charge.
- 016: peak is about 767 V, not 622 V = V_bus + L_loop*di/dt, because C_oss rings with the loop inductance.
