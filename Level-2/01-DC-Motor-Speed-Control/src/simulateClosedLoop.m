function r = simulateClosedLoop(p, c, s)
%SIMULATECLOSEDLOOP  Cascaded PI speed control of the motor with ode45.
%   States: ia, w, current-PI integrator [V], speed-PI integrator [A].
opt = odeset('RelTol', 1e-7, 'AbsTol', 1e-8, 'MaxStep', 5e-4);
edges = unique([0 s.tRef1 s.tRef2 s.tLoad s.tEnd]);
x = zeros(4, 1);
r = struct('t', [], 'ia', [], 'w', [], 'wref', [], 'iref', [], 'V', [], 'Tload', []);
for k = 1:numel(edges) - 1
    tm    = mean(edges(k:k+1));                  % inputs are constant here
    wref  = s.wRef1*(tm > s.tRef1) + (s.wRef2 - s.wRef1)*(tm > s.tRef2);
    Tload = s.Tload*(tm > s.tLoad);
    [t, y] = ode45(@(t, x) loop(x, wref, Tload), edges(k:k+1), x, opt);
    x = y(end,:).';
    [~, iref, V] = arrayfun(@(j) loop(y(j,:).', wref, Tload), (1:numel(t)).', ...
                            'UniformOutput', false);
    one = ones(size(t));
    r.t     = [r.t;     t];
    r.ia    = [r.ia;    y(:,1)];
    r.w     = [r.w;     y(:,2)];
    r.wref  = [r.wref;  wref*one];
    r.iref  = [r.iref;  cell2mat(iref)];
    r.V     = [r.V;     cell2mat(V)];
    r.Tload = [r.Tload; Tload*one];
end

    function [dx, iref, V] = loop(x, wref, Tload)
        ew   = wref - x(2);
        iraw = c.Kpw*(c.b*wref - x(2)) + x(4);
        iref = min(max(iraw, -c.Imax), c.Imax);
        ei   = iref - x(1);
        vraw = c.Kpi*ei + x(3) + p.K*x(2);       % PI + back-EMF feedforward
        V    = min(max(vraw, -c.Vdc), c.Vdc);
        dx = [motorDerivatives(p, x(1:2), V, 0, Tload)
              c.Kii*ei + c.Kai*(V - vraw)
              c.Kiw*ew + c.Kaw*(iref - iraw)];
    end
end
