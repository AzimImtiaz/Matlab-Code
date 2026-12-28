function r = runTrackingModel(file)
%RUNTRACKINGMODEL  Simulate the .slx; returns t, P, v and the duty cycle D.
[~, name] = fileparts(file);
load_system(file);
closer = onCleanup(@() close_system(name, 0));
out = sim(name);
r = struct('t', out.P.Time, 'P', squeeze(out.P.Data), 'v', squeeze(out.v.Data), ...
    'tD', out.D.Time, 'D', squeeze(out.D.Data));
end
