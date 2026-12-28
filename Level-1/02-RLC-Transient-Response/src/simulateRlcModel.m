function [vC, i] = simulateRlcModel(R, L, C, Vs, v0, i0, t)
%SIMULATERLCMODEL Run rlc_series_model.slx and return vC and i at times t.
%   Requires Simulink. The model file is built first if it is missing.
m = 'rlc_series_model';
folder = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(folder, [m '.slx']))
    buildRlcModel(folder);
end
load_system(fullfile(folder, [m '.slx']));
closer = onCleanup(@() close_system(m, 0));
in = Simulink.SimulationInput(m);
names = {'R','L','C','Vs','v0','i0'};
values = {R, L, C, Vs, v0, i0};
for k = 1:numel(names)
    in = in.setVariable(names{k}, values{k}, 'Workspace', m);
end
in = in.setModelParameter('StopTime', num2str(t(end), 17), ...
    'OutputTimes', mat2str(t(:).', 17));
out = sim(in);
vC = reshape(out.yout{1}.Values.Data, size(t));
i = reshape(out.yout{2}.Values.Data, size(t));
end
