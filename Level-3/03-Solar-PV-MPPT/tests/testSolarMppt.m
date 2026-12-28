function tests = testSolarMppt
%TESTSOLARMPPT Level-3 Project 03: PV model, converter and trackers.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.m = fitModule(moduleDatasheet());
t.TestData.b = converterData();
end

% --- PV model -----------------------------------------------------------------
function testFitReproducesDataSheet(t)
m = t.TestData.m;  q = moduleAt(m, 1000, m.Tref);
verifyEqual(t, pvCurrent(q, [0 m.Vmp m.Voc]), [m.Isc m.Imp 0], 'AbsTol', 1e-8);
P = @(V) V*pvCurrent(q, V);
verifyEqual(t, (P(m.Vmp + 1e-3) - P(m.Vmp - 1e-3))/2e-3, 0, 'AbsTol', 1e-4);
end

function testFitAgreesWithPublishedValues(t)
% Villalva et al. (2009) report Rs = 0.221 ohm for this module and n = 1.3
verifyEqual(t, t.TestData.m.Rs, 0.221, 'RelTol', 0.05);
verifyGreaterThan(t, t.TestData.m.Rsh, 100);
end

function testCurrentAgainstFzero(t)
q = moduleAt(t.TestData.m, 640, 318);
for V = [0 12 24 28 30]
    f = @(I) q.Iph - q.I0*(exp((V + I*q.Rs)/q.a) - 1) - (V + I*q.Rs)/q.Rsh - I;
    verifyEqual(t, pvCurrent(q, V), fzero(f, [-20 10]), 'AbsTol', 1e-9);
end
end

function testVoltageInvertsCurrent(t)
q = moduleAt(t.TestData.m, 800, 310);
V = linspace(0, 32, 50);
verifyEqual(t, pvVoltage(q, pvCurrent(q, V)), V, 'AbsTol', 1e-6);
end

function testTemperatureCoefficients(t)
m = t.TestData.m;
c = stringCurve(m, 1000, m.Tref + 30, 20000);
verifyEqual(t, c.Voc, m.Voc + 30*m.Kv, 'AbsTol', 1e-3);
verifyEqual(t, c.I(1), m.Isc + 30*m.Ki, 'RelTol', 1e-4);
end

function testIrradianceBehaviour(t)
m = t.TestData.m;
a = stringCurve(m, 1000, m.Tref);  h = stringCurve(m, 500, m.Tref);
verifyEqual(t, h.I(1)/a.I(1), 0.5, 'RelTol', 1e-6);
verifyEqual(t, h.Voc - a.Voc, -m.n*m.Ns*thermalVoltage(m.Tref)*log(2), 'RelTol', 0.02);
end

function testUniformStringScalesOneModule(t)
m = t.TestData.m;
a = stringCurve(m, 700, 305, 20000);  s = stringCurve(m, [700 700 700 700], 305, 20000);
verifyEqual(t, [s.Voc s.Pmp], 4*[a.Voc a.Pmp], 'RelTol', 1e-5);
verifyNumElements(t, s.peaks, 1);
end

function testShadingCreatesOnePeakPerLevel(t)
m = t.TestData.m;
verifyNumElements(t, stringCurve(m, [1000 1000 500 500], m.Tref).peaks, 2);
verifyNumElements(t, stringCurve(m, [1000 1000 500 200], m.Tref).peaks, 3);
c = stringCurve(m, [1000 1000 500 200], m.Tref);
verifyLessThan(t, c.Pmp, 2*stringCurve(m, 1000, m.Tref).Pmp + 300);
end

% --- Converter -----------------------------------------------------------------
function testAveragedModelMatchesSwitching(t)
m = t.TestData.m;  b = t.TestData.b;
for D = [0.42 0.5]                              % continuous inductor current
    b.D0 = D;
    s = simulateSwitching(m, b, 800, m.Tref, D, 0.06);
    p = struct('G', @(x) 800*ones(1, 4), 'T', @(x) m.Tref, 'tEnd', 0.4);
    a = simulateTracking(m, b, @(s, v, i, q) deal(q.D0, 1), p);
    tail = s.t > 0.05;
    verifyEqual(t, mean(s.v(tail)), a.v(end), 'RelTol', 5e-3);
    verifyEqual(t, mean(s.iL(tail)), a.iL(end), 'RelTol', 5e-3);
    ripple = max(s.iL(tail)) - min(s.iL(tail));
    verifyEqual(t, ripple, a.v(end)*D/(b.L*b.fsw), 'RelTol', 0.05);
end
end

