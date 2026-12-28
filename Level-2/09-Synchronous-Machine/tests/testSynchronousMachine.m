function tests = testSynchronousMachine
%TESTSYNCHRONOUSMACHINE Level-2 Project 09 against published answers and theory.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.g = generatorData();
t.TestData.m = motorData();
end

function testReactancesFromReadings(t)
% By hand from the readings: 202/sqrt(3)/118, 220/sqrt(3)/152 and 152/118.1.
x = synchronousReactance(t.TestData.g);
verifyEqual(t, x.unsaturated, 202/sqrt(3)/118, 'RelTol', 5e-3);
verifyEqual(t, x.saturated, 220/sqrt(3)/152, 'RelTol', 1e-12);
verifyEqual(t, x.scr, 152/118.1, 'RelTol', 1e-3);
end

function testSaturationCurve(t)
g = t.TestData.g;
verifyEqual(t, fieldForVoltage(g, 220), 2.84, 'RelTol', 1e-12);
E = [0 50 150 220 260];
verifyEqual(t, voltageForField(g, fieldForVoltage(g, E)), E, 'AbsTol', 1e-6);
end

function testMethodsAgreeWithoutSaturation(t)
g = t.TestData.g;
g.a = 0;
g.Xl = 0.3;                                     % must not matter
for phi = [-0.9 0 0.6 1.5]
    [e, a] = voltageRegulation(g, 100, phi, 'emf');
    [p, b] = voltageRegulation(g, 100, phi, 'potier');
    [q, c] = voltageRegulation(g, 100, phi, 'mmf');
    verifyEqual(t, [p q b c], [e e a a], 'RelTol', 1e-8);
end
verifyError(t, @() voltageRegulation(g, 1, 0, 'x'), 'voltageRegulation:method');
end

function testShortCircuitIsConsistent(t)
% At a short circuit the Potier field current must be the measured one.
g = t.TestData.g;  g.Ra = 0;  g.V = 1e-9;  g.a = 0;
[~, If] = voltageRegulation(g, 118, pi/2, 'potier');
verifyEqual(t, If, 118/g.scc, 'RelTol', 1e-9);
end

function testSalientPoleExample(t)
% xd = 1.00, xq = 0.60, rated load at 0.8 lagging: E = 1.77, angle 19.4 deg.
r = salientPole(1, 0.6, 1, 1, acos(0.8));
verifyEqual(t, [r.E rad2deg(r.delta)], [1.775 19.44], 'AbsTol', 0.005);
verifyEqual(t, powerAngle(1, 0.6, 1, r.E, r.delta), 0.8, 'RelTol', 1e-12);
end

function testPublishedMotor(t)
% University of Utah synchronous example 4: 44.02 A, 22.62 deg, 216 hp.
m = t.TestData.m;
r = motorPoint(m, m.Pshaft + m.Pmech, m.E);
verifyEqual(t, [abs(r.I) sqrt(3)*abs(r.I) rad2deg(r.delta) r.pf], ...
    [44.02 76.24 22.62 1], 'AbsTol', 0.01);
top = (3*m.V*m.E/m.Xs - m.Pmech)/745.7;
verifyEqual(t, top, 216, 'AbsTol', 0.5);
end

function testPublishedGenerator(t)
% University of Utah synchronous example 1: 4 kV, 50 ohm, 90 kW.
u = struct('V', 4000/sqrt(3), 'Xs', 50);
r = motorPoint(u, 90e3, 3000);
verifyEqual(t, rad2deg(r.delta), 12.5, 'AbsTol', 0.01);
verifyEqual(t, -r.Q, 85.83e3, 'RelTol', 1e-3);
verifyEqual(t, excitationFor(u, 90e3, -45e3), 2713, 'AbsTol', 0.5);
end

function testExcitationInvertsOperatingPoint(t)
m = t.TestData.m;
r = motorPoint(m, 60e3, 700);
verifyEqual(t, 3*m.V*abs(r.I)*r.pf, 60e3, 'RelTol', 1e-12);
verifyEqual(t, excitationFor(m, 60e3, r.Q), 700, 'RelTol', 1e-12);
verifyTrue(t, isnan(motorPoint(m, 60e3, 100).I));       % beyond stability
end

function testPlantReachesTarget(t)
m = t.TestData.m;
c = correctPlant(m, 100e3, 0.7, 0.95);
r = motorPoint(m, m.Pshaft + m.Pmech, c.E);
Q = 100e3*tan(acos(0.7)) + r.Q;
verifyEqual(t, c.P/hypot(c.P, Q), 0.95, 'RelTol', 1e-10);
verifyEqual(t, abs(r.I), c.Iphase, 'RelTol', 1e-10);
end

function testEqualAreaLimit(t)
m = t.TestData.m;  ws = 2*pi*m.f/m.p;
Tmax = 3*m.V*m.E/(m.Xs*ws);
T0 = 150;  T1 = stepLimit(T0, Tmax);
inside  = simulateSwing(m, m.E, @(x) T0 + (0.999*T1 - T0)*(x > 0), 0, 1);
outside = simulateSwing(m, m.E, @(x) T0 + (1.001*T1 - T0)*(x > 0), 0, 1);
verifyLessThan(t, max(inside.delta), pi);
verifyGreaterThan(t, max(outside.delta), 2*pi);
end

function testSmallSwingFrequency(t)
m = t.TestData.m;  ws = 2*pi*m.f/m.p;
Tmax = 3*m.V*m.E/(m.Xs*ws);
r = simulateSwing(m, m.E, @(x) 300 + (x > 0), 0, 2);
d = r.delta - asin(301/Tmax);
k = find(d(1:end-1) < 0 & d(2:end) >= 0);
cross = r.t(k) - d(k).*(r.t(k+1) - r.t(k))./(d(k+1) - d(k));
f = 1/mean(diff(cross));
verifyEqual(t, f, sqrt(m.p*Tmax*cos(asin(301/Tmax))/m.J)/(2*pi), 'RelTol', 1e-3);
end

function testReferenceMachineAgrees(t)
assumeTrue(t, license('test', 'Power_System_Blocks') == 1, 'Simscape Electrical is not available.');
t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
m = t.TestData.m;
b = runReferenceSwing(m, m.E, 150, 500, 0.05, 0.6);
verifyEqual(t, [b.t(1) b.t(end)], [0 0.6], 'AbsTol', 1e-9);
[x, k] = unique(b.t);
a = simulateSwing(m, m.E, @(q) 150 + 350*(q >= 0.05), 0, x);
verifyEqual(t, rad2deg(b.delta(k)), rad2deg(a.delta), 'AbsTol', 1.5);
end
