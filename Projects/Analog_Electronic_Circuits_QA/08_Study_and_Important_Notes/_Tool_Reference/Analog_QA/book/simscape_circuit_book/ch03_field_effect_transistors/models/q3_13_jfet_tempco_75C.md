# Q3.13 — q3_13_jfet_tempco_75C

- **Topic:** T3.3 JFET Current Sources
- **Circuit / Question:** A JFET current source passes the room-temperature test, but in the 75 °C box test its current has moved 12 %. Why, and is there a bias current at which the drift disappears?
- **Simulink Model File:** [`q3_13_jfet_tempco_75C.slx`](../../../../simulations/models/q3_13_jfet_tempco_75C.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch03.m`](../../../../simulations/make_waveforms_ch03.m) (`q13`)
- **Reference Waveform:** [`q3_13.png`](../../../../diagrams/waveforms/q3_13.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `1` |
| `MaxStep` | `1e-3` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `FW_vg` | `FromWorkspace` | `VariableName` | `u_vg` |
| `FW_vg` | `FromWorkspace` | `OutputAfterFinalValue` | `Holding final value` |
| `VD` | `dc_voltage` | `BlockRotation` | `270` |
| `VD` | `dc_voltage` | `BlockMirror` | `on` |
| `VD` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `VD` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `VD` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `VD` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `VD` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `VD` | `dc_voltage` | `SchemaVersion` | `1` |
| `VD` | `dc_voltage` | `v0` | `10 V` |
| `VG` | `controlled_voltage` | `BlockRotation` | `270` |
| `VG` | `controlled_voltage` | `BlockMirror` | `on` |
| `VG` | `controlled_voltage` | `LibraryVersion` | `26002000.1` |
| `VG` | `controlled_voltage` | `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `VG` | `controlled_voltage` | `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `VG` | `controlled_voltage` | `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `VG` | `controlled_voltage` | `ComponentVariantNames` | `["controlled_voltage"]` |
| `VG` | `controlled_voltage` | `SchemaVersion` | `1` |

### MATLAB Workspace Input Waveforms (`drive`)

| Signal / Variable | Driven Port | Time-Value Waveform | Unit |
|---|---|---|---|
| `u_vg` | `VG:R1` | `[0 -2.4; 1 0]` | `V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (13 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `FW_vg` | `FromWorkspace` | `FromWorkspace` | — |
| 2 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 3 | `IS_i` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 4 | `J` | `Simscape variant` | `ee_lib/Semiconductors & Converters/N-Channel JFET` | `G`, `D`, `S` |
| 5 | `PS2S_i` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 6 | `PS2S_vgs` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 7 | `S2PS_vg` | `Simulink-PS Converter` | `nesl_utility/Simulink-PS Converter` | — |
| 8 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 9 | `VD` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 10 | `VG` | `controlled_voltage` | `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source` | `p`, `vT`, `n` |
| 11 | `VS_vgs` | `voltage` | `fl_lib/Electrical/Electrical Sensors/Voltage Sensor` | `p`, `V`, `n` |
| 12 | `log_i` | `ToWorkspace` | `ToWorkspace` | — |
| 13 | `log_vgs` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `FW_vg` — `FromWorkspace`
- **Library Path:** `FromWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `u_vg` |
| `OutputAfterFinalValue` | `Holding final value` |

#### 2. `GND` — `reference`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Electrical Reference`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.reference` |
| `ComponentPath` | `foundation.electrical.elements.reference` |
| `ComponentVariants` | `["foundation.electrical.elements.reference"]` |
| `ComponentVariantNames` | `["reference"]` |
| `SchemaVersion` | `1` |

#### 3. `IS_i` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 4. `J` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/N-Channel JFET`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.n_jfet` |
| `ComponentPath` | `ee.semiconductors.n_jfet` |
| `ComponentVariants` | `["ee.semiconductors.n_jfet","ee.semiconductors.n_jfet_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:n_jfet_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:n_jfet_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `ee.enum.semiconductors.paramJFET.equationParameters 1` |
| `Beta` | `0.000990633 A/V^2` |
| `IS` | `1e-14 A` |
| `Tmeas` | `25 degC` |
| `Vt0` | `-2.11 V` |
| `Lchannel` | `0 1/V` |
| `Idss` | `3 mA` |
| `Idss_v` | `[0, 15] V` |
| `ssig` | `[3000, 10] uS` |
| `ssig_v` | `[0, 15] V` |
| `RS` | `0.0001 Ohm` |
| `RD` | `0.01 Ohm` |
| `C_param` | `ee.enum.semiconductors.paramJFET.dataSheet 1` |
| `C_GS` | `3 pF` |
| `C_GD` | `1.5 pF` |
| `C_iss` | `4.5 pF` |
| `C_rss` | `1.5 pF` |
| `prmDatasheet` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `prmEquCoeff` | `ee.enum.semiconductors.paramJFETTemperature.none 1` |
| `Igss_T2` | `-200 nA` |
| `Idss_T2` | `2.5 mA` |
| `Tmeas2` | `125 degC` |
| `TdeviceDatasheet` | `25 degC` |
| `BEXDatasheet` | `-1.5 1` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `dVt0_dT` | `-2 mV/K` |
| `BEXEquCoeff` | `-1.5 1` |
| `TdeviceEquCoeff` | `25 degC` |
| `Igss` | `-1 nA` |
| `i_g` | `0 A` |
| `i_d` | `0 A` |
| `vgs` | `0 V` |
| `vgd` | `0 V` |
| `v_Cgs_priority` | `High` |
| `v_Cgs` | `0 V` |
| `v_Cgd_priority` | `High` |
| `v_Cgd` | `0 V` |
| `thermal_network_parameterization` | `ee.enum.thermalNetworkTopology.junctionCase 1` |
| `Rth` | `[0, 10] K/W` |
| `Rth_Cauer` | `[1, 3, 10] K/W` |
| `Rth_Foster` | `[.08, .14, .22, .16] K/W` |
| `thermal_mass_parameterization` | `ee.enum.thermalNetwork.timeconstant 1` |
| `thermal_mass` | `[0, 1] J/K` |
| `thermal_mass_Cauer` | `[.1, .3, 1] J/K` |
| `thermal_mass_Foster` | `[.001, .005, .05, .5] J/K` |
| `thermal_time_constant` | `[0, 10] s` |
| `thermal_time_constant_Cauer` | `[1, 3, 10] s` |
| `thermal_time_constant_Foster` | `[7e-05, .0007, .01, .08] s` |
| `thermal_mass_initial_temperatures` | `[25, 25] degC` |
| `thermal_mass_initial_temperatures_Cauer` | `[25, 25, 25] degC` |
| `Tvec_initial_Foster` | `[25, 25, 25, 25] degC` |

#### 5. `PS2S_i` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `A` |
| `AffineConversion` | `off` |

#### 6. `PS2S_vgs` — `PS-Simulink Converter`
- **Library Path:** `nesl_utility/PS-Simulink Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_output` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `VectorFormat` | `inherit` |
| `Unit` | `V` |
| `AffineConversion` | `off` |

#### 7. `S2PS_vg` — `Simulink-PS Converter`
- **Library Path:** `nesl_utility/Simulink-PS Converter`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `ps_input` |
| `LeftPortType` | `input` |
| `RightPortType` | `output` |
| `PseudoPeriodic` | `off` |
| `NoiseDistribution` | `none` |
| `Unit` | `V` |
| `AffineConversion` | `off` |
| `FilteringAndDerivatives` | `provide` |
| `SimscapeFilterOrder` | `1` |
| `InputFilterTimeConstant` | `0.001` |
| `UdotUserProvided` | `0` |

#### 8. `Solver` — `Solver Configuration`
- **Library Path:** `nesl_utility/Solver Configuration`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `13.0` |
| `PhysicalDomain` | `network_engine_domain` |
| `SubClassName` | `solver` |
| `LeftPortType` | `input` |
| `RightPortType` | `generic` |
| `SimulateNoise` | `off` |
| `Profile` | `off` |
| `UseLocalSampling` | `off` |
| `EnableSwitchedLinearOptims` | `on` |
| `FrequencyDomain` | `off` |
| `UseCCode` | `off` |
| `RelTol` | `0.001` |
| `AbsTol` | `0.001` |
| `MinStep` | `1e-09` |
| `ToWorkspace` | `off` |
| `RevertToSquareIcSolve` | `off` |
| `NumHomotopyIterations` | `100` |
| `PhasorMode` | `off` |
| `PhasorModeNumHarmonics` | `1` |
| `ConsistencySolver` | `NEWTON_XTOL_AFTER_FTOL` |
| `CanonicalOrdering` | `CANONICAL` |
| `OptimizeIntermediates` | `OPTIMIZED` |
| `MulticoreSolverChoice` | `BACKWARD_EULER` |
| `IndexReductionMethod` | `DerivativeReplacement` |
| `DoDC` | `on` |
| `ResidualTolerance` | `1e-09` |
| `ConsistencyTolSource` | `GLOBAL` |
| `ConsistencyAbsTol` | `0.001` |
| `ConsistencyRelTol` | `0.001` |
| `ConsistencyTolFactor` | `0.001` |
| `UseLocalSolver` | `off` |
| `LocalSolverChoice` | `NE_BACKWARD_EULER_ADVANCER` |
| `ResolveIndetEquations` | `on` |
| `FunctionEvalNumThread` | `1` |
| `LocalSolverSampleTime` | `0.001` |
| `DoFixedCost` | `off` |
| `MaxNonlinIter` | `3` |
| `MaxModeIter` | `2` |
| `ComputeImpulses` | `off` |
| `ImpulseIterations` | `2` |
| `LinearAlgebra` | `auto` |
| `LinearAlgebraNumThread` | `0` |
| `EquationFormulation` | `NE_TIME_EF` |
| `DelaysMemoryBudget` | `1024` |
| `AutomaticFiltering` | `on` |
| `FilteringTimeConstant` | `0.001` |
| `PartitionStorageMethod` | `AS_NEEDED` |
| `PartitionMemoryBudget` | `1024` |
| `PartitionMethod` | `BALANCED` |
| `MultibodyUseLocalSolver` | `off` |
| `MultibodyLocalSolverChoice` | `ODE1` |
| `MultibodyLocalSolverSampleTime` | `0.001` |

#### 9. `VD` — `dc_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/DC Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `ComponentVariantNames` | `["dc_voltage"]` |
| `SchemaVersion` | `1` |
| `v0` | `10 V` |

#### 10. `VG` — `controlled_voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sources/Controlled Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentPath` | `foundation.electrical.sources.controlled_voltage` |
| `ComponentVariants` | `["foundation.electrical.sources.controlled_voltage"]` |
| `ComponentVariantNames` | `["controlled_voltage"]` |
| `SchemaVersion` | `1` |

#### 11. `VS_vgs` — `voltage`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Voltage Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.voltage` |
| `ComponentPath` | `foundation.electrical.sensors.voltage` |
| `ComponentVariants` | `["foundation.electrical.sensors.voltage"]` |
| `ComponentVariantNames` | `["voltage"]` |
| `SchemaVersion` | `1` |

#### 12. `log_i` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `i` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

#### 13. `log_vgs` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `vgs` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Solver [rconn:1]` ↔ `GND [V]`
2. Connect `S2PS_vg [rconn:1]` ↔ `VG [vT]`
3. Connect `VS_vgs [V]` ↔ `PS2S_vgs [lconn:1]`
4. Connect `VD [p]` ↔ `IS_i [p]`
5. Connect `IS_i [n]` ↔ `J [D]`
6. Connect `IS_i [I]` ↔ `PS2S_i [lconn:1]`

### Signal (Simulink) Connections

1. Route `FW_vg [out:1]` → `S2PS_vg [in:1]`
2. Route `PS2S_vgs [out:1]` → `log_vgs [in:1]`
3. Route `PS2S_i [out:1]` → `log_i [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q3_13_jfet_tempco_75C.slx');
out = sim('q3_13_jfet_tempco_75C');
```

![Waveform for q3_13_jfet_tempco_75C](../../../../diagrams/waveforms/q3_13.png)
