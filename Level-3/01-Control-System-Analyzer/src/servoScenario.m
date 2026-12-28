function s = servoScenario(name)
%SERVOSCENARIO  Reference, load torque and plant changes for one test run.
%   'nominal'  1 rad step at t = 0, then 0.1 N m load at 0.6 s
%   'small'    0.05 rad step without load: the voltage limit is never reached
%   'inertia'  nominal run with three times the inertia
%   'ripple'   nominal run with a 5 Hz torque ripple instead of the constant load
%   'encoder'  nominal run measured with the real encoder resolution
s = struct('ref', @(t) ones(size(t)), 'load', @(t) 0.1*(t >= 0.6), ...
    'tLoad', 0.6, 'tEnd', 1.2, 'dt', 1e-4, 'quantum', 0, 'Jscale', 1);
switch name
    case 'nominal'
    case 'small',   s.ref = @(t) 0.05*ones(size(t));  s.load = @(t) zeros(size(t));
    case 'inertia', s.Jscale = 3;
    case 'ripple',  s.load = @(t) 0.05*sin(2*pi*5*(t - 0.6)).*(t >= 0.6);
    case 'encoder', s.quantum = servoParameters().quantum;
    otherwise, error('servoScenario:name', 'Unknown scenario "%s".', name);
end
end
