function [D, s] = trackPerturb(s, v, i, b)
%TRACKPERTURB  Perturb and observe: keep moving while the power rises.
%   A boost converter raises the PV voltage when the duty cycle falls.
%   At open circuit power and voltage do not change, and the decision would
%   depend on rounding errors. The duty cycle is therefore raised until
%   current flows.
P = v*i;
if isempty(s), s = struct('D', b.D0, 'v', Inf, 'P', 0); end
rising = (P - s.P)*(v - s.v) > 0 && i > b.iMin;  % dP/dV > 0: left of the maximum
D = s.D + b.dD*(1 - 2*rising);
D = min(max(D, b.range(1)), b.range(2));
s = struct('D', D, 'v', v, 'P', P);
end
