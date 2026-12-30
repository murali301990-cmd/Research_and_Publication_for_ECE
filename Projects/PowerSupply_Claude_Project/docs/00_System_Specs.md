# System specifications

Copied on 2026-12-30 from the parameter register of the 1 kW Hybrid Bench Power Supply. "Spec" comes from your master prompt. "Choice" was made in an approved guide.

## Targets

| Quantity | Target | Origin |
|---|---|---|
| Mains voltage | 85 to 265 V RMS, 50/60 Hz | spec |
| Mains lockout | below 75 V or above 275 V | spec |
| PFC bus | 400 V ± 5 V average | spec |
| PFC switching frequency | 65 kHz (15.38 µs) | spec |
| Power factor | above 0.99 | spec |
| Input current THD | below 5 % | spec |
| 48 V bus | 48 V, 1000 W | spec |
| LLC efficiency | above 96 % | spec |
| LLC frequency | 100 to 250 kHz | spec |
| Bench output | 0 to 60 V, 0 to 20 A, 600 W, below 1 mV ripple | spec |
| Phase margin, gain margin | above 50°, above 10 dB | this kit |

## Trips

| Trip | Value | Origin |
|---|---|---|
| Choke peak current | 26 A | choice |
| 400 V bus overvoltage | 430 V | Guide 8 |
| 48 V bus overvoltage | 62 V | choice |
| Longest hardware trip time | 500 ns | spec |

## Temperatures

| Quantity | Value | Origin |
|---|---|---|
| Air inside the case | 50 °C | assumed |
| Highest heatsink temperature | 80 °C | choice |
