# Verified Simscape paths (MATLAB R2026b)

Written by `02_Simulations_and_Calculations/Build_Scripts/extract_ee_lib_paths.m`. Copy the last column into `add_block`.

| Component | Path to read | Use in add_block |
| :--- | :--- | :--- |
| Solver Configuration | `nesl_utility/Solver Configuration` | `sprintf('nesl_utility/Solver\nConfiguration')` |
| Electrical Reference | `ee_lib/Connectors & References/Electrical Reference` | `sprintf('ee_lib/Connectors &\nReferences/Electrical Reference')` |
| Electrical Reference | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `'fl_lib/Electrical/Electrical Elements/Electrical Reference'` |
| AC Voltage Source | `fl_lib/Electrical/Electrical Sources/AC Voltage Source` | `'fl_lib/Electrical/Electrical Sources/AC Voltage Source'` |
| DC Voltage Source | `ee_lib/Additional Components/SPICE Sources/DC Voltage Source` | `sprintf('ee_lib/Additional\nComponents/SPICE Sources/DC Voltage Source')` |
| DC Voltage Source | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `'fl_lib/Electrical/Electrical Sources/DC Voltage Source'` |
| Controlled Voltage Source | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `sprintf('fl_lib/Electrical/Electrical Sources/Controlled Voltage\nSource')` |
| Controlled Current Source | `fl_lib/Electrical/Electrical Sources/Controlled Current Source` | `sprintf('fl_lib/Electrical/Electrical Sources/Controlled Current\nSource')` |
| Diode | `ee_lib/Semiconductors & Converters/Diode` | `sprintf('ee_lib/Semiconductors &\nConverters/Diode')` |
| Diode | `fl_lib/Electrical/Electrical Elements/Diode` | `'fl_lib/Electrical/Electrical Elements/Diode'` |
| N-Channel MOSFET | `ee_lib/Semiconductors & Converters/N-Channel MOSFET` | `sprintf('ee_lib/Semiconductors &\nConverters/N-Channel MOSFET')` |
| Thyristor (Piecewise Linear) | `ee_lib/Semiconductors & Converters/Thyristor (Piecewise Linear)` | `sprintf('ee_lib/Semiconductors &\nConverters/Thyristor\n(Piecewise Linear)')`, ports: L1 gate, R1 anode, R2 cathode |
| MOSFET (Ideal, Switching) | `ee_lib/Semiconductors & Converters/MOSFET (Ideal, Switching)` | `sprintf('ee_lib/Semiconductors &\nConverters/MOSFET\n(Ideal, Switching)')`, ports: L1 gate, R1 drain, R2 source |
| Ideal Transformer | `fl_lib/Electrical/Electrical Elements/Ideal Transformer` | `'fl_lib/Electrical/Electrical Elements/Ideal Transformer'` |
| Inductor | `ee_lib/Passive/Inductor` | `'ee_lib/Passive/Inductor'` |
| Inductor | `fl_lib/Electrical/Electrical Elements/Inductor` | `'fl_lib/Electrical/Electrical Elements/Inductor'` |
| Capacitor | `ee_lib/Passive/Capacitor` | `'ee_lib/Passive/Capacitor'` |
| Capacitor | `fl_lib/Electrical/Electrical Elements/Capacitor` | `'fl_lib/Electrical/Electrical Elements/Capacitor'` |
| Resistor | `ee_lib/Passive/Resistor` | `'ee_lib/Passive/Resistor'` |
| Resistor | `fl_lib/Electrical/Electrical Elements/Resistor` | `'fl_lib/Electrical/Electrical Elements/Resistor'` |
| Current Sensor | `ee_lib/Sensors & Transducers/Current Sensor` | `sprintf('ee_lib/Sensors &\nTransducers/Current Sensor')` |
| Current Sensor | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `'fl_lib/Electrical/Electrical Sensors/Current Sensor'` |
| Voltage Sensor | `ee_lib/Sensors & Transducers/Voltage Sensor` | `sprintf('ee_lib/Sensors &\nTransducers/Voltage Sensor')` |
| Voltage Sensor | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `'fl_lib/Electrical/Electrical Sensors/Voltage Sensor'` |
| PS-Simulink Converter | `nesl_utility/PS-Simulink Converter` | `sprintf('nesl_utility/PS-Simulink\nConverter')` |
| Simulink-PS Converter | `nesl_utility/Simulink-PS Converter` | `sprintf('nesl_utility/Simulink-PS\nConverter')` |
| PWM Generator | `ee_sl_lib/Pulse Width Modulation/PWM Generator` | `sprintf('ee_sl_lib/Pulse Width\nModulation/PWM Generator')` |
| Connection Label | `nesl_utility/Connection Label` | `'nesl_utility/Connection Label'` |

## Not in these libraries

- **IGBT:** no block with exactly this name. Similar: `ee_lib/Additional Components/SPICE Semiconductors/SPICE NIGBT`, `ee_lib/Semiconductors & Converters/IGBT (Ideal, Switching)`, `ee_lib/Semiconductors & Converters/N-Channel IGBT`
