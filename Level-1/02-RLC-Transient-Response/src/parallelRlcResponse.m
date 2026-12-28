function [iL, v, p] = parallelRlcResponse(R, L, C, Is, i0, v0, t)
%PARALLELRLCRESPONSE Inductor current and node voltage of a parallel RLC circuit.
%   KCL: L*C*iL'' + (L/R)*iL' + iL = Is, with iL(0) = i0 and iL'(0) = v0/L.
p = rlcParameters(R, L, C, 'parallel');
[iL, diL] = secondOrderResponse(p.alpha, p.omega0, Is, i0, v0/L, t);
v = L * diL;
end
