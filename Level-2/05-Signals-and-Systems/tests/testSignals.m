function tests = testSignals
%TESTSIGNALS Level-2 Project 05 against closed forms and between methods.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
[t.TestData.num, t.TestData.den] = butterworthSection(150);
end

function testConvolutionMatchesClosedForm(t)
% exp(-at) * exp(-bt) = (exp(-at) - exp(-bt))/(b - a)
dt = 1e-3;  x = 0:dt:5;  a = 1;  b = 3;
exact = (exp(-a*x) - exp(-b*x))/(b - a);
d = convolveSignals(exp(-a*x), exp(-b*x), dt, 'direct');
f = convolveSignals(exp(-a*x), exp(-b*x), dt, 'fft');
verifyEqual(t, d, exact, 'AbsTol', 1e-6);
verifyEqual(t, f, d, 'AbsTol', 1e-12);
verifyEqual(t, d, dt*(first(conv(exp(-a*x), exp(-b*x)), numel(x)) ...
    - (exp(-a*x) + exp(-b*x))/2), 'AbsTol', 1e-12);        % MATLAB's conv
end

function testConvolutionErrorIsSecondOrder(t)
e = zeros(1, 2);
for k = 1:2
    dt = 0.02/k;  x = 0:dt:4;
    y = convolveSignals(exp(-x), exp(-3*x), dt, 'direct');
    e(k) = max(abs(y - (exp(-x) - exp(-3*x))/2));
end
verifyEqual(t, e(1)/e(2), 4, 'RelTol', 0.02);
end

function testInverseLaplaceMatchesClosedForm(t)
wc = 2*pi*150;  x = linspace(0, 0.02, 300);
h = sqrt(2)*wc*exp(-wc*x/sqrt(2)).*sin(wc*x/sqrt(2));
verifyEqual(t, inverseLaplace(t.TestData.num, t.TestData.den, x), h, 'AbsTol', 1e-9*wc);
end

function testInverseLaplaceAgreesWithResidue(t)
num = [2 5 1];  den = conv([1 4], [1 2 10]);
[r, p] = residue(num, den);
x = linspace(0, 3, 50);
verifyEqual(t, inverseLaplace(num, den, x), real(r.'*exp(p*x)), 'AbsTol', 1e-10);
end

function testInitialAndFinalValueTheorems(t)
den = conv([1 0], t.TestData.den);                         % step response
y = inverseLaplace(t.TestData.num, den, [0 1]);
verifyEqual(t, y, [0 1], 'AbsTol', 1e-9);
end

function testInvalidLaplaceInputsAreRejected(t)
verifyError(t, @() inverseLaplace([1 0 0], [1 2 5], 0), 'inverseLaplace:improper');
verifyError(t, @() inverseLaplace(1, [1 2 1], 0), 'inverseLaplace:repeatedPoles');
end

function testFrequencyResponseIsTransformOfImpulseResponse(t)
x = linspace(0, 0.05, 20001);  f = [0 50 150 400 1000];
h = inverseLaplace(t.TestData.num, t.TestData.den, x);
H = frequencyResponse(t.TestData.num, t.TestData.den, f);
verifyEqual(t, fourierTransform(h, x, f), H, 'AbsTol', 1e-5);
verifyEqual(t, abs(H(3)), 1/sqrt(2), 'RelTol', 1e-12);
end

function testParsevalForImpulseResponse(t)
% Both energies have the closed form wc/(2*sqrt(2)).
wc = 2*pi*150;
hTime = integral(@(x) inverseLaplace(t.TestData.num, t.TestData.den, x).^2, 0, 0.1, 'RelTol', 1e-10);
hFreq = 2*integral(@(f) abs(frequencyResponse(t.TestData.num, t.TestData.den, f)).^2, 0, Inf);
verifyEqual(t, [hTime hFreq], wc/(2*sqrt(2))*[1 1], 'RelTol', 1e-6);
end

function testAliasedToneHasIdenticalSamples(t)
fs = 500;  n = 0:99;
verifyEqual(t, aliasFrequency([70 250 430 570 1000], fs), [70 250 70 70 0]);
verifyEqual(t, cos(2*pi*430*n/fs), cos(2*pi*aliasFrequency(430, fs)*n/fs), 'AbsTol', 1e-10);
end

function testReconstruction(t)
fs = 500;  ts = -2:1/fs:2;
s = @(x) cos(2*pi*40*x) + 0.5*sin(2*pi*90*x);
x = linspace(-0.05, 0.05, 301);
verifyEqual(t, reconstruct(ts, s(ts), x, 'sinc'), s(x), 'AbsTol', 2e-3);
verifyEqual(t, reconstruct(ts, s(ts), ts(900:1100), 'sinc'), s(ts(900:1100)), 'AbsTol', 1e-9);
end

function testZeroOrderHoldDroop(t)
% The hold multiplies a tone by sinc(f/fs).
fs = 500;  f = 90;  x = (0:49999)/250000;
y = reconstruct(0:1/fs:0.2, sin(2*pi*f*(0:1/fs:0.2)), x, 'hold');
verifyEqual(t, toneAmplitude(y, x, f), sin(pi*f/fs)/(pi*f/fs), 'RelTol', 1e-3);
end

function testSamplingRateMeetsItsLimit(t)
fc = 150;  fb = 100;
fs = requiredSamplingRate(fc, fb, 0.01);
H = abs(frequencyResponse(t.TestData.num, t.TestData.den, [fs - fb, fb]));
verifyEqual(t, H(1)/H(2), 0.01, 'RelTol', 1e-9);
verifyEqual(t, aliasFrequency(fs - fb, fs), fb, 'RelTol', 1e-12);
end

function testLtiClassification(t)
x = linspace(0, 1, 2001);  dt = x(2);
result = @(s) struct2array(checkLTI(s, x));
verifyEqual(t, result(@(u, s) convolveSignals(u, exp(-20*s), dt, 'fft')), [true true]);
verifyEqual(t, result(@(u, s) u.^2), [false true]);
verifyEqual(t, result(@(u, s) u.*cos(2*pi*5*s)), [true false]);
verifyEqual(t, result(@(u, s) u.*s + 1), [false false]);
end

function y = first(x, n)
y = x(1:n);
end
