function r = motorPoint(m, P, E)
%MOTORPOINT  Steady state of a round-rotor machine at input power P and excitation E.
%   Armature resistance is neglected. r.Q > 0 means that it absorbs reactive
%   power (lagging). Operating points beyond the stability limit are NaN.
x = P*m.Xs./(3*m.V*E);
x(x > 1) = NaN;
r.delta = asin(x);                              % E lags V by delta [rad]
r.I = (m.V - E.*exp(-1i*r.delta))/(1i*m.Xs);    % phase current, V at 0 deg
S = 3*m.V*conj(r.I);
r.Q  = imag(S);
r.pf = real(S)./abs(S);
end
