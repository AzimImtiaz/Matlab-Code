function r = rectifier(p, type, vs)
%RECTIFIER  Unfiltered rectifier with resistive load.
%   type 'half' or 'bridge'. vs is the secondary voltage [V] sampled
%   uniformly over whole cycles, without repeating the end point.
switch type
    case 'half',   i = diodeCurrent(p, vs, p.Rs + p.RL, 1);
    case 'bridge', i = diodeCurrent(p, abs(vs), p.Rs + p.RL, 2);
    otherwise, error('rectifier:type', 'Unknown rectifier "%s".', type);
end
r.v = i*p.RL;
r.dc  = mean(r.v);
r.rms = sqrt(mean(r.v.^2));
r.ripple = sqrt(r.rms^2 - r.dc^2)/r.dc;         % ripple factor
r.eff = (r.dc^2/p.RL)/mean(abs(vs).*abs(i));    % DC output / AC input power
end
