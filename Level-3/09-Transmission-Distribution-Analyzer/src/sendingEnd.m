function r = sendingEnd(M, V, P, pf)
%SENDINGEND  Line performance for a given load at the receiving end.
%   V line voltage in V, P three-phase power in W, PF negative for leading.
%   r.Vs line voltage, r.regulation and r.efficiency in percent, r.loss in W.
arguments
    M (2,2) double
    V (1,1) double {mustBePositive}
    P (1,1) double {mustBeNonnegative}
    pf (1,1) double
end
if pf == 0 || abs(pf) > 1, error('sendingEnd:pf', 'The power factor must lie in -1...1 and not be 0.'); end
Vr = V/sqrt(3);  Ir = P/(3*Vr*abs(pf))*exp(-1i*sign(pf)*acos(abs(pf)));
s = M*[Vr; Ir];
r.Vr = V;  r.Ir = Ir;  r.Vs = sqrt(3)*abs(s(1));  r.Is = s(2);  r.delta = angle(s(1));
S = 3*s(1)*conj(s(2));  r.Ps = real(S);  r.Qs = imag(S);
r.regulation = 100*(r.Vs/abs(M(1,1)) - V)/V;
r.loss = r.Ps - P;  r.efficiency = 100*P/r.Ps;
end
