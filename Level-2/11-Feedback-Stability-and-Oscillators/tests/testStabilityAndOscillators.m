function tests = testStabilityAndOscillators
%TESTSTABILITYANDOSCILLATORS Level-2 Project 11 against theory and LTspice.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.lt = fullfile(root, 'ltspice');
t.TestData.a = amplifierData();
t.TestData.o = struct('A0', 2e5, 'GBW', 3e6, 'Ro', 125);
end

function testMarginsOfTwoPoles(t)
% Integrator-like loop: crossover and margin have a closed form.
L = struct('T0', 1e6, 'fp', [1 1e6], 'fz', zeros(1, 0));
m = stabilityMargins(L);
f = 1e6*sqrt((sqrt(5) - 1)/2);
verifyEqual(t, m.fc, f, 'RelTol', 1e-5);
verifyEqual(t, m.pm, 90 - atand(f/1e6), 'AbsTol', 1e-3);
verifyEqual(t, m.gm, Inf);
end

function testMarginsAgainstToolbox(t)
assumeTrue(t, license('test', 'Control_Toolbox') == 1 && ~isempty(which('margin')), 'Control System Toolbox is not available.');
L = compensate(t.TestData.a, 'miller', 60);
w = 2*pi*[L.fp];
s = tf('s');
G = L.T0*(1 + s/(2*pi*L.fz))/((1 + s/w(1))*(1 + s/w(2))*(1 + s/w(3)));
[gm, pm, w180, wc] = margin(G);
m = stabilityMargins(L);
verifyEqual(t, [m.gm m.pm m.f180 m.fc], [20*log10(gm) pm w180/2/pi wc/2/pi], 'RelTol', 1e-4);
end

function testCriticalGainThreeWays(t)
fp = t.TestData.a.fp;
T0 = criticalLoopGain(fp);
L = @(k) struct('T0', k*T0, 'fp', fp, 'fz', zeros(1, 0));
verifyEqual(t, stabilityMargins(L(1)).pm, 0, 'AbsTol', 1e-6);
verifyLessThan(t, max(real(closedLoopPoles(L(0.999)))), 0);
verifyGreaterThan(t, max(real(closedLoopPoles(L(1.001)))), 0);
end

function testMillerPolesSplit(t)
a = t.TestData.a;
fp = millerPoles(a, 0);
verifyEqual(t, fp, a.fp(1:2), 'RelTol', 1e-9);          % original poles without capacitor
Cf = 200e-12;
fp = millerPoles(a, Cf);
low  = 1/(2*pi*a.gm*a.R2*Cf*a.R1);                      % usual approximations
high = a.gm*Cf/(2*pi*(a.C1*a.C2 + Cf*(a.C1 + a.C2)));
verifyEqual(t, fp, [low high], 'RelTol', 0.02);
end

function testCompensationReachesMargin(t)
fc = zeros(1, 3);
methods = {'added', 'moved', 'miller'};
for k = 1:3
    L = compensate(t.TestData.a, methods{k}, 55);
    m = stabilityMargins(L);  fc(k) = m.fc;
    verifyEqual(t, m.pm, 55, 'AbsTol', 1e-6);
    verifyLessThan(t, max(real(closedLoopPoles(L))), 0);
end
verifyGreaterThan(t, diff(fc), 0);
verifyError(t, @() compensate(t.TestData.a, 'none', 60), 'compensate:method');
end

function testOvershootOfTwoPoleLoop(t)
L = followerLoop(t.TestData.o, 10e-9, 0);
p = closedLoopPoles(L);
zeta = -real(p(1))/abs(p(1));
v = closedLoopStep(L, linspace(0, 10e-6, 20001));
verifyEqual(t, max(v)/(L.T0/(1 + L.T0)) - 1, exp(-pi*zeta/sqrt(1 - zeta^2)), 'AbsTol', 1e-5);
end

function testIsolationResistor(t)
o = t.TestData.o;
R = isolationResistor(o, 10e-9, 60);
verifyEqual(t, stabilityMargins(followerLoop(o, 10e-9, R)).pm, 60, 'AbsTol', 1e-6);
verifyEqual(t, isolationResistor(o, 100e-12, 60), 0);
end

function testLoadAgreesWithLTspice(t)
r = readtable(fullfile(t.TestData.lt, 'load_reference.csv'));
x = max(r.time - 1.0005e-6, 0);                 % middle of the 1 ns edge
o = t.TestData.o;
verifyEqual(t, 0.1*closedLoopStep(followerLoop(o, 10e-9, 0), x), r.direct, 'AbsTol', 2e-4);
verifyEqual(t, 0.1*closedLoopStep(followerLoop(o, 10e-9, 30), x), r.isolated, 'AbsTol', 2e-4);
end

function testNetworksAtOscillation(t)
verifyEqual(t, feedbackNetwork('wien', 1), 1/3, 'AbsTol', 1e-15);
verifyEqual(t, feedbackNetwork('shift', 1/sqrt(6)), complex(-1/29), 'AbsTol', 1e-15);
end

function testLimiterVoltage(t)
w = wienData();
i = [-5e-3 -1e-4 0 1e-9 2e-4 1e-2];
u = limiterVoltage(w, i);
verifyEqual(t, u/w.Rf2 + 2*w.Is*sinh(u/w.nVt), i, 'RelTol', 1e-9, 'AbsTol', 1e-18);
end

function testAmplitudeAndStart(t)
w = wienData();
r = simulateWien(w, (0:2e-6:40e-3).', 1e-3);
k = r.t > 30e-3;
m = measureSine(r.t(k), r.vp(k));
verifyEqual(t, m.amplitude, wienAmplitude(w), 'RelTol', 2e-3);
verifyEqual(t, m.f, 1/(2*pi*w.R*w.C), 'RelTol', 2e-3);
w.Rf2 = 1.9e3;                                  % gain 2.99: must die out
verifyTrue(t, isnan(wienAmplitude(w)));
r = simulateWien(w, (0:1e-5:0.2).', 0.1);
verifyLessThan(t, max(abs(r.vp(r.t > 0.19))), 0.02);
end

function testWienWithRealOpAmp(t)
[f, K] = wienWithOpAmp(1e5, 1e6);
g = 0.1;                                        % roots must lie on the axis
p = roots(conv([1 3 1], [K*g 1]) - [0 0 K 0]);
[~, k] = min(abs(real(p)));
verifyEqual(t, real(p(k)), 0, 'AbsTol', 1e-9);
verifyEqual(t, abs(imag(p(k)))*1e5, f, 'RelTol', 1e-9);
end

function testWienAgreesWithLTspice(t)
r = readtable(fullfile(t.TestData.lt, 'wien_reference.csv'));
verifyEqual(t, r.time([1 end]), [0; 40e-3], 'AbsTol', 1e-12);
s = simulateWien(wienData(), r.time, 1e-3);
verifyEqual(t, s.vo, r.vout, 'AbsTol', 5e-3);
end
