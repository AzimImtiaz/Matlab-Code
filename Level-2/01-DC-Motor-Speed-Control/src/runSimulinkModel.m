function r = runSimulinkModel(file)
%RUNSIMULINKMODEL  Simulate the .slx and return the same fields as
%   simulateClosedLoop (t, ia, w, wref, iref, V).
[~, name] = fileparts(file);
load_system(file);
closeModel = onCleanup(@() close_system(name, 0));
out = sim(name);
r.t = out.w.Time;
for f = {'ia', 'w', 'wref', 'iref', 'V'}
    r.(f{1}) = squeeze(out.(f{1}).Data);
end
end
