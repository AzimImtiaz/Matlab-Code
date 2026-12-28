function tests = testFourier
%TESTFOURIER Checks for Project 06.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.types = {'square', 'sawtooth', 'triangle', 'halfwave', 'fullwave'};
end

function testWaveValues(t)
u = [0.125 0.25 0.375 0.75];
verifyEqual(t, periodicWave('square', u, 1, 2), [2 2 2 -2]);
verifyEqual(t, periodicWave('sawtooth', u, 1, 2), [0.5 1 1.5 -1], 'AbsTol', 1e-12);
verifyEqual(t, periodicWave('triangle', u, 1, 2), [1 0 -1 0], 'AbsTol', 1e-12);
verifyEqual(t, periodicWave('halfwave', [0.25 0.75], 1, 2), [2 0], 'AbsTol', 1e-12);
verifyEqual(t, periodicWave('fullwave', [0.25 0.75], 1, 2), [2 2], 'AbsTol', 1e-12);
end

function testWavesArePeriodic(t)
u = 0.05:0.1:0.95;
for k = 1:5
    w = @(x) periodicWave(t.TestData.types{k}, x, 1, 1);
    verifyEqual(t, w(u - 3), w(u), 'AbsTol', 1e-12);
end
end

function testNumericalAgainstAnalytic(t)
for k = 1:5
    type = t.TestData.types{k};
    [a0, a, b] = fourierCoefficients(@(x) periodicWave(type, x, 0.02, 3), 0.02, 20);
    [e0, ea, eb] = analyticCoefficients(type, 20, 3);
    verifyEqual(t, [a0 a b], [e0 ea eb], 'AbsTol', 1e-4, type);
end
end

function testKnownTrigonometricSignal(t)
f = @(x) 2 + 3*cos(2*pi*x) - 4*sin(6*pi*x);
[a0, a, b] = fourierCoefficients(f, 1, 4);
verifyEqual(t, a0, 2, 'AbsTol', 1e-12);
verifyEqual(t, a, [3 0 0 0], 'AbsTol', 1e-12);
verifyEqual(t, b, [0 0 -4 0], 'AbsTol', 1e-12);
x = linspace(0, 1, 50);
verifyEqual(t, reconstructSignal(a0, a, b, 1, x), f(x), 'AbsTol', 1e-11);
end

function testParsevalErrorMatchesDirectError(t)
M = 40000; x = ((0:M-1) + 0.5)/M;
[a0, a, b] = analyticCoefficients('square', 15, 1);
e = partialSumRmse(1, a0, a, b);
direct = sqrt(mean((periodicWave('square', x, 1, 1) - reconstructSignal(a0, a, b, 1, x)).^2));
verifyEqual(t, e(end), direct, 'RelTol', 1e-4);
verifyTrue(t, all(diff(e) <= 0));
end

function testJumpConvergesToMidpoint(t)
[a0, a, b] = analyticCoefficients('square', 99, 1);
verifyEqual(t, reconstructSignal(a0, a, b, 1, 0.5), 0, 'AbsTol', 1e-10);
end

function testGibbsOvershoot(t)
[a0, a, b] = analyticCoefficients('square', 199, 1);
peak = max(reconstructSignal(a0, a, b, 1, linspace(0, 0.02, 20001)));
verifyEqual(t, peak, 1.17898, 'AbsTol', 1e-3);
end

function testDftAgainstFft(t)
x = cos(0.3*(0:98)) + 0.2*(0:98)/99;
for N = [98 99]                                  % even and odd lengths
    [f, amp] = dftSpectrum(x(1:N), 1000);
    X = abs(fft(x(1:N)))/N;
    expected = 2*X(1:floor(N/2)+1);
    expected(1) = X(1);
    if mod(N,2) == 0, expected(end) = X(N/2+1); end
    verifyEqual(t, amp, expected, 'AbsTol', 1e-11);
    verifyEqual(t, f(2), 1000/N, 'RelTol', 1e-12);
end
end

function testInvalidInputs(t)
verifyError(t, @() periodicWave('noise', 0, 1, 1), 'Fourier:unknownWave');
verifyError(t, @() periodicWave('square', 0, 0, 1), 'MATLAB:validators:mustBePositive');
verifyError(t, @() fourierCoefficients(@sin, 1, 100, 500), 'Fourier:tooFewSamples');
verifyError(t, @() reconstructSignal(0, [1 2], 1, 1, 0), 'Fourier:sizeMismatch');
end
