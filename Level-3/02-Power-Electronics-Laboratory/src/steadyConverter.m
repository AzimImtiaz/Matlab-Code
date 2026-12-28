function r = steadyConverter(m, D)
%STEADYCONVERTER  Exact periodic steady state of a converter at duty cycle D.
%   Each interval is solved with the matrix exponential, so there is no time
%   step error. In continuous mode the state after one period is
%   x(T) = P x(0) + q, and x(0) = x(T) gives x(0) = (I - P)\q.
%   If the diode current would reverse, the mode is discontinuous. The diode
%   then stops at time t2, which is found together with the steady state.
arguments
    m (1,1) struct
    D (1,1) double {mustBeGreaterThan(D, 0), mustBeLessThan(D, 1)}
end
s = m.spec;  T = 1/s.fsw;  u = [s.Vin; s.Vd];
n = size(m.A{1}, 1);
[x0, x1] = periodic(m, u, [D*T, (1-D)*T, 0]);
t2 = (1 - D)*T;  mode = 'CCM';
if m.iD*x0 < 0                                   % diode current negative before turn-on
    if n > 2
        error('steadyConverter:dcm', 'Discontinuous mode of the %s converter is not modelled.', m.name);
    end
    mode = 'DCM';
    t2 = fzero(@(t) currentAfter(m, u, D*T, t, T), [1e-6*T, (1-D)*T], optimset('TolX', 1e-9*T));
    [x0, x1] = periodic(m, u, [D*T, t2, (1-D)*T - t2]);
end
% Waveforms: 400 points in each interval that exists
spans = [D*T, t2, (1-D)*T - t2];  spans(spans < 1e-6*T) = 0;
start = {x0, x1, []};
r = struct('name', m.name, 'D', D, 'mode', mode, 't', [], 'x', [], 'state', []);
t0 = 0;  x = x0;
for k = 1:3
    if spans(k) == 0, continue, end
    tau = linspace(0, spans(k), 401);
    E = step(m.A{k}, m.B{k}, tau(2));
    if ~isempty(start{k}), x = start{k}; end
    if k == 3, x(1) = 0; end
    X = zeros(n, 401);  X(:, 1) = x;
    for j = 2:401, X(:, j) = E(1:n, 1:n)*X(:, j-1) + E(1:n, n+1:end)*u; end
    r.t = [r.t, t0 + tau];  r.x = [r.x, X];  r.state = [r.state, k*ones(1, 401)];
    t0 = t0 + spans(k);  x = X(:, end);
end
r = measure(r, m, T, u);
end

function [x0, x1] = periodic(m, u, spans)
n = size(m.A{1}, 1);
P = eye(n);  q = zeros(n, 1);
for k = 1:3
    if spans(k) <= 0, continue, end
    E = step(m.A{k}, m.B{k}, spans(k));
    if k == 3, E(1, :) = 0; end                  % the current stays at zero
    P = E(1:n, 1:n)*P;
    q = E(1:n, 1:n)*q + E(1:n, n+1:end)*u;
    if k == 1, P1 = P;  q1 = q; end
end
x0 = (eye(n) - P)\q;
x1 = P1*x0 + q1;
end

function i = currentAfter(m, u, ton, t2, T)      % inductor current when the diode stops
[~, x1] = periodic(m, u, [ton, t2, T - ton - t2]);
E = step(m.A{2}, m.B{2}, t2);
x = E(1:2, 1:2)*x1 + E(1:2, 3:4)*u;
i = x(1);
end

function E = step(A, B, h)                       % [exp(Ah)  integral(exp(At)B)]
n = size(A, 1);  k = size(B, 2);
E = expm([A B; zeros(k, n + k)]*h);
E = E(1:n, :);
end

function r = measure(r, m, T, u)
mean_ = @(y) trapz(r.t, y)/T;
s = m.spec;
r.vo = m.vo*r.x;
r.Vo = mean_(r.vo);
r.rippleV = max(r.vo) - min(r.vo);
r.iL = r.x(1, :);
r.IL = mean_(r.iL);
r.rippleI = max(r.iL) - min(r.iL);
on = r.state == 1;  di = r.state == 2;
iin = zeros(size(r.t));
for k = 1:numel(m.iIn), iin(r.state == k) = m.iIn{k}*r.x(:, r.state == k); end
r.iSwitch = (m.iS*r.x).*on;  r.iDiode = (m.iD*r.x).*di;
nL = size(r.x, 1)/2;
r.Pin = u(1)*mean_(iin);
r.Pout = mean_(r.vo.^2)/s.R;
r.loss = struct('inductor', s.rL*mean_(sum(r.x(1:nL, :).^2, 1)), ...
    'switchOn', s.Ron*mean_(r.iSwitch.^2), ...
    'diode', s.Vd*mean_(r.iDiode) + s.rd*mean_(r.iDiode.^2));
% Switching loss: linear overlap of voltage and current, added afterwards
first = find(on, 1);  last = find(on, 1, 'last');
Voff = blockingVoltage(m, r);
r.loss.switching = Voff*s.fsw*(s.tr*r.iSwitch(first) + s.tf*r.iSwitch(last))/2;
r.effConduction = r.Pout/r.Pin;
r.eff = r.Pout/(r.Pin + r.loss.switching);
end

function V = blockingVoltage(m, r)               % switch voltage while the diode conducts
switch m.name
    case 'buck',       V = m.spec.Vin + m.spec.Vd;
    case 'boost',      V = r.Vo + m.spec.Vd;
    otherwise,         V = m.spec.Vin + r.Vo + m.spec.Vd;
end
end
