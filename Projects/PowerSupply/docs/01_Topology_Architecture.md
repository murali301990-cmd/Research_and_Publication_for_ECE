# Project topics

The 13 topics are the 13 boxes of the system diagram given on 2026-12-30. Sub-topics are added inside a topic later, numbered 3.1, 3.2 and so on.

```mermaid
flowchart LR
  T1[1 AC Mains Input] --> T2[2 AC-DC Front-End] --> T3[3 PFC Stage] --> T4[4 High-Voltage DC Bus]
  T4 --> T5[5 Isolated SMPS] --> T6[6 DC-DC Conversion] --> T7[7 Battery Pack] --> T8[8 BMS Monitor and Balance]
  T4 --> T6
  T4 --> T9[9 DC-AC Inverter] --> T10[10 Grid / AC Load / Motor]
  T1 --> T11[11 AC-AC Line Control] --> T12[12 AC Load / Motor / Dimmer]
  T13[13 Gate Drive Stage] -. PWM + Protection .-> T3
  T13 -. PWM + Protection .-> T5
  T13 -. PWM + Protection .-> T6
  T13 -. PWM + Protection .-> T9
```

Solid arrows carry power. Dashed arrows carry PWM and protection signals.

| Topic | Name | Fed by | Feeds | Struct | Sub-topics |
|---|---|---|---|---|---|
| 1 | AC Mains Input | mains | 2, 11 | `Specs` | to be added |
| 2 | AC-DC Front-End | 1 | 3 | `Boost` | to be added |
| 3 | PFC Stage | 2 | 4 | `Boost`, `Ctrl` | to be added |
| 4 | High-Voltage DC Bus | 3 | 5, 6, 9 | `Boost`, `Specs` | to be added |
| 5 | Isolated SMPS | 4 | 6 | `DCDC` | to be added |
| 6 | DC-DC Conversion | 4, 5 | 7 | none yet | to be added |
| 7 | Battery Pack | 6 | 8 | none yet | to be added |
| 8 | BMS Monitor and Balance | 7 | end of the path | none yet | to be added |
| 9 | DC-AC Inverter | 4 | 10 | none yet | to be added |
| 10 | Grid / AC Load / Motor | 9 | end of the path | none yet | to be added |
| 11 | AC-AC Line Control | 1 | 12 | none yet | to be added |
| 12 | AC Load / Motor / Dimmer | 11 | end of the path | none yet | to be added |
| 13 | Gate Drive Stage | control | 3, 5, 6, 9 (PWM and protection) | none yet | to be added |

Both sides of the Isolated SMPS are separate networks. Each needs its own Electrical Reference and Solver Configuration.

The values for topics 1 to 5 come from the 1 kW Hybrid Bench Power Supply. The PFC power stage is approved there. Its control and the isolated converter are not designed yet. Topics 9 to 12 have no targets in `00_System_Specs.md` yet.
