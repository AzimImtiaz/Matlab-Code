function [Bx, By] = longWireField(I, X, Y)
%LONGWIREFIELD Magnetic field of an infinitely long wire along the z-axis.
%   Ampere's law gives |B| = mu0*I/(2*pi*r). For current in +z the field
%   circles anticlockwise (right-hand rule). Points on the wire return NaN.
arguments
    I (1,1) double {mustBeFinite}
    X double
    Y double
end
if ~isequal(size(X), size(Y))
    error('EmField:sizeMismatch', 'X and Y must have the same size.');
end
mu0 = 4e-7*pi;
r2 = X.^2 + Y.^2;
r2(r2 == 0) = NaN;
Bx = -mu0*I/(2*pi) * Y ./ r2;
By =  mu0*I/(2*pi) * X ./ r2;
end
