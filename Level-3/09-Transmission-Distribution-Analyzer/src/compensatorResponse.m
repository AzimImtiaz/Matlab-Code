function r = compensatorResponse(kind, E, X, options)
%COMPENSATORRESPONSE  Steady state of an SVC or STATCOM at a weak bus (per unit).
%   E open-circuit voltages of the system, X its reactance. The device controls
%   V = reference + slope*I with I > 0 inductive. At its limit the SVC is a
%   constant susceptance, the STATCOM a constant current.
arguments
    kind (1,:) char {mustBeMember(kind, {'none', 'svc', 'statcom'})}
    E double {mustBePositive}
    X (1,1) double {mustBePositive}
    options.reference (1,1) double = 1
    options.slope (1,1) double {mustBeNonnegative} = 0.03
    options.capacitive (1,1) double {mustBePositive} = 0.5
    options.inductive (1,1) double {mustBePositive} = 0.3
end
I = (E - options.reference)/(X + options.slope);                              % V = E - X I = reference + slope I
V = E - X*I;
switch kind
    case 'none', I = zeros(size(E));  V = E;
    case 'svc'
        low = I < -options.capacitive*V;  high = I > options.inductive*V;     % B = I/V at its limit
        V(low) = E(low)/(1 - X*options.capacitive);  I(low) = -options.capacitive*V(low);
        V(high) = E(high)/(1 + X*options.inductive);  I(high) = options.inductive*V(high);
    case 'statcom'
        I = min(max(I, -options.capacitive), options.inductive);  V = E - X*I;
end
r.V = V;  r.I = I;  r.Q = 0 - V.*I;                 % Q > 0: reactive power supplied to the bus
end
