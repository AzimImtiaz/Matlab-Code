function g = coaxialGrid(a, b, h, V0, er)
%COAXIALGRID  One quarter of a coaxial cable, inner radius a, outer b.
%   The two cut edges are symmetry lines, so they stay insulating.
g = makeGrid([0 b], [0 b], h);
r = hypot(g.X, g.Y);
inner = r <= a*(1 + 1e-9);
g.fixed = inner | r >= b*(1 - 1e-9);
g.V(inner) = V0;
g.er(:) = er;
end
