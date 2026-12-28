function g = makeGrid(xRange, yRange, h)
%MAKEGRID  Uniform square grid with everything a problem needs.
%   Rows are y, columns are x. Edit the fields before calling solvePotential:
%     fixed, V   nodes with known potential and their values [V]
%     er         relative permittivity of each CELL
%     rho        charge density at each node                 [C/m^3]
%   Outer edges that are not fixed are insulating (no normal flux).
nx = round(diff(xRange)/h);
ny = round(diff(yRange)/h);
g.h = h;
g.x = xRange(1) + (0:nx)*h;
g.y = yRange(1) + (0:ny)*h;
[g.X, g.Y] = meshgrid(g.x, g.y);
[g.Xc, g.Yc] = meshgrid(g.x(1:end-1) + h/2, g.y(1:end-1) + h/2);
g.fixed = false(ny + 1, nx + 1);
g.V   = zeros(ny + 1, nx + 1);
g.rho = zeros(ny + 1, nx + 1);
g.er  = ones(ny, nx);
g.e0  = 8.8541878128e-12;                       % [F/m]
end
