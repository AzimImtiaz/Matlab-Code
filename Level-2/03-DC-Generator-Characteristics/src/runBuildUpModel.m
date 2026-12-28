function r = runBuildUpModel(file)
%RUNBUILDUPMODEL  Simulate the .slx; returns t [s] and V [V].
[~, name] = fileparts(file);
load_system(file);
closer = onCleanup(@() close_system(name, 0));
out = sim(name);
r.t = out.V.Time;
r.V = squeeze(out.V.Data);
end
