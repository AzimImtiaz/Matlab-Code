function tests = testControlAnalyzer
%TESTCONTROLANALYZER Level-3 Project 01: hand-written analysis against theory
%   and, where installed, against the Control System Toolbox.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.p = servoParameters();
t.TestData.G = plantModel('position', t.TestData.p);
end

% --- Models and block algebra ---------------------------------------------
function testBlockAlgebraMatchesComplexArithmetic(t)
A = makeTf([1 2], [1 3 5]);  B = makeTf(4, [1 7]);  s = 1i*[0.1 1 10] + 0.3;
a = evalTf(A, s);  b = evalTf(B, s);
verifyEqual(t, evalTf(connectTf('series', A, B), s), a.*b, 'RelTol', 1e-12);
verifyEqual(t, evalTf(connectTf('parallel', A, B), s), a + b, 'RelTol', 1e-12);
verifyEqual(t, evalTf(connectTf('feedback', A, B), s), a./(1 + a.*b), 'RelTol', 1e-12);
end

function testServoModelMatchesStateEquations(t)
p = t.TestData.p;  s = 1i*7;
A = [0 1 0; 0 -p.b/p.J p.K/p.J; 0 -p.K/p.L -p.R/p.L];
verifyEqual(t, evalTf(t.TestData.G, s), [1 0 0]/(s*eye(3) - A)*[0; 0; 1/p.L], 'RelTol', 1e-10);
end

function testInvalidModelsAreRejected(t)
verifyError(t, @() makeTf(1, 0), 'makeTf:zeroDenominator');
verifyError(t, @() makeTf([1 0 0], [1 1]), 'makeTf:improper');
verifyError(t, @() plantModel('pump', t.TestData.p), 'plantModel:name');
verifyError(t, @() tunePid('guess', t.TestData.p), 'tunePid:method');
end

