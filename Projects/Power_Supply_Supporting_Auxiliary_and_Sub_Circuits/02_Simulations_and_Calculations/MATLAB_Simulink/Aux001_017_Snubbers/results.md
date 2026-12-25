# Circuits 001-017: model results

| No. | Circuit | Check | Expected | Simscape | Simulink | Unit | Verdict |
|---|---|---|---|---|---|---|---|
| 001 | RC snubber | Peak V_DS (lab limit: 30% overshoot) | 390 | 376.3 | 376.3 | V | within limit |
| 002 | RCD clamp | Peak V_DS = V_in + V_clamp | 605.8 | 615.6 | 615.6 | V | +2% |
| 003 | C snubber | Peak V_DS = V_bus + I*sqrt(L/C_oss) | 505.4 | 507.1 | 507.1 | V | +0% |
| 003 | C snubber | Ringing frequency (lab formula uses C_oss+C_snub) | 4.586 | 78 | 78 | MHz | +1601% differs |
| 004 | Energy-recovery LCD snubber | Turn-off dv/dt = I/C_s | 909.1 | 900.9 | 900.9 | V/us | -1% |
| 004 | Energy-recovery LCD snubber | Turn-on di/dt = V/L_s | 88.89 | 89.04 | 89.04 | A/us | +0% |
| 004 | Energy-recovery LCD snubber | Peak V_CE below 1200 V rating | 1200 | 685.3 | 685.4 | V | within limit |
| 005 | Active clamp | Mean clamp voltage = V_in*D/(1-D) | 188.2 | 184.3 | 184.3 | V | -2% |
| 005 | Active clamp | Peak V_DS = V_in + V_clamp | 418.2 | 442.5 | 442.5 | V | +6% |
| 006 | Two-switch forward clamp | Peak V_DS = V_in + V_f | 380.8 | 380.9 | 380.9 | V | +0% |
| 006 | Two-switch forward clamp | Peak magnetizing current = V_in*D*T/L | 3.764 | 3.895 | 3.895 | A | +3% |
| 007 | Tertiary reset winding | Peak V_DS = V_in(1+Np/Nr) | 640 | 640.8 | 640.8 | V | +0% |
| 007 | Tertiary reset winding | Peak magnetizing current = V_in*D*T/L | 1.803 | 1.807 | 1.807 | A | +0% |
| 008 | TVS clamp | Clamp voltage = V_BR + I_PP*R_dyn | 414.9 | 410.4 | 410.4 | V | -1% |
| 008 | TVS clamp | Clamp time = L*I/(V_clamp-V_in) | 74.46 | 86.19 | 86.19 | ns | +16% differs |
| 009 | Zener clamp | Peak V_DS = V_in + V_Z + I*R_Z | 521 | 521.7 | 521.7 | V | +0% |
| 009 | Zener clamp | Clamp time = L*I/V_Z | 52.5 | 59.55 | 59.55 | ns | +13% differs |
| 010 | RC Zobel network | Terminal voltage stays at I*R (no inductive spike) | 320 | 320 | 320 | V | +0% |
| 011 | Turn-off RCD snubber | Turn-off dv/dt = I/C_s | 178.6 | 177.9 | 177.9 | V/us | -0% |
| 011 | Turn-off RCD snubber | C_s left at end of on-time (5% of bus) | 24 | 20.29 | 20.29 | V | within limit |
| 012 | Turn-on RLD snubber | Turn-on di/dt = V/L_s | 11.88 | 11.9 | 11.9 | A/us | +0% |
| 012 | Turn-on RLD snubber | Turn-off peak = V_bus + I*R_s | 465 | 466.6 | 466.6 | V | +0% |
| 013 | Undeland snubber | Turn-off dv/dt = I/C_s | 189.9 | 189.5 | 189.5 | V/us | -0% |
| 013 | Undeland snubber | Turn-on di/dt = V/L_s | 14.04 | 14.06 | 14.06 | A/us | +0% |
| 013 | Undeland snubber | Peak V_CE below 1200 V rating | 1200 | 461.8 | 461.8 | V | within limit |
| 014 | McMurray commutation | Peak commutation current - load = current in D1 | 68.82 | 67.58 | 67.58 | A | -2% |
| 014 | McMurray commutation | Turn-off time t_q = 2*sqrt(LC)*acos(I/Ipk) | 27.98 | 27.6 | 27.6 | us | -1% |
| 015 | Marquardt snubber | Turn-off dv/dt = I/C_s | 175 | 174.6 | 174.6 | V/us | -0% |
| 015 | Marquardt snubber | Turn-on di/dt = V/L_s | 12.01 | 12.04 | 12.04 | A/us | +0% |
| 015 | Marquardt snubber | Peak V_CE below 1200 V rating | 1200 | 468.3 | 468.3 | V | within limit |
| 015 | Marquardt snubber | Recovery peak current = V*sqrt(C_r/L_r) | 26.93 | 26.81 | 26.81 | A | -0% |
| 016 | DC-link busbar snubber | Peak V_DS = V_bus + L_loop*di/dt | 622 | 766.5 | 766.5 | V | +23% differs |
| 017 | Rectifier commutation snubber | Peak voltage (no snubber would give about 3.1 kV) | 800 | 554.3 | 554.3 | V | within limit |
