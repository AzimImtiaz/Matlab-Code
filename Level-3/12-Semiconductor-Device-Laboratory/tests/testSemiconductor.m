function tests = testSemiconductor
%TESTSEMICONDUCTOR Level-3 Project 12: materials, junctions, transistors, optics.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.c = constants();
t.TestData.npn = struct('NE', 1e25, 'NB', 1e23, 'NC', 1e22, 'WE', 0.5e-6, 'WB', 0.8e-6, 'area', 1e-9, 'tau', 1e-6, 'dEg', 0);
end

% --- Material -----------------------------------------------------------------
function testIntrinsicData(t)
s = material('Si');  verifyEqual(t, s.Eg(300), 1.1245, 'AbsTol', 1e-3);  verifyEqual(t, s.ni(300), 9.65e15, 'RelTol', 0.05);          % Altermatt 2003
g = material('GaAs');  verifyEqual(t, g.Eg(300), 1.4225, 'AbsTol', 1e-3);  verifyEqual(t, g.ni(300), 2.1e12, 'RelTol', 0.1);
verifyEqual(t, material('Ge').ni(300), 2.4e19, 'RelTol', 0.15);  verifyEqual(t, material('AlGaAs').Eg(300), 1.424 + 1.247*0.3, 'AbsTol', 0.003);
verifyError(t, @() material('Fe'), 'material:unknown');
end

function testFermiIntegral(t)
verifyEqual(t, fermiHalf(0), 0.765147, 'AbsTol', 1e-6);  verifyEqual(t, fermiHalf(-8), exp(-8), 'RelTol', 2e-4);
verifyEqual(t, fermiHalf(30), 4/(3*sqrt(pi))*30^1.5*(1 + pi^2/8/900), 'RelTol', 1e-5);                    % Sommerfeld expansion
f = @(e) integral(@(x) 2/sqrt(pi)*sqrt(x)./(1 + exp(x - e)), 0, 80, 'RelTol', 1e-10);  verifyEqual(t, fermiHalf(3), f(3), 'RelTol', 1e-7);
end

function testFermiLevel(t)
s = material('Si');  kT = 8.617333262e-5*300;  i = fermiLevel(s, 300);
verifyEqual(t, i.EF, s.Eg(300)/2 + kT/2*log(s.Nv300/s.Nc300), 'AbsTol', 1e-6);  verifyEqual(t, i.n, s.ni(300), 'RelTol', 1e-4);
r = fermiLevel(s, 300, 1e22, 0, 'full', true);  verifyEqual(t, r.n, 1e22, 'RelTol', 1e-9);  verifyEqual(t, r.n*r.p, s.ni(300)^2, 'RelTol', 1e-3);
verifyEqual(t, r.EF - i.EF, kT*log(1e22/s.ni(300)), 'AbsTol', 1e-4);
r = fermiLevel(s, 300, 1e21, 3e21, 'full', true);  verifyEqual(t, r.p, 2e21, 'RelTol', 1e-9);               % compensation
r = fermiLevel(s, [40 300 900], 1e21);  verifyTrue(t, r.n(1) < 0.5e21 && abs(r.n(2)/1e21 - 1) < 0.01 && r.n(3) > 2e21);                 % freeze-out, extrinsic, intrinsic
end

function testMobility(t)
verifyEqual(t, 1e4*[mobility('n', 1e19) mobility('p', 1e19)], [1340 461], 'RelTol', 0.01);
verifyGreaterThan(t, mobility('n', 1e20, 250), mobility('n', 1e20, 350));  verifyLessThan(t, mobility('p', 1e25), mobility('p', 1e21));
end

% --- Junction -----------------------------------------------------------------
function testJunctionTextbook(t)
j = pnJunction(1e22, 1e21);  c = t.TestData.c;                                    % depletion approximation, independent path
verifyEqual(t, j.xn(0)*1e21, j.xp(0)*1e22, 'RelTol', 1e-12);
verifyEqual(t, c.q*1e21*j.xn(-5)/(11.7*c.e0), j.Emax(-5), 'RelTol', 1e-12);  verifyEqual(t, j.Emax(-5)*j.W(-5)/2, j.Vbi + 5, 'RelTol', 1e-12);
Q = @(V) c.q*1e21*j.xn(V)*1e-6;  verifyEqual(t, j.C(-2), -(Q(-2 + 1e-4) - Q(-2 - 1e-4))/2e-4, 'RelTol', 1e-6);                         % C = dQ/dV
end

