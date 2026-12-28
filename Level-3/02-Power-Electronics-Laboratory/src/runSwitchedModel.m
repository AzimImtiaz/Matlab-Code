function r = runSwitchedModel(file)
%RUNSWITCHEDMODEL  Simulate the Simscape converter; returns t, iL and vo.
[~, name] = fileparts(file);
load_system(file);
closer = onCleanup(@() close_system(name, 0));
w = warning('off', 'all');  restore = onCleanup(@() warning(w));
out = sim(name);
r = struct('t', out.vo.Time.', 'vo', squeeze(out.vo.Data).', 'iL', squeeze(out.iL.Data).');
end
