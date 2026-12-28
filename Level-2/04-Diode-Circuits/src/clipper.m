function vo = clipper(p, vi)
%CLIPPER  Series resistor with two biased shunt diodes.
%   One diode conducts above +high + Vd, the other below -low - Vd. They never
%   conduct together, so their effects add.
c = p.clip;
up   = diodeCurrent(p,  vi - c.high, c.R, 1);
down = diodeCurrent(p, -vi - c.low,  c.R, 1);
vo = vi - c.R*(up - down);
end
