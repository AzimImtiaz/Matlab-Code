function r = instrumentTransformer(kind, burden, powerFactor)
%INSTRUMENTTRANSFORMER  Ratio and phase error from the equivalent circuit.
%   'ct' 200/5 A or 'pt' 11000/110 V. BURDEN in VA at the rated secondary
%   quantity. r.ratioError in percent, r.phase in minutes (positive: the
%   secondary leads the primary), r.k = secondary/ideal value (complex).
%   Linear core: the errors do not depend on the primary current or voltage.
arguments
    kind (1,:) char {mustBeMember(kind, {'ct', 'pt'})}
    burden (1,:) double {mustBePositive} = 15
    powerFactor (1,1) double {mustBeInRange(powerFactor, 0, 1)} = 0.8
end
u = powerFactor + 1i*sqrt(1 - powerFactor^2);
if strcmp(kind, 'ct')                             % the core takes the excitation current
    Zb = burden/5^2*u;  Zs = 0.15 + 0.05i;  Ym = 0.0040 - 0.0085i;             % ohm, S at 5 A side
    k = 1./(1 + (Zb + Zs)*Ym);
else                                              % voltage drop of both windings
    Zb = 110^2./burden*u;  Zs = 0.9 + 1.4i;  Zp = 0.7 + 0.9i;  Ym = 4e-5 - 1.8e-4i;   % at 110 V side
    k = Zb./(Zb + Zs)./(1 + Zp*(Ym + 1./(Zb + Zs)));
end
r.k = k;  r.ratioError = 100*(abs(k) - 1);  r.phase = angle(k)*180/pi*60;
end
