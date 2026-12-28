function p = irradianceProfile(name)
%IRRADIANCEPROFILE  Environmental conditions as functions of time.
%   p.G(t) gives one irradiance per module [W/m^2], p.T(t) the cell
%   temperature [K]. p.events lists the times of sudden changes.
u = ones(1, 4);
p = struct('name', name, 'T', @(t) 298.15, 'tEnd', 3, 'events', 0);
switch name
    case 'steps',       p.G = @(t) u*(1000 - 600*(t >= 1) + 400*(t >= 2));  p.events = [0 1 2];
    case 'ramp',        p.G = @(t) u*interp1([0 0.6 2.6 4], [300 300 1000 1000], t);  p.tEnd = 3.6;
    case 'temperature', p.G = @(t) 1000*u;
                        p.T = @(t) 298.15 + interp1([0 0.6 3.6 9], [0 0 30 30], t);  p.tEnd = 4.2;
    case 'shading',     dark = [1000 1000 500 200];
                        p.G = @(t) 1000*u*(t < 1.5) + dark*(t >= 1.5);  p.events = [0 1.5];  p.tEnd = 4.5;
    otherwise, error('irradianceProfile:name', 'Unknown profile "%s".', name);
end
end
