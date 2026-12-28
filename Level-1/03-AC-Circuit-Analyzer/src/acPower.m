function p = acPower(V, I)
%ACPOWER Complex power from RMS phasors: S = V*conj(I) = P + jQ.
%   Fields: S, P (W), Q (var), apparent (VA), pf, direction.
%   Q > 0 (inductive load) means the current lags the voltage.
arguments
    V (1,1) double {mustBeFinite}
    I (1,1) double {mustBeFinite}
end
p.S = V * conj(I);
p.P = real(p.S);
p.Q = imag(p.S);
p.apparent = abs(p.S);
if p.apparent == 0
    error('AcAnalyzer:zeroPower', 'Power factor is undefined when V or I is zero.');
end
p.pf = p.P / p.apparent;
if abs(p.Q) < 1e-9 * p.apparent
    p.direction = 'unity';
elseif p.Q > 0
    p.direction = 'lagging';
else
    p.direction = 'leading';
end
end
