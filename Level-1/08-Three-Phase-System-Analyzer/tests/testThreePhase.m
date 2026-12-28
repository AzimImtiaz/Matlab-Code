function tests = testThreePhase
%TESTTHREEPHASE Checks for Project 08.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.V = phaseVoltages(400);
end

function testSourceVoltages(t)
V = t.TestData.V; L = lineVoltages(V);
verifyEqual(t, abs(V), 400/sqrt(3)*[1;1;1], 'RelTol', 1e-12);
verifyEqual(t, abs(L), 400*[1;1;1], 'RelTol', 1e-12);
verifyEqual(t, rad2deg(angle(L(1)/V(1))), 30, 'AbsTol', 1e-10);
verifyEqual(t, sum(V), 0, 'AbsTol', 1e-10);
R = phaseVoltages(400, 'acb');
verifyEqual(t, R([2 3]), V([3 2]), 'AbsTol', 1e-10);
end

function testBalancedStarByHand(t)
s = solveStar(t.TestData.V, (10+7.5j)*[1;1;1]);    % |Z| = 12.5, pf = 0.8
verifyEqual(t, abs(s.lineCurrent), 400/sqrt(3)/12.5*[1;1;1], 'RelTol', 1e-12);
verifyEqual(t, s.S, 10240 + 7680j, 'RelTol', 1e-12);
verifyEqual(t, s.Vn, 0, 'AbsTol', 1e-10);
end

function testBalancedDeltaByHand(t)
d = solveDelta(t.TestData.V, (10+7.5j)*[1;1;1]);
verifyEqual(t, abs(d.phaseCurrent), 32*[1;1;1], 'RelTol', 1e-12);
verifyEqual(t, abs(d.lineCurrent), 32*sqrt(3)*[1;1;1], 'RelTol', 1e-12);
verifyEqual(t, d.S, 3*(10240 + 7680j), 'RelTol', 1e-12);
verifyEqual(t, rad2deg(angle(d.lineCurrent(1)/d.phaseCurrent(1))), -30, 'AbsTol', 1e-10);
end

function testStarDeltaEquivalence(t)
d = solveDelta(t.TestData.V, [30; 30; 30]);
s = solveStar(t.TestData.V, [10; 10; 10]);
verifyEqual(t, d.lineCurrent, s.lineCurrent, 'AbsTol', 1e-10);
end

function testUnbalancedKcl(t)
Z = [10; 20; 10+10j];
three = solveStar(t.TestData.V, Z, Inf);
verifyEqual(t, three.neutralCurrent, 0, 'AbsTol', 1e-10);
wire = solveStar(t.TestData.V, Z, 0.5);
verifyEqual(t, wire.neutralCurrent, wire.Vn/0.5, 'RelTol', 1e-10);
end

function testNeutralLimits(t)
Z = [10; 20; 10+10j]; V = t.TestData.V;
verifyEqual(t, solveStar(V, Z, 1e-9).phaseCurrent, solveStar(V, Z, 0).phaseCurrent, 'RelTol', 1e-6);
verifyEqual(t, solveStar(V, Z, 1e12).phaseCurrent, solveStar(V, Z, Inf).phaseCurrent, 'RelTol', 1e-6);
end

function testPowerBalance(t)
V = t.TestData.V; Z = [10; 20; 10+10j];
s = solveStar(V, Z, Inf);
verifyEqual(t, sum(V .* conj(s.lineCurrent)), s.S, 'RelTol', 1e-12);  % source = load
verifyEqual(t, real(s.S), sum(abs(s.phaseCurrent).^2 .* real(Z)), 'RelTol', 1e-12);
d = solveDelta(V, Z);
verifyEqual(t, twoWattmeter(V, s.lineCurrent), real(s.S), 'RelTol', 1e-10);
verifyEqual(t, twoWattmeter(V, d.lineCurrent), real(d.S), 'RelTol', 1e-10);
end

function testWattmetersAtHalfPowerFactor(t)
s = solveStar(t.TestData.V, 10*exp(1j*pi/3)*[1;1;1]);   % one meter reads zero at pf 0.5
[P, W1, W2] = twoWattmeter(t.TestData.V, s.lineCurrent);
verifyEqual(t, min(abs([W1 W2])), 0, 'AbsTol', 1e-9*P);
end

function testInvalidInputs(t)
V = t.TestData.V;
verifyError(t, @() phaseVoltages(-400), 'MATLAB:validators:mustBePositive');
verifyError(t, @() phaseVoltages(400, 'cab'), 'MATLAB:validators:mustBeMember');
verifyError(t, @() solveStar(V, [0; 1; 1]), 'MATLAB:validators:mustBeNonzero');
s = solveStar(V, [10; 20; 30], 0);
verifyError(t, @() twoWattmeter(V, s.lineCurrent), 'ThreePhase:neutralCurrent');
end
