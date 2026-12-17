# Flyback Converter Design Guide (seed app note)

## CCM transfer function
The flyback is an isolated buck-boost derivative. With turns ratio n = N_s/N_p, the CCM output voltage is:

V_out = V_in · (N_s/N_p) · D/(1 - D)

## Switch voltage stress
The reflected output voltage V_or = V_out·N_p/N_s adds to the input, so the MOSFET sees V_in + V_or plus the leakage-inductance spike, which must be clamped by an RCD clamp or active clamp.

## Worked example: 48 V input, 8 V output
Specification: V_in = 48 V, n = 0.25, D = 0.4.

Result: V_out = 8 V. The reflected voltage is 32 V, so the switch stress before the leakage spike is 80 V; choose at least a 150 V MOSFET.

## Design notes
- Keep the primary-secondary coupling tight to minimise leakage inductance.
- The transformer is really a coupled inductor: it stores energy in the gapped core during the on-time.
