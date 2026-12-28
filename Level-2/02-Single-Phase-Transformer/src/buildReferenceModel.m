function buildReferenceModel(file, c, ZL, angleDeg, residual, tEnd)
%BUILDREFERENCEMODEL  Same transformer with MathWorks' Saturable Transformer.
%   Requires Simscape Electrical (Specialized Power Systems). ZL is the load
%   impedance on the low-voltage side in ohms; Inf leaves it open.
%   The supply is a controlled source, so the circuit starts de-energised.
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end
new_system(name);
closeModel = onCleanup(@() close_system(name, 0));
num = @(x) mat2str(x, 17);
set_param(name, 'Solver', 'ode23tb', 'StopTime', num(tEnd), 'RelTol', '1e-6', ...
          'MaxStep', '2e-5', 'ReturnWorkspaceOutputs', 'on');
path = @(b) [name '/' b];
add_block('sps_lib/powergui', path('powergui'), 'Position', [30 20 110 50]);

[flux, current] = magnetisingCurve(c);
half = [real(c.Z1) imag(c.Z1)]/c.Zbase;
T = path('Transformer');
add_block('sps_lib/Power Grid Elements/Saturable Transformer', T, ...
          'Position', [420 110 500 210]);
set_param(T, 'ThreeWindings', 'off');
set_param(T, 'UNITS', 'pu', 'NominalPower', num([c.d.S c.d.f]), ...
    'Winding1', num([c.d.VH half]), 'Winding2', num([c.d.VL half]), ...
    'Saturation', num([current(:) flux(:)]), 'CoreLoss', num([c.Rc_pu residual]));

add_block('built-in/Sin', path('Supply voltage'), 'Position', [40 145 80 175], ...
    'Amplitude', num(sqrt(2)*c.d.VH), 'Frequency', num(c.w), ...
    'Phase', num(deg2rad(angleDeg)), 'SampleTime', '0');
add_block('sps_lib/Sources/Controlled Voltage Source', path('Source'), ...
    'Position', [140 135 180 185]);
add_block('sps_lib/Sensors and Measurements/Current Measurement', path('i1'), ...
    'Position', [270 105 300 135]);
add_block('sps_lib/Passives/Series RLC Branch', path('Load'), ...
    'Position', [570 135 630 185]);
set_param(path('Load'), 'NamePlacement', 'alternate');
set_param(path('Source'), 'ShowName', 'off');
if isinf(ZL)
    set_param(path('Load'), 'BranchType', 'R', 'Resistance', '1e6');
else
    set_param(path('Load'), 'BranchType', 'RL', 'Resistance', num(real(ZL)), ...
              'Inductance', num(imag(ZL)/c.w));
end
add_block('sps_lib/Sensors and Measurements/Voltage Measurement', path('v2'), ...
    'Position', [680 145 710 175]);

port = @(b) get_param(path(b), 'PortHandles');
src = port('Source');  tr = port('Transformer');  am = port('i1');
ld = port('Load');     vm = port('v2');
join_ = @(a, b) add_line(name, a, b, 'autorouting', 'on');
add_line(name, 'Supply voltage/1', 'Source/1', 'autorouting', 'on');
join_(src.RConn(1), am.LConn(1));   join_(am.RConn(1), tr.LConn(1));
join_(src.LConn(1), tr.LConn(2));
join_(tr.RConn(1), ld.LConn(1));    join_(tr.RConn(2), ld.RConn(1));
join_(ld.LConn(1), vm.LConn(1));    join_(ld.RConn(1), vm.LConn(2));
logs = {'log i1', 'i1', [340 40 400 66]; 'log v2', 'v2', [760 147 820 173]};
for k = 1:2
    add_block('built-in/ToWorkspace', path(logs{k,1}), 'VariableName', logs{k,2}, ...
        'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf', 'Position', logs{k,3});
    add_line(name, [logs{k,2} '/1'], [logs{k,1} '/1'], 'autorouting', 'on');
end
save_system(name, file);
end
