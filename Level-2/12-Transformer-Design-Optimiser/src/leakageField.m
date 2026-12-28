function r = leakageField(s, b, Hw, Hc, h)
%LEAKAGEFIELD  Field between the windings, solved with Project 07.
%   b = [bL bH] winding thickness [m]. The magnetic vector potential obeys
%   div((1/mu0)*grad(A)) = -J, the same equation as the electric potential,
%   so the electrostatic solver is used with e0 -> 1/mu0 and rho -> J.
%   The region is half a window, with the core taken as its circle. Core and yokes have infinite permeability
%   and the middle of the window is a line of symmetry: no edge is fixed, and
%   one node sets the zero level. Ampere-turns are 1 A per winding.
%   r.L inductance per metre of turn for one turn, r.simple by the formula
%   without and r.rogowski with the Rogowski factor [H/m].
edges = cumsum([s.cCore, b(1), s.cDuct, b(2), s.cLimb/2]);
g = makeGrid([0 edges(5)], [0 Hw], h);
g.e0 = 1/(4e-7*pi);
tall = abs(g.Yc - Hw/2) < Hc/2;
low  = tall & g.Xc > edges(1) & g.Xc < edges(2);
high = tall & g.Xc > edges(3) & g.Xc < edges(4);
J = low/(nnz(low)*h^2) - high/(nnz(high)*h^2);  % 1 A each, opposite
g.rho = conv2(J, ones(2)/4);
g.fixed(1) = true;
f = solvePotential(g);
r.L = 2*f.W;                                    % W = L*I^2/2 with I = 1 A
t = s.cDuct + sum(b);
r.simple = 4e-7*pi/Hc*(s.cDuct + sum(b)/3);
r.rogowski = r.simple*(1 - t/(pi*Hc)*(1 - exp(-pi*Hc/t)));
r.A = f.V;  r.x = g.x;  r.y = g.y;  r.edges = edges;
end
