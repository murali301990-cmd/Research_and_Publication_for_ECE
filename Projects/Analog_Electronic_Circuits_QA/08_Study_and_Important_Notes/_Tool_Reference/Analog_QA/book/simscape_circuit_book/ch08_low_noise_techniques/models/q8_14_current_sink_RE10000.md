# Q8.14 — q8_14_current_sink_RE10000

- **Topic:** T8.3 BJT Amplifier Noise: e_n, i_n and Noise from NF Specifications
- **Circuit / Question:** A 1 mA BJT current sink biases a sensor (or drives a laser diode). How noisy is its output current, and how does an emitter resistor change it?
- **Simulink Model File:** [`q8_14_current_sink_RE10000.slx`](../../../../simulations/models/q8_14_current_sink_RE10000.slx)
- **MATLAB Builder Script:** [`make_waveforms_ch08.m`](../../../../simulations/make_waveforms_ch08.m) (`q14`)
- **Reference Waveform:** [`q8_14.png`](../../../../diagrams/waveforms/q8_14.png)

## Step 1: Create Model & Configure Solver

Open MATLAB, create a new Simulink model (or open the saved `.slx`), and apply these solver settings in **Modeling -> Model Settings (Ctrl+E)**:

| Setting | Value |
|---|---|
| `SolverName` | `ode23t` |
| `StopTime` | `0.3` |
| `MaxStep` | `5e-06` |
| `RelTol` | `1e-6` |

## Step 2: Input & Stimulus Details

### Model Input & Source Blocks

| Input / Source Block | Mask / Type | Parameter | Value |
|---|---|---|---|
| `Inc` | `current_source` | `BlockRotation` | `270` |
| `Inc` | `current_source` | `BlockMirror` | `on` |
| `Inc` | `current_source` | `LibraryVersion` | `26002000.3` |
| `Inc` | `current_source` | `SourceFile` | `ee.sources.current_source` |
| `Inc` | `current_source` | `ComponentPath` | `ee.sources.current_source` |
| `Inc` | `current_source` | `ComponentVariants` | `["ee.sources.current_source"]` |
| `Inc` | `current_source` | `ComponentVariantNames` | `["current_source"]` |
| `Inc` | `current_source` | `SchemaVersion` | `1` |
| `Inc` | `current_source` | `dc_current` | `0 A` |
| `Inc` | `current_source` | `ac_current` | `0 A` |
| `Inc` | `current_source` | `ac_shift` | `0 rad` |
| `Inc` | `current_source` | `ac_frequency` | `60 Hz` |
| `Inc` | `current_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `Inc` | `current_source` | `PSD` | `3.204354e-22 A^2/Hz` |
| `Inc` | `current_source` | `sample_time` | `2e-05 s` |
| `Inc` | `current_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `Inc` | `current_source` | `user_seed` | `801 1` |
| `Inc` | `current_source` | `auto_seed` | `1045931777 1` |
| `Inc` | `current_source` | `i` | `0 A` |
| `Inc` | `current_source` | `v` | `0 V` |
| `REn` | `voltage_source` | `BlockRotation` | `270` |
| `REn` | `voltage_source` | `BlockMirror` | `on` |
| `REn` | `voltage_source` | `LibraryVersion` | `26002000.3` |
| `REn` | `voltage_source` | `SourceFile` | `ee.sources.voltage_source` |
| `REn` | `voltage_source` | `ComponentPath` | `ee.sources.voltage_source` |
| `REn` | `voltage_source` | `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `REn` | `voltage_source` | `ComponentVariantNames` | `["voltage_source"]` |
| `REn` | `voltage_source` | `SchemaVersion` | `1` |
| `REn` | `voltage_source` | `dc_voltage` | `0 V` |
| `REn` | `voltage_source` | `ac_voltage` | `0 V` |
| `REn` | `voltage_source` | `ac_shift` | `0 rad` |
| `REn` | `voltage_source` | `ac_frequency` | `60 Hz` |
| `REn` | `voltage_source` | `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `REn` | `voltage_source` | `PSD` | `1.6465619974e-16 V^2/Hz` |
| `REn` | `voltage_source` | `sample_time` | `2e-05 s` |
| `REn` | `voltage_source` | `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `REn` | `voltage_source` | `user_seed` | `802 1` |
| `REn` | `voltage_source` | `auto_seed` | `3991156871 1` |
| `REn` | `voltage_source` | `i` | `0 A` |
| `REn` | `voltage_source` | `v` | `0 V` |
| `Vb` | `dc_voltage` | `BlockRotation` | `270` |
| `Vb` | `dc_voltage` | `BlockMirror` | `on` |
| `Vb` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vb` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vb` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vb` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vb` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vb` | `dc_voltage` | `v0` | `10.650753 V` |
| `Vcc` | `dc_voltage` | `BlockRotation` | `270` |
| `Vcc` | `dc_voltage` | `BlockMirror` | `on` |
| `Vcc` | `dc_voltage` | `LibraryVersion` | `26002000.1` |
| `Vcc` | `dc_voltage` | `SourceFile` | `foundation.electrical.sources.dc_voltage` |
| `Vcc` | `dc_voltage` | `ComponentPath` | `foundation.electrical.sources.dc_voltage` |
| `Vcc` | `dc_voltage` | `ComponentVariants` | `["foundation.electrical.sources.dc_voltage"]` |
| `Vcc` | `dc_voltage` | `ComponentVariantNames` | `["dc_voltage"]` |
| `Vcc` | `dc_voltage` | `SchemaVersion` | `1` |
| `Vcc` | `dc_voltage` | `v0` | `15 V` |

