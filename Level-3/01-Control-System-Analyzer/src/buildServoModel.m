function buildServoModel(file, p, c, s)
%BUILDSERVOMODEL  Create the PID position servo from basic Simulink blocks.
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
ws = get_param(name, 'ModelWorkspace');
assignin(ws, 'p', p);  assignin(ws, 'c', c);  assignin(ws, 's', rmfield(s, {'ref', 'load'}));
set_param(name, 'Solver', 'ode45', 'StopTime', 's.tEnd', 'RelTol', '1e-7', ...
    'AbsTol', '1e-9', 'MaxStep', '5e-4', 'ReturnWorkspaceOutputs', 'on');
add = @(type, title, varargin) add_block(['built-in/' type], [name '/' title], varargin{:});
sumBlock = @(title, signs) add('Sum', title, 'Inputs', signs, 'IconShape', 'rectangular');
add('Constant', 'Reference', 'Value', num2str(s.ref(0)));
sumBlock('Error', '+-');
add('Gain', 'Kp', 'Gain', 'c.Kp');            add('Gain', 'Ki', 'Gain', 'c.Ki');
add('TransferFcn', 'Derivative', 'Numerator', '[c.Kd 0]', 'Denominator', '[c.Tf 1]');
sumBlock('Anti-windup sum', '++');            add('Integrator', 'Integral');
sumBlock('PID sum', '++-');
add('Saturate', 'Voltage limit', 'UpperLimit', 'p.Vmax', 'LowerLimit', '-p.Vmax');
sumBlock('Excess', '+-');                     add('Gain', 'Ka', 'Gain', 'c.Ka');
sumBlock('Armature voltage', '+--');          add('Gain', '1 over L', 'Gain', '1/p.L');
add('Integrator', 'Current');                 add('Gain', 'R', 'Gain', 'p.R');
add('Gain', 'Back EMF', 'Gain', 'p.K');       add('Gain', 'Torque', 'Gain', 'p.K');
sumBlock('Torque balance', '+--');            add('Gain', '1 over J', 'Gain', '1/p.J');
add('Integrator', 'Speed');                   add('Gain', 'Friction', 'Gain', 'p.b');
add('Integrator', 'Angle');
add('Step', 'Load torque', 'Time', 's.tLoad', 'Before', '0', 'After', num2str(s.load(s.tEnd)), 'SampleTime', '0');
wires = {'Reference/1','Error/1'; 'Angle/1','Error/2'; 'Error/1','Kp/1'; 'Error/1','Ki/1'
    'Angle/1','Derivative/1'; 'Ki/1','Anti-windup sum/1'; 'Ka/1','Anti-windup sum/2'
    'Anti-windup sum/1','Integral/1'; 'Kp/1','PID sum/1'; 'Integral/1','PID sum/2'
    'Derivative/1','PID sum/3'; 'PID sum/1','Voltage limit/1'; 'Voltage limit/1','Excess/1'
    'PID sum/1','Excess/2'; 'Excess/1','Ka/1'; 'Voltage limit/1','Armature voltage/1'
    'R/1','Armature voltage/2'; 'Back EMF/1','Armature voltage/3'; 'Armature voltage/1','1 over L/1'
    '1 over L/1','Current/1'; 'Current/1','R/1'; 'Current/1','Torque/1'; 'Torque/1','Torque balance/1'
    'Friction/1','Torque balance/2'; 'Load torque/1','Torque balance/3'; 'Torque balance/1','1 over J/1'
    '1 over J/1','Speed/1'; 'Speed/1','Friction/1'; 'Speed/1','Back EMF/1'; 'Speed/1','Angle/1'};
logs = {'theta','Angle/1'; 'i','Current/1'; 'u','Voltage limit/1'};
for k = 1:size(logs, 1)
    add('ToWorkspace', ['log ' logs{k,1}], 'VariableName', logs{k,1}, ...
        'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
    wires(end+1, :) = {logs{k,2}, ['log ' logs{k,1} '/1']}; %#ok<AGROW>
end
for k = 1:size(wires, 1), add_line(name, wires{k,1}, wires{k,2}, 'autorouting', 'on'); end
Simulink.BlockDiagram.arrangeSystem(name);
save_system(name, file);
end
