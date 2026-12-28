function Z = mutualImpedance(d)
%MUTUALIMPEDANCE  Two parallel half-wave dipoles side by side, D wavelengths apart.
%   The logarithms of the three cosine integrals cancel: (q + 1/2)(q - 1/2) = d^2.
arguments
    d double {mustBePositive}
end
q = hypot(d, 0.5);  [S0, C0] = sinCosIntegral(2*pi*d);
[S1, C1] = sinCosIntegral(2*pi*(q + 0.5));  [S2, C2] = sinCosIntegral(2*pi*(q - 0.5));
Z = 376.730313668/(4*pi)*((-2*C0 + C1 + C2) - 1i*(2*S0 - S1 - S2));
end
