function buildRlcModel(folder)
%BUILDRLCMODEL Create the Simulink model rlc_series_model.slx.
%   The diagram integrates the two first-order circuit equations directly:
%       di/dt  = (Vs - R*i - vC)/L
%       dvC/dt = i/C
%   Vs, R, L, C, v0 and i0 are set by simulateRlcModel.
arguments
    folder (1,:) char = fileparts(mfilename('fullpath'))
end
m = 'rlc_series_model';
load_system('simulink');
if bdIsLoaded(m)
    close_system(m, 0);
end
new_system(m);
add_block('simulink/Sources/Constant', [m '/Source Vs'], 'Value', 'Vs', 'Position', [40 63 90 97]);
add_block('simulink/Math Operations/Sum', [m '/KVL'], 'Inputs', '+--', 'IconShape', 'rectangular', 'Position', [150 60 180 120]);
add_block('simulink/Math Operations/Gain', [m '/1 over L'], 'Gain', '1/L', 'Position', [220 70 270 110]);
add_block('simulink/Continuous/Integrator', [m '/Current i'], 'InitialCondition', 'i0', 'Position', [310 72 345 108]);
add_block('simulink/Math Operations/Gain', [m '/1 over C'], 'Gain', '1/C', 'Position', [410 70 460 110]);
add_block('simulink/Continuous/Integrator', [m '/Capacitor vC'], 'InitialCondition', 'v0', 'Position', [500 72 535 108]);
add_block('simulink/Math Operations/Gain', [m '/R'], 'Gain', 'R', 'Orientation', 'left', 'Position', [240 160 290 200]);
add_block('simulink/Sinks/Out1', [m '/vC'], 'Position', [610 83 640 97]);
add_block('simulink/Sinks/Out1', [m '/i'], 'Position', [410 23 440 37]);
link = @(a, b) add_line(m, a, b, 'autorouting', 'smart');
link('Source Vs/1', 'KVL/1');
link('KVL/1', '1 over L/1');
link('1 over L/1', 'Current i/1');
link('Current i/1', '1 over C/1');
link('Current i/1', 'i/1');
link('Current i/1', 'R/1');
link('R/1', 'KVL/2');
link('1 over C/1', 'Capacitor vC/1');
link('Capacitor vC/1', 'vC/1');
link('Capacitor vC/1', 'KVL/3');
set_param(m, 'SolverType', 'Variable-step', 'Solver', 'ode45', 'RelTol', '1e-8', ...
    'AbsTol', '1e-10', 'SaveOutput', 'on', 'SaveFormat', 'Dataset', ...
    'OutputOption', 'SpecifiedOutputTimes');
% Keep the Windows account name out of the saved file.
set_param(m, 'Creator', 'EEE Portfolio', 'ModifiedByFormat', 'EEE Portfolio');
save_system(m, fullfile(folder, [m '.slx']));
close_system(m, 0);
end
