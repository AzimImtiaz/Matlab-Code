function r = resonance(R, L, C, topology)
%RESONANCE Resonant frequency, quality factor and half-power bandwidth.
%   Series:   Q = w0*L/R,   BW = R/(2*pi*L)
%   Parallel: Q = R/(w0*L), BW = 1/(2*pi*R*C)
%   F1 and F2 are the exact half-power frequencies. They satisfy
%   f2 - f1 = BW and sqrt(f1*f2) = f0.
arguments
    R (1,1) double {mustBePositive, mustBeFinite}
    L (1,1) double {mustBePositive, mustBeFinite}
    C (1,1) double {mustBePositive, mustBeFinite}
    topology (1,:) char {mustBeMember(topology, {'series','parallel'})}
end
w0 = 1 / sqrt(L*C);
if strcmp(topology, 'series')
    r.Q = w0*L/R;
else
    r.Q = R/(w0*L);
end
r.f0 = w0 / (2*pi);
r.BW = r.f0 / r.Q;
r.f1 = -r.BW/2 + sqrt((r.BW/2)^2 + r.f0^2);
r.f2 =  r.BW/2 + sqrt((r.BW/2)^2 + r.f0^2);
end
