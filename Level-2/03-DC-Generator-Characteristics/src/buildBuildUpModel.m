function buildBuildUpModel(file, g, tEnd)
%BUILDBUILDUPMODEL  Simulink block diagram of the voltage build-up.
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
ws = get_param(name, 'ModelWorkspace');
assignin(ws, 'g', g);
set_param(name, 'Solver', 'ode45', 'StopTime', num2str(tEnd), 'RelTol', '1e-8', ...
    'AbsTol', '1e-9', 'MaxStep', '0.01', 'ReturnWorkspaceOutputs', 'on');
add = @(type, title, varargin) add_block(['built-in/' type], [name '/' title], varargin{:});
add('Sum', 'Voltage balance', 'Inputs', '+-', 'IconShape', 'rectangular');
add('Integrator', 'Flux linkage');
add('Fcn', 'Field current', 'Expr', 'g.b*u/(g.Lf*g.b - u)');
add('Fcn', 'Open-circuit curve', 'Expr', 'g.Er + g.a*u/(g.b + u)');
add('Gain', 'Rf + Ra', 'Gain', 'g.Rf + g.Ra');
add('Gain', 'Terminal voltage', 'Gain', 'g.Rf');
add('ToWorkspace', 'log V', 'VariableName', 'V', 'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
lines = {'Voltage balance/1','Flux linkage/1'; 'Flux linkage/1','Field current/1'
         'Field current/1','Open-circuit curve/1'; 'Field current/1','Rf + Ra/1'
         'Open-circuit curve/1','Voltage balance/1'; 'Rf + Ra/1','Voltage balance/2'
         'Field current/1','Terminal voltage/1'; 'Terminal voltage/1','log V/1'};
for k = 1:size(lines, 1)
    add_line(name, lines{k,1}, lines{k,2}, 'autorouting', 'on');
end
Simulink.BlockDiagram.arrangeSystem(name);
save_system(name, file);
end
