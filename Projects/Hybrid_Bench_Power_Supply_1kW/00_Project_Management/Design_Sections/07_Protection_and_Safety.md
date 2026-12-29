# Section 7: Global System-Wide Protection, Safety & Fault Recovery Matrix

**Status:** not started

Values, names and thresholds come from [Section 0](00_System_Overview.md). Change them there first.

## 7.1 Master Fault Response & Latency Table (Hardware < 500 ns vs. ISR 15.38 µs vs. Supervisory 1 ms)

_To be written._

## 7.2 Multi-Zone Thermal Management & Fan Curve Logic (PFC, LLC, Linear Pass, Battery NTCs + Derating > 75°C)

_To be written._

## 7.3 Ground Segregation & Isolation Barrier Architecture (Earth PE, Primary Hot GND, Secondary PGND, Quiet AGND, DGND)

_To be written._

## 7.4 Housekeeping Aux Bias Protection (Self-Resetting PTC, Flyback Primary OVP/OCP, Brownout Hysteresis)

_To be written._

## 7.5 Fault Latching, Black-Box Event Logging & Safe Recovery State Machine

_To be written._

## Library documents for this section

<!-- app-notes:start -->
| id | Document | Official title | Key ICs | Use it for | Opened when verified? |
|---|---|---|---|---|---|
| DCAC-TI-006 | [TIDA-00366](https://www.ti.com/tool/TIDA-00366) | Reference design for reinforced isolation 3-phase inverter with current, voltage and temp protection | UCC21530, AMC1301, AMC1311, TMS320F28027 | Reinforced isolation of current and voltage sensing | Yes |
| DCAC-TI-011 | [TIDA-01540](https://www.ti.com/tool/TIDA-01540) | Three-Phase Inverter Reference Design Using Gate Driver With Built-in Dead Time Insertion | UCC21520, AMC1301, AMC1311 | Gate driver with built-in dead time | Yes |
| GATE-TI-007 | [SLUA909](https://www.ti.com/lit/pdf/slua909) | Common Mode Transient Immunity (CMTI) for UCC2122x Isolated Gate Drivers | UCC2122x | Noise immunity across the isolation barrier | Yes |
| ACDC-TI-008 | [TIDA-00709](https://www.ti.com/tool/TIDA-00709) | 36W, Universal Input, >90% Efficiency, Dual Output Aux Supply Ref Design for PSU | UCC28740, UCC24636 | Universal-input auxiliary supply with two outputs | Yes |
| SMPS-ADI-007 | [AN155](https://www.analog.com/media/en/technical-documentation/application-notes/an155f.pdf) | Fault Log Decoding with Linduino PSM | LTC2974, LTC2980 | Black-box fault log | No, listing only |
| SMPS-ADI-002 | [AN136](https://www.analog.com/en/resources/app-notes/an-136.html) | PCB Layout Considerations for Non-Isolated Switching Power Supplies | None (general) | Ground and power loop layout | No, listing only |
<!-- app-notes:end -->
