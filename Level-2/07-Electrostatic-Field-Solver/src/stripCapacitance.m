function C = stripCapacitance(w, d, N)
%STRIPCAPACITANCE  Two parallel strips in open air by the method of moments [F/m].
%   An independent check of the grid solver: only the plates are divided, into
%   N strips of uniform charge, and the space around them is unbounded.
%   The potential of a charged strip is the integral of -ln(r)/(2*pi*e0).
%   The other plate carries the opposite charge at distance d.
e0 = 8.8541878128e-12;
edge = -w/2*cos(pi*(0:N)/N);                    % finer at the plate ends
x = (edge(1:end-1) + edge(2:end))/2;
near = @(u) u.*log(abs(u)) - u;
far  = @(u) u/2.*log(u.^2 + d^2) - u + d*atan(u/d);
u1 = x.' - edge(1:end-1);
u2 = x.' - edge(2:end);
P = ((far(u1) - far(u2)) - (near(u1) - near(u2)))/(2*pi*e0);
charge = P\(0.5*ones(N, 1));                    % plates at +/- 0.5 V
C = diff(edge)*charge;
end