## Step 3: Block Inventory & Full Mask Parameter Tables

### 3A. Block Inventory (11 blocks)

| # | Block Name | Mask / Type | Library Path | Ports |
|---|---|---|---|---|
| 1 | `GND` | `reference` | `fl_lib/Electrical/Electrical Elements/Electrical Reference` | `V` |
| 2 | `IS_io` | `current` | `fl_lib/Electrical/Electrical Sensors/Current Sensor` | `p`, `I`, `n` |
| 3 | `Inc` | `current_source` | `ee_lib/Sources/Current Source` | `p`, `n` |
| 4 | `PS2S_io` | `PS-Simulink Converter` | `nesl_utility/PS-Simulink Converter` | — |
| 5 | `Q` | `Simscape variant` | `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor` | `B`, `C`, `E` |
| 6 | `RE` | `resistor` | `fl_lib/Electrical/Electrical Elements/Resistor` | `p`, `n` |
| 7 | `REn` | `voltage_source` | `ee_lib/Sources/Voltage Source` | `p`, `n` |
| 8 | `Solver` | `Solver Configuration` | `nesl_utility/Solver Configuration` | — |
| 9 | `Vb` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 10 | `Vcc` | `dc_voltage` | `fl_lib/Electrical/Electrical Sources/DC Voltage Source` | `p`, `n` |
| 11 | `log_io` | `ToWorkspace` | `ToWorkspace` | — |

### 3B. Detailed Mask & Block Parameters (Per Block)

#### 1. `GND` — `reference`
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

#### 2. `IS_io` — `current`
- **Library Path:** `fl_lib/Electrical/Electrical Sensors/Current Sensor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.sensors.current` |
| `ComponentPath` | `foundation.electrical.sensors.current` |
| `ComponentVariants` | `["foundation.electrical.sensors.current"]` |
| `ComponentVariantNames` | `["current"]` |
| `SchemaVersion` | `1` |

#### 3. `Inc` — `current_source`
- **Library Path:** `ee_lib/Sources/Current Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.current_source` |
| `ComponentPath` | `ee.sources.current_source` |
| `ComponentVariants` | `["ee.sources.current_source"]` |
| `ComponentVariantNames` | `["current_source"]` |
| `SchemaVersion` | `1` |
| `dc_current` | `0 A` |
| `ac_current` | `0 A` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `3.204354e-22 A^2/Hz` |
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `801 1` |
| `auto_seed` | `1045931777 1` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 4. `PS2S_io` — `PS-Simulink Converter`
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

