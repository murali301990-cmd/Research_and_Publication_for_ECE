# Module format: the seven parts

Agreed on 2026-12-29. It was proposed by Claude, because the text of the "Mandatory 8-Part Module Format" was cut off in the pasted master prompt. If the original text turns up, it replaces this file.

The agreed format had eight parts. On 2026-12-30 you took out part 7, the two-page book spread, so checks and sources moved up to part 7.

| Part | Contents | Finished when |
|---|---|---|
| 1. Purpose and numbers | What the module does, its limits, the signals it shares with other modules | Every number comes from `HBPS_Parameter_Register.csv` |
| 2. Control and protection logic | Flowchart with the boxes of the prompt kept, which tier acts, add-ons, fault behaviour | Every fault has an action and a way back |
| 3. Circuit and block diagrams | IEEE Std 315 symbols, separate grounds, sensing points, current path in each state | A reader can redraw the circuit from it |
| 4. Hand calculations | Formula, numbers with units, result, then voltage, current and heat stress on each part | Every part has a margin against its rating |
| 5. MATLAB/Simscape model | Simscape Electrical model, and a script that builds it and its mask with `Simulink.Mask.create` | The script rebuilds the model from nothing |
| 6. Waveforms, interval by interval | What each current and voltage does in each interval, and why | Every plot comes from the model |
| 7. Checks and sources | Hand value against simulated value, fault tests, `app_notes.csv` references | Differences are explained and untested items are listed |

## How it is applied

- Sections 1 to 5 are split into power stage, control, protection and add-ons. Each of these is one module with all seven parts.
- Sections 6 to 8 hold no new power circuit, so part 5 becomes a timing or fault test model.
- Each module is one guide (PDF and HTML). The next one starts after approval.

## Decisions

| Date | Decision |
|---|---|
| 2026-12-29 | One controller (F280039C) on the 48 V side. This settles D2 in the Section 0 draft |
| 2026-12-29 | Any Tier 1 trip stops every stage until a reset, as in the prompt. This settles D3 in the Section 0 draft |
| 2026-12-30 | No two-page book spread in any guide |
| 2026-12-30 | Every guide in colour: one colour with arrows for each current path, a current-path picture for each waveform step, Simulink pictures with net connectors and no cut edges |
| 2026-12-30 | Module 1.1 (PFC power stage) approved |
