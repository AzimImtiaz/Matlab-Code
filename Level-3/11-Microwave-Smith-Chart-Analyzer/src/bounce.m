function r = bounce(Vg, Rg, Z0, RL, T, t, z)
%BOUNCE  Step response of a lossless line by summing the reflections.
%   T one-way delay in s, times T, positions Z (0 source ... 1 load). r.V has
%   one row per position; r.waves lists [start time, amplitude, direction].
gs = (Rg - Z0)/(Rg + Z0);  gl = (RL - Z0)/(RL + Z0);  if isinf(RL), gl = 1; end
a = Vg*Z0/(Rg + Z0);  n = ceil(max(t)/T) + 1;  r.V = zeros(numel(z), numel(t));  r.waves = zeros(n, 3);
for k = 0:n-1
    forward = mod(k, 2) == 0;  r.waves(k+1,:) = [k*T, a, 2*forward - 1];
    for m = 1:numel(z)
        if forward, delay = z(m); else, delay = 1 - z(m); end
        r.V(m,:) = r.V(m,:) + a*(t >= (k + delay)*T);
    end
    if forward, a = a*gl; else, a = a*gs; end
end
end
