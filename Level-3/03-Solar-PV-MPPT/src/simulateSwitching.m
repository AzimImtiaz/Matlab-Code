function r = simulateSwitching(m, b, G, T, D, tEnd)
%SIMULATESWITCHING  The same converter with its individual PWM switching instants.
%   Used to check the averaged model and to find the ripple. The PWM signal is
%   the comparison of D with a sawtooth carrier.
c = stringCurve(m, G*ones(1, b.modules), T);
n = 100;  h = 1/b.fsw/n;  steps = round(tEnd/h);
r = struct('t', (0:steps-1)*h, 'v', zeros(1, steps), 'iL', zeros(1, steps), 'gate', false(1, steps));
v = b.Vbus*(1 - D);  iL = interp1(c.V, c.I, min(v, c.Voc));
for k = 1:steps
    carrier = (mod(k - 1, n) + 0.5)/n;
    on = D > carrier;
    r.v(k) = v;  r.iL(k) = iL;  r.gate(k) = on;
    if on, back = b.Ron*iL; else, back = b.Vbus + b.Vd; end
    i = current(c, v);                           % midpoint method
    vm = v + h/2*(i - iL)/b.C;  im = iL + h/2*(v - b.rL*iL - back)/b.L;
    v = v + h*(current(c, vm) - im)/b.C;
    iL = max(iL + h*(vm - b.rL*im - back)/b.L, 0);
end
end

function i = current(c, v)
u = min(max(v/c.dV, 0), numel(c.V) - 1.001);
k = floor(u);
i = c.I(k+1) + (u - k)*(c.I(k+2) - c.I(k+1));
end
