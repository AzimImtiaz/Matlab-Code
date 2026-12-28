function tests = testGenerator
%TESTGENERATOR Level-2 Project 03 against circuit laws and closed forms.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.g = generatorParameters();
end

function testBothRootsSatisfyCircuitEquations(t)
g = t.TestData.g;
Ia = linspace(5, 150, 30);
r = terminalVoltage(g, 'shunt', Ia);
E = openCircuitVoltage(g, r.V/g.Rf - g.kAR*Ia);
verifyEqual(t, r.V, E - g.Ra*Ia, 'AbsTol', 1e-9);
low = ~isnan(r.Vlow);
E = openCircuitVoltage(g, r.Vlow/g.Rf - g.kAR*Ia);
verifyEqual(t, r.Vlow(low), E(low) - g.Ra*Ia(low), 'AbsTol', 1e-9);
end

function testCompoundSatisfiesCircuitEquations(t)
g = t.TestData.g;
Ia = linspace(0, 60, 13);
r = terminalVoltage(g, 'compound', Ia, 'Nr', 0.01);
E = openCircuitVoltage(g, r.V/g.Rf + (0.01 - g.kAR)*Ia);
verifyEqual(t, r.V, E - (g.Ra + g.Rs)*Ia, 'AbsTol', 1e-9);
end

function testNoLoadVoltageMatchesIterativeSolution(t)
g = t.TestData.g;
V = fzero(@(V) openCircuitVoltage(g, V/g.Rf - g.kAR*V/g.Rf) - g.Ra*V/g.Rf - V, [150 300]);
Ia0 = V/g.Rf;                             % only the field is supplied
r = terminalVoltage(g, 'shunt', Ia0);
verifyEqual(t, r.V, V, 'RelTol', 1e-10);
verifyEqual(t, r.I, 0, 'AbsTol', 1e-9);
end

function testMaximumCurrentIsWhereSolutionsMeet(t)
g = t.TestData.g;
Im = maximumArmatureCurrent(g);
r = terminalVoltage(g, 'shunt', Im*[1 - 1e-9, 1 + 1e-6]);
verifyEqual(t, r.V(1), r.Vlow(1), 'RelTol', 1e-3);
verifyTrue(t, isnan(r.V(2)));
end

function testBuildUpSettlesAtIntersection(t)
g = t.TestData.g;
r = simulateBuildUp(g, g.Rf, g.n0, 5);
If = fzero(@(x) openCircuitVoltage(g, x) - (g.Rf + g.Ra)*x, [1 5]);
verifyEqual(t, r.If(end), If, 'RelTol', 1e-5);
end

function testBuildUpTimeMatchesIntegral(t)
% Separating variables: t = integral of d(lambda)/(E - R*If).
g = t.TestData.g;
r = simulateBuildUp(g, g.Rf, g.n0, 5);
target = 1.5;                             % field current [A]
f = @(x) g.Lf*g.b^2./(g.b + x).^2 ./ (openCircuitVoltage(g, x) - (g.Rf + g.Ra)*x);
rising = r.If < 2;
verifyEqual(t, interp1(r.If(rising), r.t(rising), target), integral(f, 0, target), 'RelTol', 1e-4);
end

function testNoBuildUpAboveCriticalResistanceOrWithoutResidual(t)
g = t.TestData.g;
c = criticalValues(g);
r = simulateBuildUp(g, 1.3*c.Rcritical, g.n0, 20);
verifyLessThan(t, r.V(end), 0.2*g.V);
r = simulateBuildUp(g, g.Rf, 0.8*c.nCritical, 20);
verifyLessThan(t, r.V(end), 0.2*g.V);
r = simulateBuildUp(g, g.Rf, g.n0, 5, 0);
verifyEqual(t, r.V(end), 0, 'AbsTol', 1e-12);
end

function testUnknownConnectionIsRejected(t)
verifyError(t, @() terminalVoltage(t.TestData.g, 'delta', 1), 'terminalVoltage:connection');
end

function testSimulinkMatchesOde(t)
assumeTrue(t, license('test', 'Simulink') == 1);
f = t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
file = fullfile(f.Folder, 'build_up_under_test.slx');
g = t.TestData.g;
buildBuildUpModel(file, g, 2);
s = runBuildUpModel(file);
r = simulateBuildUp(g, g.Rf, g.n0, s.t);   % same instants, no interpolation
verifyEqual(t, [s.t(1) s.t(end)], [0 2], 'AbsTol', 1e-9);
verifyEqual(t, s.V, r.V, 'AbsTol', 0.001);
end