function testDiodeLaw(t)
j = pnJunction(1e23, 1e22);  V = 0.62;                                             % diffusion dominates: 60 mV per decade
verifyEqual(t, j.Idiff(V)/j.Idiff(V - j.Vt*log(10)), 10, 'RelTol', 1e-8);
n = @(V) (1e-4/j.Vt)/log(j.I(V + 1e-4)/j.I(V));  verifyEqual(t, n(0.62), 1, 'AbsTol', 0.02);  verifyGreaterThan(t, n(0.15), 1.7);
verifyLessThan(t, j.I(-0.999*j.BV)/j.I(-0.5*j.BV), Inf);  verifyGreaterThan(t, j.I(-0.999*j.BV)/j.I(-0.5*j.BV), 100);
end

function testPoissonAgainstDepletion(t)
j = pnJunction(1e23, 1e22);
for Vr = [0 5]
    r = pnPoisson(1e23, 1e22, 300, Vr);
    verifyEqual(t, r.phi(end) - r.phi(1), j.Vbi + Vr, 'AbsTol', 1e-3);
    verifyEqual(t, trapz(r.x, r.rho)/trapz(r.x, abs(r.rho)), 0, 'AbsTol', 1e-3);      % neutral as a whole
    verifyEqual(t, max(abs(r.E)), sqrt(2*1.602176634e-19/(11.7*8.8541878128e-12)*1e23*1e22/1.1e23*(j.Vbi + Vr - 2*j.Vt)), 'RelTol', 0.01);  % correction 2kT/q
end
r = pnPoisson(1e23, 1e22);  verifyEqual(t, r.n.*r.p, j.ni^2*ones(size(r.x)), 'RelTol', 1e-9);
end

function testStorageTime(t)
for k = [0.5 1 3]
    r = reverseRecovery(k);  verifyEqual(t, r.storage, erfinv(1/(1 + k))^2, 'AbsTol', 4e-3);                % Kingston: erf sqrt(ts/tau) = IF/(IF+IR)
    verifyLessThan(t, r.storage, log(1 + 1/k));                                     % charge-control estimate is larger
end
r = reverseRecovery(1);  verifyEqual(t, r.charge(1), 1, 'AbsTol', 1e-3);  verifyEqual(t, r.charge(end) - r.charge(1), trapz(r.t, r.i - r.charge), 'AbsTol', 5e-3);   % dQ/dt = i - Q/tau
end

% --- Bipolar transistor -------------------------------------------------------
function testEbersMoll(t)
b = bjtGummel(t.TestData.npn);  r = ebersMoll(b, 0.65, -5);
verifyEqual(t, r.IC/r.IB, b.betaF, 'RelTol', 1e-3);  verifyEqual(t, r.IC/r.IE, b.alphaF, 'RelTol', 1e-5);
r = ebersMoll(b, -5, 0.6);  verifyEqual(t, -r.IE/r.IB, b.betaR, 'RelTol', 1e-3);  verifyEqual(t, r.region, 4);
aF = b.alphaF;  aR = b.alphaR;  IES = b.Is/aF;  ICS = b.Is/aR;  f = IES*expm1(0.6/b.Vt);  g = ICS*expm1(0.5/b.Vt);                       % original Ebers-Moll equations
r = ebersMoll(b, 0.6, 0.5);  verifyEqual(t, [r.IE r.IC], [f - aR*g, aF*f - g], 'RelTol', 1e-9);  verifyEqual(t, r.region, 3);
end

