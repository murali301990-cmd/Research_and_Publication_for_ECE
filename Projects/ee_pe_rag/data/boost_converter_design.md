# Boost Converter Design Guide (seed app note)

## Conversion ratio and duty cycle
A boost (step-up converter) in CCM has V_out = V_in / (1 - D), so the duty cycle is:

D = 1 - V_in / V_out

## Inductor ripple current
During the on-time the full input voltage is across the inductor:

ΔI_L = V_in·D / (L·f_s)

## Output capacitor ripple
The output capacitor alone supplies the load while the switch is on:

ΔV_out = I_out·D / (f_s·C)

## Worked example: 5 V to 12 V boost
Specification: V_in = 5 V, V_out = 12 V, I_out = 1 A, f_s = 1 MHz, L = 2.2 µH, C = 10 µF.

Results: D = 0.5833, ΔI_L = 1.326 A, ΔV_out ≈ 58.3 mV.

## Right-half-plane zero
The boost control-to-output transfer function has a right-half-plane zero at ω_RHP = (1 - D)² · R_load / L, which limits the usable voltage-loop crossover frequency to roughly one fifth of that zero.
