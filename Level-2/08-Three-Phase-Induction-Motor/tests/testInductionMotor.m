function tests = testInductionMotor
%TESTINDUCTIONMOTOR Level-2 Project 08 against published answers and theory.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.m = motorData();
end

function testPublishedExample(t)
% ECE 3600, University of Utah, induction motor example 4, slip 0.06.
r = solveMotor(t.TestData.m, 0.06);
actual   = [abs(r.I1) r.Pscl  r.Pag r.Pconv r.rpm r.T    r.Pout r.Tload 100*r.eff];
expected = [24.0      1728    16122 15155   1692  85.533 14855  83.839  83.22];
verifyEqual(t, actual, expected, 'RelTol', 1e-4);
end

function testPowerBalance(t)
s = [0.01 0.06 0.3 1 -0.05];
r = solveMotor(t.TestData.m, s, 400, 50, 0.7);
verifyEqual(t, r.Pin, r.Pscl + r.Prcl + r.Pconv, 'RelTol', 1e-12);
verifyEqual(t, r.Prcl, 3*abs(r.I2).^2*(t.TestData.m.R2 + 0.7), 'RelTol', 1e-12);
end

function testMaximumTorqueIsMaximum(t)
m = t.TestData.m;
q = maximumTorque(m);
s = linspace(0.001, 1, 50001);
[T, k] = max(solveMotor(m, s).T);
verifyEqual(t, [q.T q.s], [T s(k)], 'RelTol', 1e-3);
verifyEqual(t, solveMotor(m, q.s).T, q.T, 'RelTol', 1e-12);
end

function testRotorResistanceMovesButKeepsMaximum(t)
m = t.TestData.m;
a = maximumTorque(m);  b = maximumTorque(m, m.V, m.f, m.R2);
verifyEqual(t, [b.T b.s], [a.T 2*a.s], 'RelTol', 1e-12);
r = startingMethods(m);
verifyEqual(t, solveMotor(m, 1, m.V, m.f, r.Rext).T, a.T, 'RelTol', 1e-9);
end

function testParameterRecovery(t)
m = t.TestData.m;
p = parametersFromTests(standardTests(m, 15), m.f);
verifyEqual(t, [p.X1 + p.X2, p.Xm], [m.X1 + m.X2, m.Xm], 'RelTol', 0.01);
verifyEqual(t, p.R2, m.R2, 'RelTol', 0.06);
verifyLessThan(t, p.R2, m.R2);                  % known direction of the error
end

function testBoostedVoltageKeepsPullOutTorque(t)
m = t.TestData.m;
f = [5 20 40 60];
V = voltageForFrequency(m, f, 'boosted');
T = arrayfun(@(v, q) maximumTorque(m, v, q).T, V, f);
verifyEqual(t, T, maximumTorque(m).T*ones(1, 4), 'RelTol', 1e-10);
verifyEqual(t, V(4), m.V, 'RelTol', 1e-12);
verifyError(t, @() voltageForFrequency(m, 50, 'none'), 'voltageForFrequency:law');
end

function testDynamicModelReachesSteadyState(t)
m = t.TestData.m;
r = simulateMotor(m, @(x, w) 80*(x >= 0.6), 1.2);
s = 1 - r.w(end)*m.p/(2*pi*m.f);
c = solveMotor(m, s);
verifyEqual(t, r.T(end), 80, 'RelTol', 1e-4);
verifyEqual(t, c.T, 80, 'RelTol', 1e-4);
verifyEqual(t, abs(r.is(end))/sqrt(2), abs(c.I1), 'RelTol', 1e-4);
end

function testDynamicEnergyBalance(t)
m = t.TestData.m;
r = simulateMotor(m, @(x, w) 80*(x >= 0.6), 0.9);
in = trapz(r.t, r.pin);
out = trapz(r.t, r.lossStator + r.lossRotor + r.T.*r.w) + r.Wfield(end) - r.Wfield(1);
verifyEqual(t, out, in, 'RelTol', 1e-4);
end

function testReferenceMachineAgrees(t)
assumeTrue(t, license('test', 'Power_System_Blocks') == 1, 'Simscape Electrical is not available.');
t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
m = t.TestData.m;
b = runReferenceMotor(m, 0.6, 80, 0.9);
verifyEqual(t, [b.t(1) b.t(end)], [0 0.9], 'AbsTol', 1e-9);
[x, k] = unique(b.t);
a = simulateMotor(m, @(q, w) 80*(q >= 0.6), x);
verifyEqual(t, b.w(k), a.w, 'AbsTol', 0.1);
verifyEqual(t, b.ia(k), a.ia, 'AbsTol', 0.5);
verifyEqual(t, b.T(k), a.T, 'AbsTol', 0.8);
end
