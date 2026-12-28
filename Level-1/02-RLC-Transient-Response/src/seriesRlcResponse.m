function [vC, i, p] = seriesRlcResponse(R, L, C, Vs, v0, i0, t)
%SERIESRLCRESPONSE Capacitor voltage and loop current of a series RLC circuit.
%   KVL: L*C*vC'' + R*C*vC' + vC = Vs, with vC(0) = v0 and vC'(0) = i0/C.
%   Use Vs = 0 for the natural response and v0 = i0 = 0 for the step response.
p = rlcParameters(R, L, C, 'series');
[vC, dvC] = secondOrderResponse(p.alpha, p.omega0, Vs, v0, i0/C, t);
i = C * dvC;
end
