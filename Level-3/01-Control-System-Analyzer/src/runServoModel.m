function r = runServoModel(file, t)
%RUNSERVOMODEL  Simulate the .slx and return its signals at the times t.
[~, name] = fileparts(file);
load_system(file);
closer = onCleanup(@() close_system(name, 0));
out = sim(name);
r.t = t;
for f = {'theta', 'i', 'u'}
    ts = out.(f{1});
    if ts.Time(end) < t(end) - 1e-9
        error('runServoModel:coverage', 'The log of %s ends too early.', f{1});
    end
    [x, k] = unique(ts.Time);
    v = squeeze(ts.Data);
    r.(f{1}) = interp1(x, v(k), t);
end
end
