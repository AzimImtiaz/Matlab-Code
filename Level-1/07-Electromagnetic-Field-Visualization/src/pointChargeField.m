function [Ex, Ey, Ez, V] = pointChargeField(q, position, X, Y, Z)
%POINTCHARGEFIELD Electric field and potential of point charges in vacuum.
%   Q is a vector of charges (C) and POSITION is N-by-3 (m). X, Y and Z are
%   equal-size arrays of observation points. By superposition:
%       E = sum k*q*r_vec/r^3   (V/m),   V = sum k*q/r   (V)
%   Points exactly on a charge return NaN because the field is undefined.
arguments
    q (:,1) double {mustBeNonempty, mustBeFinite}
    position (:,3) double {mustBeFinite}
    X double
    Y double
    Z double
end
if numel(q) ~= size(position, 1)
    error('EmField:sizeMismatch', 'Give one [x y z] position per charge.');
end
if ~isequal(size(X), size(Y), size(Z))
    error('EmField:sizeMismatch', 'X, Y and Z must have the same size.');
end
eps0 = 8.8541878128e-12;                 % vacuum permittivity (F/m)
k = 1 / (4*pi*eps0);
Ex = zeros(size(X)); Ey = Ex; Ez = Ex; V = Ex;
for n = 1:numel(q)
    dx = X - position(n,1);
    dy = Y - position(n,2);
    dz = Z - position(n,3);
    r = sqrt(dx.^2 + dy.^2 + dz.^2);
    r(r == 0) = NaN;
    Ex = Ex + k*q(n)*dx ./ r.^3;
    Ey = Ey + k*q(n)*dy ./ r.^3;
    Ez = Ez + k*q(n)*dz ./ r.^3;
    V  = V  + k*q(n) ./ r;
end
end
