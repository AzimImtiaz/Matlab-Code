function buildTrackingModel(file, m, b, tEnd)
%BUILDTRACKINGMODEL  P&O tracking of an irradiance step in Simulink.
%   The PV string is a two-dimensional lookup table I(V, G). The tracker
%   consists of unit delays, products and a sign, so every step is visible.
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
G = 100:25:1000;  V = linspace(0, 145, 600);
table = zeros(numel(V), numel(G));
for k = 1:numel(G)
    c = stringCurve(m, G(k)*ones(1, b.modules), m.Tref);
    table(:, k) = interp1(c.V, c.I, V, 'linear', NaN);
    beyond = V > c.Voc;
    table(beyond, k) = (V(beyond) - c.Voc)*(c.I(end) - c.I(end-1))/c.dV;   % as in simulateTracking
end
c = stringCurve(m, 1000*ones(1, b.modules), m.Tref);
ws = get_param(name, 'ModelWorkspace');
assignin(ws, 'b', b);  assignin(ws, 'Vgrid', V);  assignin(ws, 'Ggrid', G);
assignin(ws, 'Itable', table);  assignin(ws, 'Voc', c.Voc);
set_param(name, 'Solver', 'ode45', 'StopTime', num2str(tEnd), 'RelTol', '1e-6', ...
    'MaxStep', '1e-4', 'ReturnWorkspaceOutputs', 'on');
add = @(type, title, varargin) add_block(['built-in/' type], [name '/' title], varargin{:});
sumBlock = @(title, signs) add('Sum', title, 'Inputs', signs, 'IconShape', 'rectangular');
add('Step', 'Irradiance', 'Time', '1', 'Before', '1000', 'After', '400', 'SampleTime', '0');
add_block('simulink/Lookup Tables/2-D Lookup Table', [name '/PV string'], 'BreakpointsForDimension1', 'Vgrid', ...
    'BreakpointsForDimension2', 'Ggrid', 'Table', 'Itable');
sumBlock('Capacitor current', '+-');
add('Integrator', 'PV voltage', 'InitialCondition', 'Voc');  add('Gain', '1 over C', 'Gain', '1/b.C');
sumBlock('Inductor voltage', '+-');  add('Gain', '1 over L', 'Gain', '1/b.L');
add('Integrator', 'Inductor current', 'LimitOutput', 'on', 'LowerSaturationLimit', '0', 'UpperSaturationLimit', 'inf');
add('Fcn', 'Switch node', 'Expr', '(1-u(1))*(b.Vbus+b.Vd) + (b.rL+u(1)*b.Ron)*u(2)');
add('Mux', 'Mux', 'Inputs', '2');
add('TransferFcn', 'Filter v', 'Denominator', '[b.tau 1]');
add('TransferFcn', 'Filter i', 'Denominator', '[b.tau 1]');
add('ZeroOrderHold', 'Sample v', 'SampleTime', 'b.Ts');
add('ZeroOrderHold', 'Sample i', 'SampleTime', 'b.Ts');
add('Product', 'Power');  add('Product', 'dP x dV', 'Inputs', '3');
add('Fcn', 'Current flows', 'Expr', 'u(1) > b.iMin');
add('UnitDelay', 'Old P', 'SampleTime', 'b.Ts');  add('UnitDelay', 'Old v', 'SampleTime', 'b.Ts');
sumBlock('dP', '+-');  sumBlock('dV', '+-');
add('Fcn', 'Direction', 'Expr', '2*(u(1)>0) - 1');  add('Gain', 'Step', 'Gain', '-b.dD');
sumBlock('New duty', '++');  add('Saturate', 'Limits', 'LowerLimit', 'b.range(1)', 'UpperLimit', 'b.range(2)');
add('UnitDelay', 'Old duty', 'SampleTime', 'b.Ts', 'InitialCondition', 'b.D0 - b.dD');
add('Product', 'PV power');
w = {'PV voltage/1','PV string/1'; 'Irradiance/1','PV string/2'; 'PV string/1','Capacitor current/1'
    'Inductor current/1','Capacitor current/2'; 'Capacitor current/1','1 over C/1'; '1 over C/1','PV voltage/1'
    'PV voltage/1','Inductor voltage/1'; 'Switch node/1','Inductor voltage/2'; 'Inductor voltage/1','1 over L/1'
    '1 over L/1','Inductor current/1'; 'Limits/1','Mux/1'; 'Inductor current/1','Mux/2'; 'Mux/1','Switch node/1'
    'PV voltage/1','Filter v/1'; 'PV string/1','Filter i/1'; 'Filter v/1','Sample v/1'; 'Filter i/1','Sample i/1'
    'Sample v/1','Power/1'; 'Sample i/1','Power/2'; 'Power/1','dP/1'; 'Power/1','Old P/1'; 'Old P/1','dP/2'
    'Sample v/1','dV/1'; 'Sample v/1','Old v/1'; 'Old v/1','dV/2'; 'dP/1','dP x dV/1'; 'dV/1','dP x dV/2'; 'Sample i/1','Current flows/1'; 'Current flows/1','dP x dV/3'
    'dP x dV/1','Direction/1'; 'Direction/1','Step/1'; 'Step/1','New duty/1'; 'Old duty/1','New duty/2'
    'New duty/1','Limits/1'; 'Limits/1','Old duty/1'; 'PV voltage/1','PV power/1'; 'PV string/1','PV power/2'};
logs = {'P','PV power/1'; 'D','Limits/1'; 'v','PV voltage/1'};
for k = 1:3
    add('ToWorkspace', ['log ' logs{k,1}], 'VariableName', logs{k,1}, 'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
    w(end+1, :) = {logs{k,2}, ['log ' logs{k,1} '/1']}; %#ok<AGROW>
end
for k = 1:size(w, 1), add_line(name, w{k,1}, w{k,2}, 'autorouting', 'on'); end
Simulink.BlockDiagram.arrangeSystem(name);
save_system(name, file);
end
