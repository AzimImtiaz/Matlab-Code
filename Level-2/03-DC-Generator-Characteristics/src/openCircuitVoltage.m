function E = openCircuitVoltage(g, If, n)
%OPENCIRCUITVOLTAGE  Generated voltage at field current If and speed n [rpm].
%   E is proportional to speed at constant flux.
if nargin < 3, n = g.n0; end
E = (n/g.n0).*(g.Er + g.a*If./(g.b + If));
end
