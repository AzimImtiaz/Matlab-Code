function [x, r, all] = optimiseDesign(s, goal)
%OPTIMISEDESIGN  Best buildable design for the goal 'price' or 'lifetime'.
%   Complete search over sizes that a workshop can make, so the result is the
%   best of its grid and does not depend on a starting point. The current
%   densities and the window height are refined afterwards.
%   all: price, lifetime cost and ok flag of the designs of the first search.
d = (0.09:0.005:0.22);  N2 = 24:2:160;
[D, N] = ndgrid(d, N2);
B = s.V2./N./(4.44*s.f*s.kCore*D.^2);
use = B <= s.Bmax & B >= 0.8;                   % skip hopeless pairs early
J = (0.8:0.2:4)*1e6;  H = 0.12:0.02:0.60;
[k, i1, i2, h] = ndgrid(find(use), 1:numel(J), 1:numel(J), 1:numel(H));
g = struct('d', D(k(:)), 'N2', N(k(:)), 'J1', J(i1(:)).', 'J2', J(i2(:)).', 'Hw', H(h(:)).');
[x, r] = best(s, g, goal);
if nargout > 2, all = evaluateDesign(s, g); all = struct('price', all.price, 'lifetime', all.lifetime, 'ok', all.ok); end
step = [0.1e6 0.05e6 0.02e6];  dh = [0.01 0.005 0.005];
for n = 1:3
    last = inf;
    while r.(goal) < last                       % move the small grid until it stays
        last = r.(goal);
        [a, b, c, e, m] = ndgrid(x.d + (-1:1)*0.005, x.N2 + (-2:2:2), ...
            x.J1 + (-3:3)*step(n), x.J2 + (-3:3)*step(n), x.Hw + (-3:3)*dh(n));
        [x, r] = best(s, struct('d', a(:), 'N2', b(:), 'J1', c(:), 'J2', e(:), 'Hw', m(:)), goal);
    end
end
end

function [x, r] = best(s, g, goal)
q = evaluateDesign(s, g);
v = q.(goal);  v(~q.ok) = inf;
[low, k] = min(v);
if isinf(low), error('optimiseDesign:none', 'No design meets the specification.'); end
for f = fieldnames(g).', x.(f{1}) = g.(f{1})(k); end
r = evaluateDesign(s, x);
end