function testConverterPowerBalance(t)
m = t.TestData.m;  b = t.TestData.b;  b.D0 = 0.45;
p = struct('G', @(x) 1000*ones(1, 4), 'T', @(x) m.Tref, 'tEnd', 0.6);
r = simulateTracking(m, b, @(s, v, i, q) deal(q.D0, 1), p);
i = r.iL(end);
loss = i^2*(b.rL + b.D0*b.Ron) + b.Vd*i*(1 - b.D0);
verifyEqual(t, r.P(end), r.Pbus(end) + loss, 'RelTol', 1e-5);
end

% --- Trackers -------------------------------------------------------------------
function testDirectionOfPerturbAndObserve(t)
b = t.TestData.b;
[~, s] = trackPerturb([], 100, 7, b);
left = trackPerturb(s, 101, 7, b);              % power and voltage rose: go on
verifyEqual(t, left, s.D - b.dD, 'AbsTol', 1e-12);
right = trackPerturb(s, 101, 6, b);             % power fell: turn back
verifyEqual(t, right, s.D + b.dD, 'AbsTol', 1e-12);
end

function testIncrementalConductanceHoldsAtMaximum(t)
b = t.TestData.b;  s = struct('D', 0.4, 'v', 100, 'i', 7, 'held', 0);
verifyEqual(t, trackIncremental(s, 101, 7 - 7/100, b), 0.4);
verifyLessThan(t, trackIncremental(s, 101, 7, b), 0.4);        % current source region
verifyGreaterThan(t, trackIncremental(s, 101, 6.5, b), 0.4);   % voltage source region
end

function testDutyCycleStaysInRange(t)
b = t.TestData.b;
for f = {@trackPerturb, @trackIncremental, @trackSwarm}
    s = [];  rng(1);
    for k = 1:300
        [D, s] = f{1}(s, 130*rand, 8*rand, b);
        verifyTrue(t, D >= b.range(1) && D <= b.range(2));
    end
end
end

function testAllTrackersFindUniformMaximum(t)
m = t.TestData.m;  b = t.TestData.b;
for f = {@trackPerturb, @trackIncremental, @trackSwarm}
    for G = [300 1000]
        r = simulateTracking(m, b, f{1}, struct('G', @(x) G*ones(1, 4), 'T', @(x) m.Tref, 'tEnd', 2));
        verifyGreaterThan(t, trackingMetrics(r, b, 0, 2).final, 98, func2str(f{1}));
        verifyLessThanOrEqual(t, max(r.P), max(r.Pmax)*(1 + 1e-6));     % never above the maximum
    end
end
end

function testSwarmFindsGlobalPeak(t)
m = t.TestData.m;  b = t.TestData.b;  p = irradianceProfile('shading');
local_ = trackingMetrics(simulateTracking(m, b, @trackPerturb, p), b, 1.5, 4.5);
global_ = trackingMetrics(simulateTracking(m, b, @trackSwarm, p), b, 1.5, 4.5);
verifyGreaterThan(t, global_.final, 98);
verifyLessThan(t, local_.final, 95);            % P&O stays at a local maximum
end

function testRunsAreReproducible(t)
m = t.TestData.m;  b = t.TestData.b;  p = irradianceProfile('shading');  p.tEnd = 2;
a = simulateTracking(m, b, @trackSwarm, p);  c = simulateTracking(m, b, @trackSwarm, p);
verifyEqual(t, a.P, c.P);
end

function testSimulinkModelAgrees(t)
assumeTrue(t, logical(license('test', 'Simulink')), 'Simulink is not installed.');
f = t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
m = t.TestData.m;  b = t.TestData.b;
file = fullfile(f.Folder, 'mppt_under_test.slx');
buildTrackingModel(file, m, b, 1);
ref = runTrackingModel(file);
r = simulateTracking(m, b, @trackPerturb, struct('G', @(x) 1000*ones(1, 4), 'T', @(x) m.Tref, 'tEnd', 1));
[x, k] = unique(ref.t);
energy = trapz(x, ref.P(k));
verifyEqual(t, trapz(r.t, r.P), energy, 'RelTol', 5e-3);
end

function testInvalidInputs(t)
verifyError(t, @() moduleAt(t.TestData.m, -1, 300), 'MATLAB:validators:mustBeNonnegative');
verifyError(t, @() irradianceProfile('storm'), 'irradianceProfile:name');
end

function testTrackersLeaveOpenCircuit(t)
% At open circuit dV = dI = 0. Rounding errors must not decide.
b = t.TestData.b;  s = struct('D', 0.3, 'v', 131.6, 'i', 0, 'held', 0, 'P', 0);
verifyEqual(t, trackIncremental(s, 131.6, 0, b), 0.3 + b.dD, 'AbsTol', 1e-12);
verifyEqual(t, trackPerturb(s, 131.6 + 1e-12, 1e-12, b), 0.3 + b.dD, 'AbsTol', 1e-12);
end
