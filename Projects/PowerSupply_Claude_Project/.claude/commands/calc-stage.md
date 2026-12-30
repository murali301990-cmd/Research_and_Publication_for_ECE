---
description: Size one converter stage and write its MATLAB calculation
argument-hint: "[stage, e.g. boost PFC]"
---
Read `docs/00_System_Specs.md` and `02_Simulations_and_Calculations/Specs_and_Calcs/startup_init.m`.
For the requested converter stage ($ARGUMENTS):
1. Derive worst-case duty cycle ($D_{min}$, $D_{max}$), inductor value ($L$) for target current ripple, and output capacitor ($C$) for target voltage ripple and hold-up time.
2. Calculate semiconductor peak/RMS currents and voltage stresses.
3. Design the digital PI/Type-II/Type-III compensator coefficients ($K_p$, $K_i$, or discrete $z$-domain coefficients at `SimCtrl.Ts_ctrl`) targeting a phase margin $> 50^\circ$ and gain margin $> 10\text{ dB}$.
4. Output a clean, copy-pasteable MATLAB script update for `02_Simulations_and_Calculations/Specs_and_Calcs/design_calculations.m` that populates these structs and generates a Bode plot of the compensated loop gain.
