# Totem-Pole PFC, Power Factor and IEEE 519 Harmonic Limits (seed design note)

## True power factor with distortion
With displacement angle φ between the fundamental voltage and current, and current THD, the true power factor is:

PF = cos(φ) / sqrt(1 + THD^2)

Example: THD = 0.10 and φ = 0 give PF = 0.995.

## Boost PFC duty cycle
A CCM boost PFC follows the rectified line, so its instantaneous duty is d(t) = 1 - |v_in(t)| / V_out, with V_out typically 390-400 V for universal input.

## Bridgeless totem-pole PFC
The totem-pole PFC removes the diode bridge. A fast leg (GaN or SiC) switches at the PWM frequency while a slow leg (Si MOSFETs) commutates at the line frequency. CCM operation requires switches with no reverse-recovery charge, which is why GaN HEMTs or SiC MOSFETs are used. Zero-crossing current spikes must be handled with soft-start of the fast leg near each line zero crossing.

## IEEE 519-2014 voltage distortion limits
Voltage distortion limits at the point of common coupling (PCC):

| Bus voltage at PCC | Individual harmonic (%) | THD (%) |
|---|---|---|
| V ≤ 1.0 kV | 5.0 | 8.0 |
| 1 kV < V ≤ 69 kV | 3.0 | 5.0 |
| 69 kV < V ≤ 161 kV | 1.5 | 2.5 |
| V > 161 kV | 1.0 | 1.5 |

## IEEE 519-2014 current distortion limits (120 V to 69 kV)
Maximum harmonic current distortion in percent of the maximum demand load current I_L, odd harmonics, as a function of the short-circuit ratio I_SC/I_L:

| I_SC/I_L | 3≤h<11 | 11≤h<17 | 17≤h<23 | 23≤h<35 | 35≤h≤50 | TDD |
|---|---|---|---|---|---|---|
| < 20 | 4.0 | 2.0 | 1.5 | 0.6 | 0.3 | 5.0 |
| 20 < 50 | 7.0 | 3.5 | 2.5 | 1.0 | 0.5 | 8.0 |
| 50 < 100 | 10.0 | 4.5 | 4.0 | 1.5 | 0.7 | 12.0 |
| 100 < 1000 | 12.0 | 5.5 | 5.0 | 2.0 | 1.0 | 15.0 |
| > 1000 | 15.0 | 7.0 | 6.0 | 2.5 | 1.4 | 20.0 |

Even harmonics are limited to 25 % of the odd-harmonic limits. This table is a summary for retrieval testing; always confirm against the published standard.
