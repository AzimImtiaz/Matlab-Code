function r = wireLoss(L, a, f, sigma)
%WIRELOSS  Efficiency of a dipole with ohmic loss.
%   L, A in wavelengths, F in Hz, SIGMA in S/m (copper 5.8e7). Skin effect with
%   the same sinusoidal current as DIPOLEFIELD. r.R loss resistance at the
%   current maximum, r.efficiency = Rr/(Rr + R).
arguments
    L double {mustBePositive}
    a (1,1) double {mustBePositive}
    f (1,1) double {mustBePositive}
    sigma (1,1) double {mustBePositive} = 5.8e7
end
Rs = sqrt(pi*f*4e-7*pi/sigma);                    % surface resistance
r.R = Rs/(2*pi*a)*(L/2 - sin(2*pi*L)/(4*pi));
Rr = dipoleImpedance(L, a).Rm;  r.efficiency = Rr./(Rr + r.R);
end
