function Bz = solenoidAxisField(I, radius, len, turns, z)
%SOLENOIDAXISFIELD On-axis field of a finite solenoid (current-sheet model).
%   Integrating the field of a circular loop along the coil gives
%   Bz = mu0*n*I/2 * [(z+l/2)/sqrt((z+l/2)^2+a^2) - (z-l/2)/sqrt((z-l/2)^2+a^2)]
%   with n = turns/len. For a very long coil this tends to mu0*n*I.
arguments
    I (1,1) double {mustBeFinite}
    radius (1,1) double {mustBePositive}
    len (1,1) double {mustBePositive}
    turns (1,1) double {mustBePositive}
    z double {mustBeFinite}
end
mu0 = 4e-7*pi;
near = z + len/2;
far = z - len/2;
Bz = mu0*(turns/len)*I/2 * (near./sqrt(near.^2 + radius^2) - far./sqrt(far.^2 + radius^2));
end
