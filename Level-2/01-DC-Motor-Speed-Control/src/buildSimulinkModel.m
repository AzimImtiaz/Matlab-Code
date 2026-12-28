function buildSimulinkModel(file, p, c, s)
%BUILDSIMULINKMODEL  Create the closed-loop block diagram and save it as FILE.
%   The model uses only basic blocks (gains, sums, integrators, saturations),
%   so every term of the motor and controller equations is visible.
%   Parameters p, c, s are stored in the model workspace.
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end           % rebuilt below; avoids a name clash
new_system(name);
closeModel = onCleanup(@() close_system(name, 0));
ws = get_param(name, 'ModelWorkspace');
assignin(ws, 'p', p);  assignin(ws, 'c', c);  assignin(ws, 's', s);
set_param(name, 'Solver', 'ode45', 'StopTime', 's.tEnd', 'RelTol', '1e-7', ...
          'AbsTol', '1e-8', 'MaxStep', '5e-4', 'ReturnWorkspaceOutputs', 'on');

% --- Motor -------------------------------------------------------------
m = subsystem(name, 'DC Motor', {'V', 'Tload'}, {'w', 'ia'});
add(m, 'Sum',        'Voltage balance', 'Inputs', '+--');
add(m, 'Gain',       '1 over La', 'Gain', '1/p.La');
add(m, 'Integrator', 'Armature current');
add(m, 'Gain',       'Ra',        'Gain', 'p.Ra');
add(m, 'Gain',       'Back EMF K','Gain', 'p.K');
add(m, 'Gain',       'Torque K',  'Gain', 'p.K');
add(m, 'Sum',        'Torque balance', 'Inputs', '+--');
add(m, 'Gain',       '1 over J',  'Gain', '1/p.J');
add(m, 'Integrator', 'Speed');
add(m, 'Gain',       'Viscous B', 'Gain', 'p.B');
add(m, 'Bias',       'Add Tf',    'Bias', 'p.Tf');
add(m, 'Gain',       'Smoothing', 'Gain', '1/p.wSmooth');
add(m, 'Trigonometry','Direction','Operator', 'tanh');
add(m, 'Product',    'Opposing torque');
wire(m, {'V/1','Voltage balance/1'; 'Ra/1','Voltage balance/2'
         'Back EMF K/1','Voltage balance/3'; 'Voltage balance/1','1 over La/1'
         '1 over La/1','Armature current/1'; 'Armature current/1','Ra/1'
         'Armature current/1','Torque K/1'; 'Armature current/1','ia/1'
         'Torque K/1','Torque balance/1'; 'Viscous B/1','Torque balance/2'
         'Opposing torque/1','Torque balance/3'; 'Torque balance/1','1 over J/1'
         '1 over J/1','Speed/1'; 'Speed/1','Viscous B/1'; 'Speed/1','Back EMF K/1'
         'Speed/1','w/1'; 'Speed/1','Smoothing/1'; 'Smoothing/1','Direction/1'
         'Tload/1','Add Tf/1'; 'Add Tf/1','Opposing torque/1'
         'Direction/1','Opposing torque/2'});
Simulink.BlockDiagram.arrangeSystem(m);

% --- Speed controller ----------------------------------------------------
k = subsystem(name, 'Speed PI', {'wref', 'w'}, {'iref'});
piWithAntiWindup(k, 'wref', 'w', '', 'iref', 'c.Kpw', 'c.Kiw', 'c.Kaw', 'c.Imax', 'c.b');

% --- Current controller --------------------------------------------------
k = subsystem(name, 'Current PI', {'iref', 'ia', 'w'}, {'V'});
add(k, 'Gain', 'EMF feedforward', 'Gain', 'p.K');
wire(k, {'w/1','EMF feedforward/1'});
piWithAntiWindup(k, 'iref', 'ia', 'EMF feedforward', 'V', ...
                 'c.Kpi', 'c.Kii', 'c.Kai', 'c.Vdc', '');

