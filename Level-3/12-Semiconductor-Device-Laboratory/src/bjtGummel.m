function b = bjtGummel(p)
%BJTGUMMEL  Gains and saturation current of an npn transistor from its layers.
%   P with NE, NB, NC (m^-3), WE, WB (m), area (m^2), tau (s, base) and dEg (eV):
%   emitter band gap minus base band gap, 0 for a normal transistor, > 0 for an
%   HBT. Silicon mobilities at 300 K; band-gap narrowing is not included.
arguments
    p (1,1) struct
end
if any([p.NE p.NB p.NC p.WE p.WB p.area p.tau] <= 0), error('bjtGummel:value', 'Dopings, widths, area and lifetime must be positive.'); end
c = constants();  Vt = c.k*300/c.q;  ni2 = material('Si').ni(300)^2;
Dn = mobility('n', p.NB)*Vt;  DpE = mobility('p', p.NE)*Vt;  DpC = mobility('p', p.NC)*Vt;  Ln = sqrt(Dn*p.tau);
In = c.q*p.area*Dn*ni2/(p.NB*p.WB);               % electrons through the base
Ip = c.q*p.area*DpE*ni2*exp(-p.dEg/Vt)/(p.NE*p.WE);                           % holes into the emitter
Ir = c.q*p.area*DpC*ni2/(p.NC*10*p.WE);           % holes into the collector (reverse operation)
b.Is = In;  b.efficiency = In/(In + Ip);  b.transport = 1/cosh(p.WB/Ln);
b.alphaF = b.efficiency*b.transport;  b.betaF = b.alphaF/(1 - b.alphaF);
b.alphaR = In/(In + Ir)*b.transport;  b.betaR = b.alphaR/(1 - b.alphaR);
b.Vt = Vt;  Vbc = Vt*log(p.NB*p.NC/ni2);  e = material('Si').er*c.e0;
xb = sqrt(2*e*Vbc/c.q*p.NC/(p.NB*(p.NB + p.NC)));  b.VA = 2*Vbc*p.WB/xb;       % -WB/(dWB/dVCB) at VCB = 0
end
