function L = sx_lib()
%SX_LIB Simscape Foundation library block paths used by the waveform models.
E = 'fl_lib/Electrical/';
L.R    = [E 'Electrical Elements/Resistor'];
L.C    = [E 'Electrical Elements/Capacitor'];
L.L    = [E 'Electrical Elements/Inductor'];
L.SW   = [E 'Electrical Elements/Switch'];
L.VR   = [E 'Electrical Elements/Variable Resistor'];
L.DCV  = [E 'Electrical Sources/DC Voltage Source'];
L.CVS  = [E 'Electrical Sources/Controlled Voltage Source'];
L.CCS  = [E 'Electrical Sources/Controlled Current Source'];
L.VS   = [E 'Electrical Sensors/Voltage Sensor'];
L.TRES = 'fl_lib/Thermal/Thermal Elements/Thermal Resistance';
L.TSRC = 'fl_lib/Thermal/Thermal Sources/Temperature Source';
L.SPS  = 'nesl_utility/Simulink-PS Converter';
L.PSS  = 'nesl_utility/PS-Simulink Converter';
end