function testMasonAgainstMatrixSolution(t)
% Three loops, two of them not touching; the node equations are x = W'x + u.
g = @(k) makeTf(k, 1);
from = [1 2 3 4 5 3 5 2];  to = [2 3 4 5 6 2 4 5];  k = [1 2 3 4 5 -0.6 -0.7 1.5];
edges = struct('from', num2cell(from), 'to', num2cell(to), 'G', arrayfun(g, k, 'UniformOutput', false));
W = zeros(6);  W(sub2ind([6 6], from, to)) = k;
x = (eye(6) - W.')\[1; 0; 0; 0; 0; 0];
[T, info] = masonGain(edges, 1, 6, 0);
verifyEqual(t, T, x(6), 'RelTol', 1e-12);
verifyEqual(t, [numel(info.paths) numel(info.loops)], [2 2]);
end

function testMasonOnServoGraph(t)
p = t.TestData.p;  C = pidTransfer(tunePid('PID', p));  s = 1i*[1 20 300];
T = masonGain(servoGraph(p, C), 1, 7, s);
L = evalTf(C, s).*evalTf(t.TestData.G, s);
verifyEqual(t, T, L./(1 + L), 'RelTol', 1e-10);
end

% --- Time response ----------------------------------------------------------
function testFirstOrderResponse(t)
x = linspace(0, 5, 101);
verifyEqual(t, stepResponse(makeTf(3, [2 1]), x), 3*(1 - exp(-x/2)), 'AbsTol', 1e-12);
end

function testSecondOrderMetrics(t)
z = 0.4;  wn = 5;  x = linspace(0, 8, 80001);
m = stepMetrics(x, stepResponse(makeTf(wn^2, [1 2*z*wn wn^2]), x), 1);
verifyEqual(t, m.overshoot, 100*exp(-pi*z/sqrt(1 - z^2)), 'RelTol', 1e-5);
verifyEqual(t, m.peakTime, pi/(wn*sqrt(1 - z^2)), 'AbsTol', 1e-4);
end

function testStepMetricsAgainstToolbox(t)
assumeToolbox(t);
x = linspace(0, 10, 20001);  G = makeTf([2 6], [1 3 7 6]);
m = stepMetrics(x, stepResponse(G, x), 1);
s = stepinfo(step(tf(G.num, G.den), x), x, 1);
verifyEqual(t, [m.rise m.settling m.overshoot], [s.RiseTime s.SettlingTime s.Overshoot], 'RelTol', 1e-3);
end

% --- Stability --------------------------------------------------------------
function testRouthAgainstRoots(t)
rng(1);
for k = 1:500
    q = [1 randn(1, randi([2 7]))];
    verifyEqual(t, routhTable(q), nnz(real(roots(q)) > 0), mat2str(q, 4));
end
end

function testRouthSpecialCases(t)
[n, ~, note] = routhTable([1 1 2 2 3]);         % zero in the first column
verifyEqual(t, n, 2);  verifyEqual(t, note, 'epsilon');
[n, ~, note] = routhTable(conv([1 0 4], [1 3]));  % poles at +/- 2j
verifyEqual(t, n, 0);  verifyEqual(t, note, 'zero row');
end

function testUltimateGainFourWays(t)
p = t.TestData.p;
[Ku, wu] = ultimateGain(t.TestData.G);
hand = (p.L*p.b + p.R*p.J)*(p.R*p.b + p.K^2)/(p.L*p.J*p.K);
m = loopMargins(t.TestData.G);
verifyEqual(t, Ku, hand, 'RelTol', 1e-7);
verifyEqual(t, wu, sqrt((p.R*p.b + p.K^2)/(p.L*p.J)), 'RelTol', 1e-6);
verifyEqual(t, 10^(m.gm/20), Ku, 'RelTol', 1e-6);
verifyEqual(t, m.wpc, wu, 'RelTol', 1e-6);
end

function testUltimateGainIsInfiniteForSecondOrder(t)
verifyEqual(t, ultimateGain(makeTf(1, [1 1 0])), Inf);
end

function testNyquistCountsUnstablePoles(t)
cases = {makeTf(1, conv([1 1 0], [1 5])), [1 10 29 31 100]
         makeTf([1 1], [1 -2 0]),         [1 3 10]            % unstable open loop
         makeTf(1, [1 0.2 1 0]),          [0.05 0.19 0.21 1]
         makeTf([1 2], [1 0 4 1]),        [0.5 2 8]
         t.TestData.G,                    [5 21 22 32 500]};
for k = 1:size(cases, 1)
    for K = cases{k,2}
        L = connectTf('series', makeTf(K, 1), cases{k,1});
        n = nyquistCount(L);
        verifyEqual(t, n.Z, nnz(real(roots(closedLoopPolynomial(L, 1))) > 0), sprintf('case %d, K = %g', k, K));
    end
end
end

function testNyquistWithPolesOnTheAxis(t)
L = makeTf(2, conv([1 0 9], [1 1]));            % poles at +/- 3j
verifyEqual(t, nyquistCount(L).Z, nnz(real(roots(closedLoopPolynomial(L, 1))) > 0));
end

function testMarginsAgainstToolbox(t)
assumeToolbox(t);
list = {t.TestData.G, makeTf([20 40], [1 6 30 10 0]), makeTf(50, [1 8 17 10])};
for k = 1:numel(list)
    m = loopMargins(list{k});
    [gm, pm, wpc, wgc] = margin(tf(list{k}.num, list{k}.den));
    % margin() itself solves the crossover to about 1e-5, hence the tolerance
    verifyEqual(t, [m.pm m.wgc], [pm wgc], 'RelTol', 1e-4);
    verifyEqual(t, abs(evalTf(list{k}, 1i*m.wgc)), 1, 'AbsTol', 1e-12);
    if isfinite(gm), verifyEqual(t, [m.gm m.wpc], [20*log10(gm) wpc], 'RelTol', 1e-4); end
end
end

function testRootLocus(t)
G = makeTf(1, conv([1 0], conv([1 1], [1 2])));  % textbook example
d = rootLocusData(G, linspace(0, 6, 200));
verifyEqual(t, [d.centroid d.angles], [-1 60 180 300], 'AbsTol', 1e-12);
verifyEqual(t, d.breakaway, -1 + 1/sqrt(3), 'AbsTol', 1e-9);
residual = 1 + d.K(2:end).'.*evalTf(G, d.poles(2:end, :));
verifyLessThan(t, max(abs(residual), [], 'all'), 1e-6);
verifyLessThan(t, max(abs(diff(d.poles)), [], 'all'), 0.3);    % branches stay continuous
end

% --- Design -------------------------------------------------------------------
function testCompensatorsReachTheirMargin(t)
for kind = {'lead', 'lag'}
    C = designCompensator(kind{1}, t.TestData.G, 5, 50);
    verifyEqual(t, loopMargins(connectTf('series', C, t.TestData.G)).pm, 50, 'AbsTol', 1e-3);
    verifyEqual(t, evalTf(C, 0), 5, 'RelTol', 1e-12);          % low-frequency gain kept
end
verifyError(t, @() designCompensator('lead', t.TestData.G, 1e4, 85), 'designCompensator:target');
end

function testZieglerNicholsRules(t)
c = tunePid('PID', t.TestData.p);
[Ku, wu] = ultimateGain(t.TestData.G);
verifyEqual(t, [c.Kp c.Kp/c.Ki c.Kd/c.Kp], [0.6*Ku pi/wu pi/(4*wu)], 'RelTol', 1e-12);
end

function testSimulationMatchesLinearTheory(t)
p = t.TestData.p;  c = tunePid('SIMC', p);
s = servoScenario('small');
r = simulateServo(p, c, s);
G = t.TestData.G;                               % P and I act on the error, D on the output
PI = makeTf([c.Kp c.Ki], [1 0]);  D = makeTf([c.Kd 0], [c.Tf 1]);
inner = connectTf('feedback', G, D);
T = connectTf('feedback', connectTf('series', PI, inner), makeTf(1, 1));
verifyLessThan(t, max(abs(r.u)), p.Vmax);
verifyEqual(t, r.theta, 0.05*stepResponse(T, r.t), 'AbsTol', 1e-7);
end

function testIntegralActionRemovesLoadError(t)
p = t.TestData.p;  s = servoScenario('nominal');  s.tEnd = 3;
PD = simulateServo(p, tunePid('PD', p), s);
PID = simulateServo(p, tunePid('PID', p), s);
verifyEqual(t, 1 - PD.theta(end), 0.1*p.R/p.K/tunePid('PD', p).Kp, 'RelTol', 1e-3);  % V needed / Kp
verifyEqual(t, PID.theta(end), 1, 'AbsTol', 1e-5);
end

function testVoltageLimitIsRespected(t)
p = t.TestData.p;
r = simulateServo(p, tunePid('PID', p), servoScenario('nominal'));
verifyLessThanOrEqual(t, max(abs(r.u)), p.Vmax);
end

function testEnergyBalance(t)
p = t.TestData.p;
r = simulateServo(p, tunePid('PID', p), servoScenario('nominal'));
in = trapz(r.t, r.u.*r.i);
out = trapz(r.t, p.R*r.i.^2 + p.b*r.w.^2 + r.load.*r.w) + p.J*r.w(end)^2/2 + p.L*r.i(end)^2/2;
verifyEqual(t, in, out, 'RelTol', 2e-3);
end

function testOptimiserImprovesAndRespectsLimits(t)
p = t.TestData.p;
limits = struct('Ms', 1.7, 'overshoot', 10, 'noiseGain', 1/p.quantum);
start = tunePid('SIMC', p);
[c, h] = optimisePid(p, start, limits);
verifyLessThan(t, h(2), h(1));
L = connectTf('series', pidTransfer(c), t.TestData.G);
verifyLessThan(t, loopMargins(L).Ms, 1.01*limits.Ms);
verifyLessThan(t, c.Kp + c.Kd/c.Tf, 1.01*limits.noiseGain);
end

function testSimulinkModelAgrees(t)
assumeTrue(t, logical(license('test', 'Simulink')), 'Simulink is not installed.');
f = t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
p = t.TestData.p;  c = tunePid('PID', p);  s = servoScenario('nominal');
file = fullfile(f.Folder, 'servo_under_test.slx');
buildServoModel(file, p, c, s);
mine = simulateServo(p, c, s);
ref = runServoModel(file, mine.t);
verifyEqual(t, mine.theta, ref.theta, 'AbsTol', 2e-4);
verifyEqual(t, mine.i, ref.i, 'AbsTol', 2e-2);
end

function assumeToolbox(t)
assumeTrue(t, logical(license('test', 'Control_Toolbox')), 'Control System Toolbox is not installed.');
end
