function g = plateCapacitorGrid(w, d, er, margin, h)
%PLATECAPACITORGRID  Right half of two parallel plates at +/- 0.5 V.
%   Plate width w, gap d, dielectric er only between the plates. The outer
%   box is grounded and lies margin away from the plates.
g = makeGrid([0 w/2 + margin], [-d/2 - margin, d/2 + margin], h);
tol = h/10;
under = g.X <= w/2 + tol;
top = under & abs(g.Y - d/2) < tol;
bottom = under & abs(g.Y + d/2) < tol;
edge = g.X > g.x(end) - tol | abs(g.Y) > g.y(end) - tol;
g.fixed = top | bottom | edge;
g.V(top) = 0.5;
g.V(bottom) = -0.5;
g.er(g.Xc < w/2 & abs(g.Yc) < d/2) = er;
end
