function r = simulateClamper(p, tEnd)
%SIMULATECLAMPER  Series capacitor and shunt diode (anode at ground).
%   State: capacitor voltage. The diode sees the Thevenin equivalent of the
%   source, its resistance and the load.
c = p.clamp;
vi = @(t) c.Vm*sin(2*pi*p.f*t);
Rth = c.Rs*c.RL/(c.Rs + c.RL);
    function vo = output(t, vc)
        Vth = (vi(t) - vc)*c.RL/(c.Rs + c.RL);
        vo = Vth + Rth*diodeCurrent(p, -Vth, Rth, 1);
    end
f = @(t, vc) (vi(t) - vc - output(t, vc))/(c.Rs*c.C);
opt = odeset('RelTol', 1e-7, 'AbsTol', 1e-8, 'MaxStep', 5e-5);
[r.t, r.vc] = ode23t(f, [0 tEnd], 0, opt);
r.vi = vi(r.t);
r.vo = output(r.t, r.vc);
end
