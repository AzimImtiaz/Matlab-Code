function tests = testAcAnalyzer
%TESTACANALYZER Checks for Project 03.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function testThreeFourFiveTriangle(t)
Z = 3 + 4j;
p = acPower(100, 100/Z);
verifyEqual(t, [p.P p.Q p.apparent p.pf], [1200 1600 2000 0.6], 'RelTol', 1e-12);
verifyEqual(t, p.direction, 'lagging');
verifyEqual(t, acPower(100, 100/conj(Z)).direction, 'leading');
verifyEqual(t, acPower(100, 5).direction, 'unity');
end

function testImpedanceComponents(t)
f = 50; w = 2*pi*f;
verifyEqual(t, seriesImpedance(0, 0.1, Inf, f), 1j*w*0.1, 'AbsTol', 1e-12);
verifyEqual(t, seriesImpedance(0, 0, 1e-6, f), 1/(1j*w*1e-6), 'RelTol', 1e-12);
verifyEqual(t, parallelImpedance(10, Inf, 0, f), 10, 'AbsTol', 1e-12);
verifyEqual(t, parallelImpedance(100, 0.2, 20e-6, f), ...
    1/(1/100 + 1/(1j*w*0.2) + 1j*w*20e-6), 'RelTol', 1e-12);
end

function testRmsAndAveragePower(t)
time = (0:999)/1000/50;
V = 230; I = 5*exp(-1j*pi/6);
v = sinusoid(V, 50, time); i = sinusoid(I, 50, time);
verifyEqual(t, waveformRms(v), 230, 'RelTol', 1e-12);
verifyEqual(t, max(v), 230*sqrt(2), 'RelTol', 1e-12);
verifyEqual(t, mean(v.*i), acPower(V, I).P, 'RelTol', 1e-12);
end

function testResonanceDefinition(t)
r = resonance(10, 10e-3, 1e-6, 'series');
verifyEqual(t, imag(seriesImpedance(10, 10e-3, 1e-6, r.f0)), 0, 'AbsTol', 1e-9);
verifyEqual(t, r.Q, 10, 'RelTol', 1e-12);
Zhalf = abs(seriesImpedance(10, 10e-3, 1e-6, [r.f1 r.f2]));
verifyEqual(t, Zhalf, 10*sqrt(2)*[1 1], 'RelTol', 1e-10);
q = resonance(1000, 10e-3, 1e-6, 'parallel');
Zp = abs(parallelImpedance(1000, 10e-3, 1e-6, [q.f0 q.f1 q.f2]));
verifyEqual(t, Zp, 1000*[1 1/sqrt(2) 1/sqrt(2)], 'RelTol', 1e-10);
end

function testBandwidthFromCurve(t)
f = linspace(1000, 2500, 50001);
r = resonance(10, 10e-3, 1e-6, 'series');
[f1, f2] = measureBandwidth(f, abs(1./seriesImpedance(10, 10e-3, 1e-6, f)));
verifyEqual(t, [f1 f2], [r.f1 r.f2], 'AbsTol', 0.01);
end

function testExistingFilterBandwidths(t)
verifyEqual(t, resonance(64, 0.0254, 2.4347e-10, 'series').BW, 401.0, 'AbsTol', 0.1);
verifyEqual(t, resonance(64, 0.01273, 4.8579e-10, 'series').BW, 800.2, 'AbsTol', 0.1);
end

function testPowerFactorCorrection(t)
P = 2000; V = 230; f = 50;
C = correctionCapacitor(P, 0.7, 0.95, V, f);
I = P/(V*0.7)*exp(-1j*acos(0.7)) + V*1j*2*pi*f*C;
r = acPower(V, I);
verifyEqual(t, r.pf, 0.95, 'RelTol', 1e-12);
verifyEqual(t, r.P, P, 'RelTol', 1e-12);
verifyEqual(t, correctionCapacitor(P, 0.8, 0.8, V, f), 0, 'AbsTol', 1e-15);
end

function testInvalidInputs(t)
verifyError(t, @() seriesImpedance(-1, 0, 1, 50), 'MATLAB:validators:mustBeNonnegative');
verifyError(t, @() seriesImpedance(1, 0, 1, 0), 'MATLAB:validators:mustBePositive');
verifyError(t, @() acPower(0, 1), 'AcAnalyzer:zeroPower');
verifyError(t, @() correctionCapacitor(100, 0.9, 0.8, 230, 50), 'AcAnalyzer:badTarget');
verifyError(t, @() measureBandwidth(1:3, [1 1 1]), 'AcAnalyzer:rangeTooNarrow');
end