function testOutputCurves(t)
b = bjtGummel(t.TestData.npn);
r = bjtOutput(b, 'CE', 1e-6, [0.1 0.3 5]);  verifyEqual(t, r.IB, 1e-6*ones(1, 3), 'RelTol', 1e-9);  verifyEqual(t, r.out(3), b.betaF*1e-6, 'RelTol', 1e-3);
r = bjtOutput(b, 'CB', 1e-3, [-0.3 0 5]);  verifyEqual(t, r.IE, 1e-3*ones(1, 3), 'RelTol', 1e-9);  verifyEqual(t, r.out(2:3), b.alphaF*1e-3*[1 1], 'RelTol', 1e-6);
r = bjtOutput(b, 'CC', 1e-6, 5);  verifyEqual(t, r.out, (b.betaF + 1)*1e-6, 'RelTol', 1e-3);
a = bjtOutput(b, 'CE', 1e-6, [2 4], true).out;  VA = 2*a(1)/(a(2) - a(1)) - 2;  verifyEqual(t, VA, b.VA, 'RelTol', 0.05);                 % extrapolation to the voltage axis
verifyError(t, @() bjtOutput(b, 'CD', 1, 1), 'bjtOutput:configuration');
end

function testGainOfLayers(t)
p = t.TestData.npn;  a = bjtGummel(p);  p.dEg = 0.1;  h = bjtGummel(p);
verifyEqual(t, (1/a.efficiency - 1)/(1/h.efficiency - 1), exp(0.1/a.Vt), 'RelTol', 1e-6);  verifyGreaterThan(t, h.betaF, a.betaF);
p.WB = -1;  verifyError(t, @() bjtGummel(p), 'bjtGummel:value');
end

% --- MOSFET -------------------------------------------------------------------
function testThresholdAgainstExactCharge(t)
% gate voltage at surface potential 2 phiF from the exact solution of Poisson's equation
c = t.TestData.c;  Na = 1e23;  m = mosParameters(Na, 10e-9, 1e-5, 1e-6);  u = m.Vt;  s = 2*m.phiF;  ni = material('Si').ni(300);
F = (exp(-s/u) + s/u - 1) + (ni/Na)^2*(exp(s/u) - s/u - 1);  Qs = sqrt(2*11.7*c.e0*c.q*Na*u*F);
verifyEqual(t, m.Vth(0), m.VFB + s + Qs/m.Cox, 'AbsTol', 2e-3);  verifyEqual(t, m.Vth(3) - m.Vth(0), m.gamma*(sqrt(s + 3) - sqrt(s)), 'RelTol', 1e-12);
end

function testMosCurrent(t)
m = mosParameters(1e23, 10e-9, 1e-5, 1e-6, 'lambda', 0);  v = m.Vth(0);
[I, r] = mosCurrent(m, v + [-0.2 1 1], [1 0.4 3]);  verifyEqual(t, r, [1 2 3]);  verifyEqual(t, I, m.K*[0, 0.4 - 0.08, 0.5], 'RelTol', 1e-12);
verifyEqual(t, mosCurrent(m, v + 2, 2 - 1e-9), mosCurrent(m, v + 2, 2 + 1e-9), 'RelTol', 1e-9);
verifyEqual(t, mosCurrent(m, v + 2, 5, 0, 'ekv'), mosCurrent(m, v + 2, 5)/m.n, 'RelTol', 0.01);                                         % strong inversion
a = mosCurrent(m, v - [0.4 0.4 - m.swing], 1, 0, 'ekv');  verifyEqual(t, a(2)/a(1), 10, 'RelTol', 0.02);                                   % weak inversion
verifyError(t, @() mosCurrent(m, 1, 1, 0, 'bsim'), 'mosCurrent:model');
end

% --- Heterostructures ---------------------------------------------------------
function testHeterojunction(t)
g = material('GaAs');  a = material('AlGaAs');  r = heteroJunction(a, 5e23, g, 1e25, 300);
verifyEqual(t, r.V1 + r.V2, r.Vbi, 'RelTol', 1e-12);  verifyEqual(t, r.dEc + r.dEv, a.Eg(300) - g.Eg(300), 'AbsTol', 1e-12);
verifyEqual(t, r.Ec(400) - r.Ec(401), r.dEc, 'AbsTol', 1e-9);  verifyEqual(t, r.Ev(end), -g.Eg(300) + r.Ec(end), 'AbsTol', 1e-12);
verifyEqual(t, -r.Ev(end), 0.0258520*log(g.Nv300/1e25), 'AbsTol', 1e-4);              % p side: Fermi level at zero
h = heteroJunction(g, 1e22, g, 1e23, 300);  verifyEqual(t, h.Vbi, 0.0258520*log(1e45/g.ni(300)^2), 'AbsTol', 1e-3);                      % same material: normal junction
verifyError(t, @() heteroJunction(a, 5e23, g, 1e25, 300, 3), 'heteroJunction:bias');
end

