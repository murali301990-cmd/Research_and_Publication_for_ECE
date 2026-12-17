function ps = sx_pwl(m, name, t, y, unit, tau)
%SX_PWL Piecewise-linear physical signal: Clock -> 1-D Lookup -> Simulink-PS.
%   T, Y are the corner points; TAU is the converter's input-filter time
%   constant (it also supplies the derivative Simscape needs).
%   Returns the converter name; its physical output is port R1.
clk = [name '_clk']; lut = [name '_pwl']; ps = [name '_ps'];
addb(m, 'simulink/Sources/Clock', clk);
addb(m, 'simulink/Lookup Tables/1-D Lookup Table', lut, ...
    'BreakpointsForDimension1', mat2str(t, 10), 'Table', mat2str(y, 10), 'ExtrapMethod', 'Clip');
addb(m, 'nesl_utility/Simulink-PS Converter', ps, 'Unit', unit, ...
    'FilteringAndDerivatives', 'filter', 'SimscapeFilterOrder', '1', ...
    'InputFilterTimeConstant', num2str(tau));
sl(m, clk, lut); sl(m, lut, ps);
end
