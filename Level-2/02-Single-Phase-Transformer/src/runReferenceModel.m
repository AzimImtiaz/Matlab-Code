function r = runReferenceModel(file)
%RUNREFERENCEMODEL  Simulate the .slx; returns t [s], i1 [A], v2 [V].
[~, name] = fileparts(file);
load_system(file);
closeModel = onCleanup(@() close_system(name, 0));
out = sim(name);
r.t  = out.i1.Time;
r.i1 = squeeze(out.i1.Data);
r.v2 = squeeze(out.v2.Data);
end
