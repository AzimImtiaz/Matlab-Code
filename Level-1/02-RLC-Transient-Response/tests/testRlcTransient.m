function tests = testRlcTransient
%TESTRLCTRANSIENT Checks for Project 02 against theory and numerical solutions.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function testRcAtOneTimeConstant(t)
[v, i] = rcResponse(1e3, 1e-6, 10, 0, 1e-3);
verifyEqual(t, v, 10*(1 - exp(-1)), 'RelTol', 1e-12);
verifyEqual(t, i, 0.01*exp(-1), 'RelTol', 1e-12);
verifyEqual(t, rcResponse(1e3, 1e-6, 0, 10, 1e-3), 10*exp(-1), 'RelTol', 1e-12);
end

function testRlLimits(t)
[i, v] = rlResponse(100, 0.1, 10, 0, [0 1]);
verifyEqual(t, i, [0 0.1], 'AbsTol', 1e-12);
verifyEqual(t, v, [10 0], 'AbsTol', 1e-12);
end

function testDampingClassification(t)
types = arrayfun(@(R) string(rlcParameters(R, 10e-3, 1e-6, 'series').type), [0 40 200 500]);
verifyEqual(t, types, ["undamped" "underdamped" "critically damped" "overdamped"]);
p = rlcParameters(50, 10e-3, 1e-6, 'parallel');
verifyEqual(t, p.type, 'critically damped');
verifyEqual(t, p.omega0, 1e4, 'RelTol', 1e-12);
end

function testRootsSatisfyCharacteristicEquation(t)
for R = [40 200 500]
    p = rlcParameters(R, 10e-3, 1e-6, 'series');
    residual = p.roots.^2 + 2*p.alpha*p.roots + p.omega0^2;
    verifyEqual(t, abs(residual)/p.omega0^2, [0 0], 'AbsTol', 1e-12);
end
end

function testInitialConditions(t)
for R = [40 200 500]
    [v, i] = seriesRlcResponse(R, 10e-3, 1e-6, 10, 3, 0.02, 0);
    verifyEqual(t, [v i], [3 0.02], 'RelTol', 1e-9);
    [iL, vp] = parallelRlcResponse(R, 10e-3, 1e-6, 0.1, 0.02, 3, 0);
    verifyEqual(t, [iL vp], [0.02 3], 'RelTol', 1e-9);
end
end

function testAnalyticalAgainstOde45(t)
% ode45 is used only as an independent reference.
L = 10e-3; C = 1e-6; Vs = 10; time = linspace(0, 2e-3, 101);
opt = odeset('RelTol', 1e-10, 'AbsTol', 1e-12);
for R = [40 200 500]
    [~, x] = ode45(@(~,x) [x(2)/C; (Vs - R*x(2) - x(1))/L], time, [2; 0.01], opt);
    [v, i] = seriesRlcResponse(R, L, C, Vs, 2, 0.01, time);
    verifyEqual(t, v(:), x(:,1), 'AbsTol', 1e-7);
    verifyEqual(t, i(:), x(:,2), 'AbsTol', 1e-9);
end
end

function testOvershootFormula(t)
v = seriesRlcResponse(40, 10e-3, 1e-6, 10, 0, 0, linspace(0, 1e-3, 100001));
verifyEqual(t, max(v)/10 - 1, exp(-pi*0.2/sqrt(0.96)), 'AbsTol', 1e-7);
end

function testUndampedEnergyIsConstant(t)
L = 10e-3; C = 1e-6;
[v, i] = seriesRlcResponse(0, L, C, 0, 10, 0, linspace(0, 5e-3, 500));
energy = 0.5*C*v.^2 + 0.5*L*i.^2;
verifyEqual(t, energy, 5e-5*ones(size(energy)), 'RelTol', 1e-10);
end

function testNearCriticalIsContinuous(t)
time = linspace(0, 2e-3, 200);
exact = seriesRlcResponse(200, 10e-3, 1e-6, 10, 0, 0, time);
for R = 200*(1 + [-1e-5 -1e-7 1e-7 1e-5])
    verifyEqual(t, seriesRlcResponse(R, 10e-3, 1e-6, 10, 0, 0, time), exact, 'AbsTol', 1e-3);
end
end

function testRk4Order(t)
f = @(~,x) -x;
e = zeros(1,2);
for k = 1:2
    x = rk4Solve(f, linspace(0, 1, 10*k + 1), 1);
    e(k) = abs(x(end) - exp(-1));
end
verifyEqual(t, log2(e(1)/e(2)), 4, 'AbsTol', 0.15);
end

function testSimulinkModel(t)
assumeTrue(t, license('test', 'Simulink') && ~isempty(ver('simulink')), 'Simulink not available');
time = linspace(0, 2e-3, 201);
[v, i] = simulateRlcModel(40, 10e-3, 1e-6, 10, 2, 0.01, time);
[vE, iE] = seriesRlcResponse(40, 10e-3, 1e-6, 10, 2, 0.01, time);
verifyEqual(t, v, vE, 'AbsTol', 1e-4);
verifyEqual(t, i, iE, 'AbsTol', 1e-6);
end

function testInvalidInputs(t)
verifyError(t, @() rcResponse(-1, 1e-6, 1, 0, 0), 'MATLAB:validators:mustBePositive');
verifyError(t, @() rlResponse(1, 0, 1, 0, 0), 'MATLAB:validators:mustBePositive');
verifyError(t, @() rlcParameters(0, 1, 1, 'parallel'), 'Rlc:shortCircuit');
verifyError(t, @() rlcParameters(1, 1, 1, 'delta'), 'MATLAB:validators:mustBeMember');
verifyError(t, @() rk4Solve(@(~,x) x, [0 0], 1), 'Rlc:badTime');
end
