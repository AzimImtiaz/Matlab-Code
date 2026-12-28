function r = idealRipple(name, s, D)
%IDEALRIPPLE  Textbook continuous-mode formulas for a lossless converter.
%   Returns the output voltage, ripple of the (first) inductor current,
%   output voltage ripple and the critical inductance for continuous mode.
T = 1/s.fsw;
switch name
    case 'buck'
        r.Vo = D*s.Vin;             r.di = (s.Vin - r.Vo)*D*T/s.L;
        r.dv = r.di*T/(8*s.C);      r.Lcrit = (1 - D)*s.R*T/2;
    case 'boost'
        r.Vo = s.Vin/(1 - D);       r.di = s.Vin*D*T/s.L;
        r.dv = r.Vo/s.R*D*T/s.C;    r.Lcrit = D*(1 - D)^2*s.R*T/2;
    case 'buck-boost'
        r.Vo = s.Vin*D/(1 - D);     r.di = s.Vin*D*T/s.L;
        r.dv = r.Vo/s.R*D*T/s.C;    r.Lcrit = (1 - D)^2*s.R*T/2;
    case 'cuk'
        r.Vo = s.Vin*D/(1 - D);     r.di = s.Vin*D*T/s.L;
        r.dv = s.Vin*D*T/s.L2*T/(8*s.C);    r.Lcrit = NaN;
    case 'sepic'
        r.Vo = s.Vin*D/(1 - D);     r.di = s.Vin*D*T/s.L;
        r.dv = r.Vo/s.R*D*T/s.C;    r.Lcrit = NaN;
end
end
