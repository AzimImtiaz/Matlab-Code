function [D, s] = trackSwarm(s, v, i, b)
%TRACKSWARM  Particle swarm search for the global maximum, then P&O.
%   Five duty cycles are tried one after another. Each particle then moves
%   towards its own best and the common best point. When all lie within 0.02,
%   the tracker changes to perturb and observe. A sudden power change of more
%   than 10 % between two samples starts a new search.
P = v*i;
if isempty(s), s = newSearch(b);  D = s.x(1);  return, end
if s.searching
    k = s.k;                                     % result of the particle just tried
    if P > s.Pbest(k), s.Pbest(k) = P;  s.xbest(k) = s.x(k); end
    s.k = k + 1;
    if s.k > numel(s.x)
        [~, g] = max(s.Pbest);  best = s.xbest(g);
        r = rand(s.stream, 2, numel(s.x));
        s.u = 0.4*s.u + 1.2*r(1,:).*(s.xbest - s.x) + 1.6*r(2,:).*(best - s.x);
        s.x = min(max(s.x + s.u, b.range(1)), b.range(2));
        s.k = 1;  s.round = s.round + 1;
        if max(s.x) - min(s.x) < 0.02 || s.round > 12
            s.searching = false;
            s.po = struct('D', best, 'v', 0, 'P', Inf);  s.wait = 2;
            s.D = best;  s.P = NaN;
            D = best;  return
        end
    end
    D = s.x(s.k);
    return
end
if s.wait > 0                                    % let the converter settle at the result
    s.wait = s.wait - 1;  s.po = struct('D', s.D, 'v', v, 'P', P);  s.P = P;  D = s.D;
elseif abs(P - s.P) > 0.1*s.P
    old = s;  s = newSearch(b);  s.stream = old.stream;  D = s.x(1);
else
    s.P = P;
    [D, s.po] = trackPerturb(s.po, v, i, b);
end
end

function s = newSearch(b)
n = 5;
s = struct('searching', true, 'k', 1, 'round', 1, 'u', zeros(1, n), 'wait', 0, 'D', NaN, 'P', NaN, ...
    'x', linspace(0.15, 0.85, n), 'Pbest', -inf(1, n), 'xbest', zeros(1, n), 'po', []);
s.stream = RandStream('twister', 'Seed', 1);     % repeatable results
end
