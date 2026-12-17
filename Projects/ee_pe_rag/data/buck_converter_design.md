# Synchronous Buck Converter Design Guide (seed app note)

## Steady-state relations in CCM
For an ideal buck (step-down converter) in continuous conduction mode the volt-second balance on the inductor gives:

D = V_out / V_in

The peak-to-peak inductor ripple current is:

ΔI_L = (V_in - V_out)·D / (L·f_s)

where
- L is the power inductor (H)
- f_s is the switching frequency (Hz)
- D is the duty cycle of the high-side switch

The output voltage ripple from the capacitive part of the output filter is:

ΔV_out = ΔI_L / (8·f_s·C)

ESR adds approximately ΔI_L·ESR, which often dominates with electrolytic capacitors.

## Worked example: 12 V to 3.3 V buck
Specification: V_in = 12 V, V_out = 3.3 V, f_s = 500 kHz, L = 4.7 µH, C = 22 µF.

Results: D = 0.275, ΔI_L = 1.018 A, ΔV_out ≈ 11.6 mV.

Choose the inductor saturation current above I_out + ΔI_L/2 with at least 20 % margin.

## CCM/DCM boundary
The converter stays in CCM while the load current exceeds half the ripple, I_out > ΔI_L / 2. Below that the inductor current reaches zero each cycle (DCM) and the conversion ratio becomes load dependent.
