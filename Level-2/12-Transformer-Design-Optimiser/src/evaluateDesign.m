function r = evaluateDesign(s, x)
%EVALUATEDESIGN  Dimensions, losses, impedance and cost of designs.
%   x.d   diameter of the circle around the core [m]
%   x.N2  low-voltage turns (even: half on each limb)
%   x.J1, x.J2  current density of high and low voltage winding [A/m^2]
%   x.Hw  window height [m]
%   All fields may be arrays of equal size. r.ok marks designs within limits.
I1 = s.S/s.V1;  I2 = s.S/s.V2;
r.N1 = 2*round(x.N2*s.V1/s.V2/2);
r.Et = s.V2./x.N2;                              % volts per turn
r.Ai = s.kCore*x.d.^2;
r.B  = r.Et./(4.44*s.f*r.Ai);

% Windings, per limb
r.a1 = I1./x.J1;  r.a2 = I2./x.J2;              % conductor sections
r.Hc = x.Hw - 2*s.cEnd;                         % winding height
r.bL = x.N2/2.*r.a2./(s.fillL*r.Hc);            % radial thickness
r.bH = r.N1/2.*r.a1./(s.fillH*r.Hc);
r.mL = pi*(x.d + 2*s.cCore + r.bL);             % mean turns
r.mH = pi*(x.d + 2*s.cCore + 2*r.bL + 2*s.cDuct + r.bH);
r.Ww = 2*(s.cCore + r.bL + s.cDuct + r.bH) + s.cLimb + (1 - s.wCore)*x.d;  % the circle is wider than the core

% Masses and losses
r.mCu = s.dCu*(x.N2.*r.mL.*r.a2 + r.N1.*r.mH.*r.a1);
r.mFe = s.rhoFe*r.Ai.*(2*x.Hw + 2*(r.Ww + 2*s.wCore*x.d));
r.P0 = s.kBuild*s.p15*(r.B/1.5).^s.pExp.*r.mFe;
r.R1 = s.kEddy*s.rhoCu*r.N1.*r.mH./r.a1;
r.R2 = s.kEddy*s.rhoCu*x.N2.*r.mL./r.a2;
r.Pk = I1^2*r.R1 + I2^2*r.R2;

% Leakage reactance referred to the high-voltage side, two limbs in series
t = s.cDuct + r.bL + r.bH;
r.kR = 1 - t./(pi*r.Hc).*(1 - exp(-pi*r.Hc./t));    % Rogowski factor
mt = (r.mL + r.mH)/2;
r.X = 2*2*pi*s.f*4e-7*pi*(r.N1/2).^2.*mt.*r.kR./r.Hc.*(s.cDuct + (r.bL + r.bH)/3);
Zb = s.V1^2/s.S;
r.rPu = r.Pk/s.S;  r.xPu = r.X/Zb;
r.Z = hypot(r.rPu, r.xPu);

% Tank: a plain wall, with tubes if it cannot carry away the heat
r.width = r.Ww + 2*s.wCore*x.d + 2*(s.cCore + r.bL + s.cDuct + r.bH + s.cTank);
r.depth = x.d + 2*(s.cCore + r.bL + s.cDuct + r.bH + s.cTank);
r.height = x.Hw + 2*s.wCore*x.d + s.hOil;
r.wall = 2*(r.width + r.depth).*r.height;
r.risePlain = (r.P0 + r.Pk)./(s.hWall*r.wall);
r.tubes = max(((r.P0 + r.Pk)/s.rise - s.hWall*r.wall)/s.hTube, 0);

r.price = s.cCu*r.mCu + s.cFe*r.mFe + s.cTankArea*(r.wall + r.tubes);
[A, B] = lossValues(s);
r.lifetime = r.price + A*r.P0 + B*r.Pk;
r.ok = r.B <= s.Bmax & r.Hc > 0 & max(x.J1, x.J2) <= s.Jmax*(1 + 1e-12) & ...
    r.Z >= s.Z(1) & r.Z <= s.Z(2);
end
