function r = zenerRegulator(p, Vin, R, RL)
%ZENERREGULATOR  Shunt regulator with series resistor R and load RL.
%   The Zener is an open circuit below Vz0 and Vz0 + rz*Iz above it.
%   Inputs may be arrays of compatible size; RL may be Inf.
G = 1/R + 1./RL;
v = (Vin/R)./G;                                 % Zener not conducting
on = v > p.Vz0;
vOn = (Vin/R + p.Vz0/p.rz)./(G + 1/p.rz);
r.vo = v.*~on + vOn.*on;
r.iz = (r.vo - p.Vz0)/p.rz.*on;
r.pz = r.vo.*r.iz;
r.iin = (Vin - r.vo)/R;
end