#### 5. `Q` — `Simscape variant`
- **Library Path:** `ee_lib/Semiconductors & Converters/NPN Bipolar Transistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.semiconductors.bjt_npn` |
| `ComponentPath` | `ee.semiconductors.bjt_npn` |
| `ComponentVariants` | `["ee.semiconductors.bjt_npn","ee.semiconductors.bjt_npn_thermal"]` |
| `ComponentVariantNames` | `["physmod:ee:library:comments:semiconductors:bjt_npn_sscx:noThermalPort","physmod:ee:library:comments:semiconductors:bjt_npn_sscx:showThermalPort"]` |
| `SchemaVersion` | `1` |
| `parameterization` | `2 1` |
| `BF` | `100 1` |
| `IS` | `1e-14 A` |
| `VAF` | `200 V` |
| `hfe` | `100 1` |
| `hoe` | `50e-6 1/Ohm` |
| `Ic_h` | `1 mA` |
| `Vce_h` | `5 V` |
| `V1` | `0.55 V` |
| `I1` | `0.5 mA` |
| `BR` | `1 1` |
| `Tmeas` | `25 degC` |
| `RC` | `0.01 Ohm` |
| `RE` | `1e-4 Ohm` |
| `RB` | `0.001 Ohm` |
| `C_BC` | `0.1 pF` |
| `C_BE` | `0.1 pF` |
| `TF` | `0 us` |
| `TR` | `0 us` |
| `prmDatasheet` | `1 1` |
| `prmEquCoeff` | `1 1` |
| `hfe_T2` | `125 1` |
| `XTB` | `0 1` |
| `V1_T2` | `0.45 V` |
| `I1_T2` | `0.5 mA` |
| `Tmeas2` | `125 degC` |
| `EG` | `1.11 eV` |
| `XTI` | `3 1` |
| `TdeviceDatasheet` | `25 degC` |
| `TdeviceEquCoeff` | `25 degC` |
| `ec` | `1 1` |
| `ib` | `0 A` |
| `ic` | `0 A` |
| `vce` | `0 V` |
| `vbe` | `0 V` |
| `Qbc_priority` | `High` |
| `Qbc` | `0 C` |
| `Qbe_priority` | `High` |
| `Qbe` | `0 C` |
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

#### 6. `RE` — `resistor`
- **Library Path:** `fl_lib/Electrical/Electrical Elements/Resistor`

| Mask / Block Parameter | Value |
|---|---|
| `LibraryVersion` | `26002000.1` |
| `SourceFile` | `foundation.electrical.elements.resistor` |
| `ComponentPath` | `foundation.electrical.elements.resistor` |
| `ComponentVariants` | `["foundation.electrical.elements.resistor"]` |
| `ComponentVariantNames` | `["resistor"]` |
| `SchemaVersion` | `1` |
| `R` | `10000 Ohm` |
| `i` | `0 A` |
| `v` | `0 V` |

#### 7. `REn` — `voltage_source`
- **Library Path:** `ee_lib/Sources/Voltage Source`

| Mask / Block Parameter | Value |
|---|---|
| `BlockRotation` | `270` |
| `BlockMirror` | `on` |
| `LibraryVersion` | `26002000.3` |
| `SourceFile` | `ee.sources.voltage_source` |
| `ComponentPath` | `ee.sources.voltage_source` |
| `ComponentVariants` | `["ee.sources.voltage_source"]` |
| `ComponentVariantNames` | `["voltage_source"]` |
| `SchemaVersion` | `1` |
| `dc_voltage` | `0 V` |
| `ac_voltage` | `0 V` |
| `ac_shift` | `0 rad` |
| `ac_frequency` | `60 Hz` |
| `noise_mode` | `ee.enum.sources.noise.Enabled 1` |
| `PSD` | `1.6465619974e-16 V^2/Hz` |
| `sample_time` | `2e-05 s` |
| `repeatability` | `ee.enum.sources.repeatability.SpecifySeed 1` |
| `user_seed` | `802 1` |
| `auto_seed` | `3991156871 1` |
| `i` | `0 A` |
| `v` | `0 V` |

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
| `DoDC` | `off` |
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

#### 9. `Vb` — `dc_voltage`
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
| `v0` | `10.650753 V` |

#### 10. `Vcc` — `dc_voltage`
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
| `v0` | `15 V` |

#### 11. `log_io` — `ToWorkspace`
- **Library Path:** `ToWorkspace`

| Mask / Block Parameter | Value |
|---|---|
| `VariableName` | `io` |
| `MaxDataPoints` | `inf` |
| `SaveFormat` | `Timeseries` |
| `SampleTime` | `-1` |

## Step 4: Wire Physical & Signal Connections

### Physical Network (Simscape) Connections

1. Connect `Vb [p]` ↔ `Q [B]`
2. Connect `GND [V]` ↔ `Solver [rconn:1]`, `Vb [n]`, `REn [n]`, `Vcc [n]`
3. Connect `IS_io [I]` ↔ `PS2S_io [lconn:1]`
4. Connect `Vcc [p]` ↔ `IS_io [p]`
5. Connect `Q [E]` ↔ `Inc [n]`, `RE [p]`
6. Connect `Inc [p]` ↔ `Q [C]`, `IS_io [n]`
7. Connect `RE [n]` ↔ `REn [p]`

### Signal (Simulink) Connections

1. Route `PS2S_io [out:1]` → `log_io [in:1]`

## Step 5: Run Simulation & Verify Output

```matlab
open_system('simulations/models/q8_14_current_sink_RE10000.slx');
out = sim('q8_14_current_sink_RE10000');
```

![Waveform for q8_14_current_sink_RE10000](../../../../diagrams/waveforms/q8_14.png)
