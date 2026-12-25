function aux184_controller(path)
%AUX184_CONTROLLER Charger / backup converter control, shared by both models.
%  Input : V_STACK [V].  Outputs: I_STACK [A] (+ charges the stack), BAL_EN (0/1).
add_block('built-in/Subsystem', path);
b = @(lib, name, pos, varargin) add_block(lib, [path '/' name], 'Position', pos, varargin{:});
b('simulink/Sources/In1',  'V_STACK', [20 93 50 107]);
b('simulink/Sources/Clock','t',       [20 180 50 200]);
% Charger: constant current, then constant voltage
b('simulink/Sources/Constant','V_set',[90 40 140 60], 'Value','P.V_sc_max');
b('simulink/Math Operations/Sum','Err',[170 45 190 65], 'Inputs','+-');
b('simulink/Math Operations/Gain','K_chg',[220 40 260 70], 'Gain','P.K_chg');
b('simulink/Discontinuities/Saturation','I_lim',[290 40 320 70], 'UpperLimit','P.I_chg', 'LowerLimit','0');
% Backup: constant power drawn from the stack
b('simulink/Discontinuities/Saturation','V_floor',[90 120 120 150], 'UpperLimit','inf', 'LowerLimit','1');
b('simulink/Math Operations/Math Function','Inv',[150 120 180 150], 'Operator','reciprocal');
b('simulink/Math Operations/Gain','Pin',[220 120 280 150], 'Gain','-P.P_load_W/P.eta');
% Mode and under-voltage latch
b('simulink/Logic and Bit Operations/Compare To Constant','Failed',[90 175 140 205], 'relop','>=', 'const','P.t_fail');
b('simulink/Logic and Bit Operations/Compare To Constant','Low',[90 230 140 260], 'relop','<', 'const','P.V_uv');
b('simulink/Logic and Bit Operations/Logical Operator','Trip',[180 205 210 235], 'Operator','AND');
b('simulink/Logic and Bit Operations/Logical Operator','Latch',[250 210 280 240], 'Operator','OR');
b('simulink/Discrete/Memory','Hold',[250 270 280 300], 'InitialCondition','0', 'Orientation','left');
b('simulink/Logic and Bit Operations/Logical Operator','Alive',[320 210 350 240], 'Operator','NOT');
b('simulink/Signal Routing/Switch','Mode',[370 100 400 160], 'Criteria','u2 ~= 0');
b('simulink/Signal Attributes/Data Type Conversion','En',[390 210 420 240], 'OutDataTypeStr','double');
b('simulink/Math Operations/Product','Off',[440 120 470 150]);
b('simulink/Continuous/Transfer Fcn','Lag',[500 120 560 150], 'Numerator','1', 'Denominator','[P.tau_i 1]');
b('simulink/Sinks/Out1','I_STACK',[600 128 630 142]);
b('simulink/Sinks/Out1','BAL_EN', [600 218 630 232]);
w = @(s, d) add_line(path, s, d, 'autorouting','on');
w('V_set/1','Err/1');  w('V_STACK/1','Err/2');  w('Err/1','K_chg/1');  w('K_chg/1','I_lim/1');
w('V_STACK/1','V_floor/1');  w('V_floor/1','Inv/1');  w('Inv/1','Pin/1');
w('t/1','Failed/1');  w('V_STACK/1','Low/1');
w('Failed/1','Trip/1');  w('Low/1','Trip/2');  w('Trip/1','Latch/1');
w('Latch/1','Hold/1');  w('Hold/1','Latch/2');  w('Latch/1','Alive/1');
w('Pin/1','Mode/1');  w('Failed/1','Mode/2');  w('I_lim/1','Mode/3');
w('Alive/1','En/1');  w('Mode/1','Off/1');  w('En/1','Off/2');  w('Off/1','Lag/1');
w('Lag/1','I_STACK/1');  w('En/1','BAL_EN/1');
end
