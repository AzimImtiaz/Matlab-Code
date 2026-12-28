function tests = testDiodeCircuits
%TESTDIODECIRCUITS Level-2 Project 04 against theory, charge balance and LTspice.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.p = circuitData();
t.TestData.ref = readtable(fullfile(root, 'ltspice', 'reference.csv'));
end

function testOmegaIdentity(t)
z = [-50 -5 -1 0 0.5 1 1.5 5 100 5000];
w = solveOmega(z);
verifyEqual(t, w + log(w), z, 'AbsTol', 1e-10, 'RelTol', 1e-12);
verifyEqual(t, solveOmega(1), 1, 'AbsTol', 1e-14);       % 1 + log(1) = 1
verifyEqual(t, solveOmega(-1e6), 0, 'AbsTol', 1e-300);
end

function testDiodeCurrentSatisfiesCircuit(t)
p = t.TestData.p;
v = [-20 -1 0 0.3 0.7 5 17];
i = diodeCurrent(p, v, 100, 2);
fwd = v > 0;
back = i*100 + 2*p.n*p.Vt*log1p(i/p.Is);
verifyEqual(t, back(fwd), v(fwd), 'RelTol', 1e-7);
verifyEqual(t, i(v == 0), 0, 'AbsTol', 1e-15);
verifyEqual(t, i(v <= -1), p.Is*expm1(v(v <= -1)/(2*p.n*p.Vt)), 'RelTol', 1e-5);
end

function testIdealDiodeGivesTextbookRectifiers(t)
% An emission coefficient near zero makes the diode ideal.
q = t.TestData.p;  q.n = 1e-4;  q.Rs = 1e-6;
vs = q.Vm*sin(2*pi*(0:9999)/10000);
h = rectifier(q, 'half', vs);
b = rectifier(q, 'bridge', vs);
verifyEqual(t, [h.dc b.dc], q.Vm*[1 2]/pi, 'RelTol', 1e-3);
verifyEqual(t, [h.eff b.eff], [4 8]/pi^2, 'AbsTol', 2e-3);
verifyEqual(t, [h.ripple b.ripple], sqrt([pi^2/4 pi^2/8] - 1), 'AbsTol', 2e-3);
end

function testRippleMatchesIdealDiodeTheory(t)
% Ideal diode, no resistance: discharge lasts from one peak until the next
% rising half-sine meets the capacitor voltage.
q = t.TestData.p;  q.n = 1e-4;  q.Rs = 0.005;
I = 0.05;  C = 2200e-6;  w = 2*pi*q.f;
r = simulateFilter(q, C, @(v) I*min(max(v, 0), 1), 0.1);
theory = fzero(@(Vr) I/C*(pi - acos(1 - Vr/q.Vm))/w - Vr, [1e-3 1]);
verifyEqual(t, r.vMax - r.vMin, theory, 'RelTol', 0.01);
end

function testHandFormulaOverestimatesRipple(t)
p = t.TestData.p;
I = 0.05;  err = zeros(1, 2);  Cs = [100e-6 1000e-6];
for k = 1:2
    r = simulateFilter(p, Cs(k), @(v) I*min(max(v, 0), 1), 0.2);
    err(k) = I/(2*p.f*Cs(k))/(r.vMax - r.vMin) - 1;
end
verifyGreaterThan(t, err, 0);
verifyLessThan(t, err(2), err(1));
end

function testRungeKuttaConvergesWithFourthOrder(t)
f = @(t, y) -3*y + sin(t);
exact = (3*sin(1) - cos(1) + exp(-3))/10;
e = zeros(1, 2);
for k = 1:2
    [~, y] = rungeKutta4(f, 1, 0.02/k);
    e(k) = abs(y(end) - exact);
end
verifyEqual(t, log2(e(1)/e(2)), 4, 'AbsTol', 0.2);
end

function testCapacitorChargeBalancesInSteadyState(t)
p = t.TestData.p;
r = simulateFilter(p, p.C, @(v) v/250, 0.4);
k = r.t >= 0.4 - 1/p.f;
verifyEqual(t, trapz(r.t(k), r.i(k)), trapz(r.t(k), r.v(k)/250), 'RelTol', 2e-3);
end

function testClipperPassesAndLimits(t)
p = t.TestData.p;
verifyEqual(t, clipper(p, [0 2 -1]), [0 2 -1], 'AbsTol', 0.01);
v = clipper(p, [10 -10]);
verifyEqual(t, v, [5 + 0.64, -3 - 0.65], 'AbsTol', 0.05);
end

function testClamperShiftsWaveform(t)
p = t.TestData.p;
r = simulateClamper(p, 0.4);
k = r.t > 0.36;
verifyEqual(t, max(r.vo(k)) - min(r.vo(k)), 2*p.clamp.Vm, 'RelTol', 0.02);
verifyEqual(t, min(r.vo(k)), -0.4, 'AbsTol', 0.2);
end

function testZenerRegulatorLaws(t)
p = t.TestData.p;  R = 150;
r = zenerRegulator(p, [14 15], R, 125);
verifyEqual(t, r.iin, r.iz + r.vo/125, 'RelTol', 1e-12);           % KCL
line = 1/(1 + R*(1/p.rz + 1/125));                                 % small signal
verifyEqual(t, diff(r.vo), line, 'RelTol', 1e-10);
off = zenerRegulator(p, 6, R, 125);
verifyEqual(t, [off.vo off.iz], [6*125/275 0], 'RelTol', 1e-12);
end

function testRegulatorDesignHoldsAtItsLimits(t)
p = t.TestData.p;
s = designRegulator(p, 12, 18);
VzLow = p.Vz0 + p.rz*p.IzMin;
a = zenerRegulator(p, 12, s.Rmax, VzLow/p.ILmax);
verifyEqual(t, a.iz, p.IzMin, 'RelTol', 1e-9);
b = zenerRegulator(p, 18, s.Rmin, Inf);
verifyEqual(t, b.pz, p.PzMax, 'RelTol', 1e-9);
verifyError(t, @() designRegulator(p, 6, 60), 'designRegulator:impossible');
end

function testStaticCircuitsMatchLTspice(t)
p = t.TestData.p;  ref = t.TestData.ref;
w = 2*pi*p.f*ref.time.';
half = rectifier(p, 'half', p.Vm*sin(w));
full = rectifier(p, 'bridge', p.Vm*sin(w));
verifyEqual(t, half.v.', ref.hout, 'AbsTol', 0.005);
verifyEqual(t, full.v.', ref.bout, 'AbsTol', 0.005);
verifyEqual(t, clipper(p, p.clip.Vm*sin(w)).', ref.kout, 'AbsTol', 0.005);
end

function testDynamicCircuitsMatchLTspice(t)
p = t.TestData.p;  ref = t.TestData.ref;
r = simulateFilter(p, p.C, @(v) zenerRegulator(p, v, 150, 125).iin, 0.2);
v = interp1(r.t, r.v, ref.time);
verifyEqual(t, v, ref.cap, 'AbsTol', 0.02);
verifyEqual(t, zenerRegulator(p, v, 150, 125).vo, ref.reg, 'AbsTol', 0.005);
c = simulateClamper(p, 0.2);
verifyEqual(t, interp1(c.t, c.vo, ref.time), ref.mout, 'AbsTol', 0.02);
end
