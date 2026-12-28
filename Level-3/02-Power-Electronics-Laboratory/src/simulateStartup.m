function r = simulateStartup(m, D, periods, ns)
%SIMULATESTARTUP  Switch-by-switch simulation from zero initial state.
%   Each period is divided into NS equal steps, solved exactly. The diode
%   opens in the step where its current would become negative (then the
%   inductor current is held at zero until the switch closes again).
arguments
    m (1,1) struct
    D (1,1) double
    periods (1,1) double {mustBeInteger, mustBePositive}
    ns (1,1) double {mustBeInteger, mustBePositive} = 100
end
s = m.spec;  h = 1/s.fsw/ns;  u = [s.Vin; s.Vd];
nOn = round(D*ns);
if abs(nOn - D*ns) > 1e-9, error('simulateStartup:duty', 'D*ns must be an integer.'); end
n = size(m.A{1}, 1);
for k = 1:numel(m.A)
    E = expm([m.A{k} m.B{k}; zeros(2, n+2)]*h);
    F{k} = E(1:n, 1:n);  g{k} = E(1:n, n+1:end)*u; %#ok<AGROW>
end
X = zeros(n, periods*ns + 1);
x = zeros(n, 1);  j = 1;
for p = 1:periods
    for q = 1:ns
        k = 1 + (q > nOn);
        if k == 2 && n == 2 && x(1) <= 0, k = 3; end
        x = F{k}*x + g{k};
        if k > 1 && n == 2 && x(1) < 0, x(1) = 0; end
        j = j + 1;  X(:, j) = x;
    end
end
r = struct('t', (0:periods*ns)*h, 'x', X, 'vo', m.vo*X, 'iL', X(1, :));
end
