function p = performance(s, r, load_, pf)
%PERFORMANCE  Efficiency and regulation at a load fraction and lagging pf.
p.eff = load_*s.S*pf./(load_*s.S*pf + r.P0 + load_.^2*r.Pk);
I = load_*exp(-1i*acos(pf));
p.regulation = abs(1 + I*(r.rPu + 1i*r.xPu)) - 1;
end