function testBarrierAnalytic(t)
c = t.TestData.c;  E = [0.05 0.2 0.29];  U = 0.3;  d = 3e-9;  k = sqrt(2*0.067*c.m0*c.q*(U - E))/c.hbar;
verifyEqual(t, transmission(E, d, [0 U 0], 0.067), 1./(1 + U^2*sinh(k*d).^2./(4*E.*(U - E))), 'RelTol', 1e-9);
verifyEqual(t, transmission(E, d, [0 0 0], 0.067), [1 1 1], 'AbsTol', 1e-12);
verifyEqual(t, transmission(0.3, d, [0 U 0], 0.067), 1/(1 + 0.067*c.m0*c.q*U*d^2/(2*c.hbar^2)), 'RelTol', 1e-3);                          % E equal to the barrier
end

function testResonance(t)
c = t.TestData.c;  E = linspace(0.02, 0.25, 40001);  w = 5e-9;  T = transmission(E, [4e-9 w 4e-9], [0 0.3 0 0.3 0], 0.067);  [top, i] = max(T);
verifyGreaterThan(t, top, 0.98);                                                   % symmetric barriers: full transmission
k = @(E) sqrt(2*0.067*c.m0*c.q*E)/c.hbar;  even = fzero(@(E) tan(k(E)*w/2) - sqrt((0.3 - E)/E), [0.02 0.2]);                             % level of the finite well
verifyEqual(t, E(i), even, 'AbsTol', 2e-3);
end

% --- Optoelectronics ----------------------------------------------------------
function testLed(t)
r = ledSpectrum(1.424, 300);  kT = 0.0258520;  verifyEqual(t, r.peakEnergy, 1.424 + kT/2, 'AbsTol', 1e-4);  verifyEqual(t, r.width/kT, 1.795, 'AbsTol', 0.01);
end

function testPhotodiode(t)
r = photodiode([500 850]*1e-9, 1, 0, 'reflection', 0, 'dead', 0);  verifyEqual(t, r.responsivity, [500 850]/1239.842, 'RelTol', 1e-6);    % all photons absorbed
r = photodiode((400:50:1100)*1e-9);  [~, i] = max(r.responsivity);  verifyTrue(t, i >= 9 && i <= 12);  verifyError(t, @() photodiode(2e-6), 'photodiode:range');
end

function testSolarCell(t)
p = struct('Isc', 9, 'I0', 1e-9, 'n', 1, 'Rs', 0, 'Rsh', Inf, 'area', 0.0243, 'alpha', 5e-4);  r = solarCell(p);  Vt = 298.15*8.617333262e-5;
verifyEqual(t, r.Voc, Vt*log(9e9 + 1), 'AbsTol', 1e-4);  v = r.Voc/Vt;  verifyEqual(t, r.FF, (v - log(v + 0.72))/(v + 1), 'AbsTol', 1e-3);   % Green's formula
h = solarCell(p, 1000, 323.15);  verifyLessThan(t, h.efficiency, r.efficiency);  verifyEqual(t, (h.Voc - r.Voc)/25*1e3, -2, 'AbsTol', 0.4);
p.Rs = 0.005;  verifyLessThan(t, solarCell(p).FF, r.FF);
end

function testShockleyQueisser(t)
E = 0.8:0.05:2;  r = detailedBalance(E);  [m, i] = max(r.efficiency);
verifyTrue(t, m > 0.30 && m < 0.32);  verifyTrue(t, E(i) >= 1.2 && E(i) <= 1.4);     % literature: about 31 % near 1.3 eV for a 6000 K black body
verifyTrue(t, all(r.Voc < E));
end