% --- Top level -------------------------------------------------------------
add(name, 'Step', 'Ref step 1', 'Time','s.tRef1', 'Before','0', 'After','s.wRef1', 'SampleTime', '0');
add(name, 'Step', 'Ref step 2', 'Time','s.tRef2', 'Before','0', 'After','s.wRef2-s.wRef1', 'SampleTime', '0');
add(name, 'Step', 'Load step',  'Time','s.tLoad', 'Before','0', 'After','s.Tload', 'SampleTime', '0');
add(name, 'Sum',  'Reference',  'Inputs', '++');
wire(name, {'Ref step 1/1','Reference/1'; 'Ref step 2/1','Reference/2'
            'Reference/1','Speed PI/1'; 'DC Motor/1','Speed PI/2'
            'Speed PI/1','Current PI/1'; 'DC Motor/2','Current PI/2'
            'DC Motor/1','Current PI/3'; 'Current PI/1','DC Motor/1'
            'Load step/1','DC Motor/2'});
logs = {'wref','Reference/1'; 'w','DC Motor/1'; 'ia','DC Motor/2'
        'iref','Speed PI/1'; 'V','Current PI/1'};
for i = 1:size(logs, 1)
    b = ['log ' logs{i,1}];
    add(name, 'ToWorkspace', b, 'VariableName', logs{i,1}, 'SaveFormat', 'Timeseries', ...
        'MaxDataPoints', 'inf');
    wire(name, {logs{i,2}, [b '/1']});
end
Simulink.BlockDiagram.arrangeSystem(name);
save_system(name, file);
end

function path = subsystem(parent, title, inputs, outputs)
path = [parent '/' title];
add_block('simulink/Ports & Subsystems/Subsystem', path);
delete_line(path, 'In1/1', 'Out1/1');
delete_block([path '/In1']);
delete_block([path '/Out1']);
for i = 1:numel(inputs),  add(path, 'Inport',  inputs{i});  end
for i = 1:numel(outputs), add(path, 'Outport', outputs{i}); end
end

function add(parent, type, title, varargin)
if strcmp(type, 'Sum')
    varargin = [varargin {'IconShape', 'rectangular'}];
end
add_block(['built-in/' type], [parent '/' title], varargin{:});
end

function wire(parent, pairs)
for i = 1:size(pairs, 1)
    add_line(parent, pairs{i,1}, pairs{i,2}, 'autorouting', 'on');
end
end

function piWithAntiWindup(k, ref, fb, ff, out, Kp, Ki, Ka, limit, weight)
add(k, 'Sum',        'Error', 'Inputs', '+-');
add(k, 'Gain',       'Kp', 'Gain', Kp);
add(k, 'Gain',       'Ki', 'Gain', Ki);
add(k, 'Sum',        'Integrator input', 'Inputs', '++');
add(k, 'Integrator', 'Integral');
add(k, 'Saturate',   'Limit', 'UpperLimit', limit, 'LowerLimit', ['-' limit]);
add(k, 'Sum',        'Excess', 'Inputs', '+-');
add(k, 'Gain',       'Back-calculation', 'Gain', Ka);
if isempty(ff)
    add(k, 'Sum', 'PI sum', 'Inputs', '++');
else
    add(k, 'Sum', 'PI sum', 'Inputs', '+++');
    wire(k, {[ff '/1'],'PI sum/3'});
end
if isempty(weight)
    wire(k, {'Error/1','Kp/1'});
else                                        % proportional path sees b*ref - fb
    add(k, 'Gain', 'Set-point weight', 'Gain', weight);
    add(k, 'Sum',  'Weighted error', 'Inputs', '+-');
    wire(k, {[ref '/1'],'Set-point weight/1'; 'Set-point weight/1','Weighted error/1'
             [fb '/1'],'Weighted error/2'; 'Weighted error/1','Kp/1'});
end
wire(k, {[ref '/1'],'Error/1'; [fb '/1'],'Error/2'; 'Error/1','Ki/1'
         'Ki/1','Integrator input/1'; 'Back-calculation/1','Integrator input/2'
         'Integrator input/1','Integral/1'; 'Kp/1','PI sum/1'; 'Integral/1','PI sum/2'
         'PI sum/1','Limit/1'; 'Limit/1',[out '/1']; 'Limit/1','Excess/1'
         'PI sum/1','Excess/2'; 'Excess/1','Back-calculation/1'});
Simulink.BlockDiagram.arrangeSystem(k);
end
