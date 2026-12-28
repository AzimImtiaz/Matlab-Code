function tests = testAmSystem
%TESTAMSYSTEM Level-2 Project 06 against modulation and noise theory.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
p = systemParameters();
t.TestData.p = p;
t.TestData.t = (0:0.1*p.fs-1)/p.fs;             % 0.1 s: whole cycles
t.TestData.m = testMessage(p, t.TestData.t);
end

function testToneSpectrum(t)
% One tone: carrier 1 and two sidebands of mu/2.
p = t.TestData.p;  x = t.TestData.t;
[f, A] = amplitudeSpectrum(modulate('AM', cos(2*pi*1000*x), x, p.fc, 0.8), p.fs);
at = @(f0) A(abs(f - f0) < 1);
verifyEqual(t, [at(19e3) at(20e3) at(21e3)], [0.4 1 0.4], 'AbsTol', 1e-10);
verifyEqual(t, sum(A > 1e-9), 3);
end

function testTonePowerAndEfficiency(t)
p = t.TestData.p;  x = t.TestData.t;  mu = 0.8;
m = cos(2*pi*1000*x);
s = modulate('AM', m, x, p.fc, mu);
verifyEqual(t, mean(s.^2), 0.5*(1 + mu^2/2), 'RelTol', 1e-10);
verifyEqual(t, figureOfMerit('AM', m, mu), mu^2/(2 + mu^2), 'RelTol', 1e-10);
end

function testHilbertTransform(t)
x = t.TestData.t;
verifyEqual(t, hilbertTransform(cos(2*pi*700*x)), sin(2*pi*700*x), 'AbsTol', 1e-10);
end

function testSsbOccupiesHalfTheBand(t)
p = t.TestData.p;
[f, A] = amplitudeSpectrum(modulate('SSB', t.TestData.m, t.TestData.t, p.fc, 1), p.fs);
used = f(A > 1e-9);
verifyEqual(t, [min(used) max(used)], p.fc + [400 2700], 'AbsTol', 1);
end

function testDetectorsRecoverTheMessage(t)
p = t.TestData.p;  x = t.TestData.t;  m = t.TestData.m;
for type = {'DSB', 'SSB'}
    y = coherentDetector(modulate(type{1}, m, x, p.fc, 1), x, p, 0);
    verifyEqual(t, y, m, 'AbsTol', 1e-9);
end
y = envelopeDetector(modulate('AM', m, x, p.fc, p.mu), p);
verifyEqual(t, y, p.mu*m, 'AbsTol', 1e-9);
end

function testEffectOfCarrierPhaseError(t)
% DSB: gain cos(phi). SSB: same power, but the message is phase shifted.
p = t.TestData.p;  x = t.TestData.t;  m = t.TestData.m;  phi = pi/3;
y = coherentDetector(modulate('DSB', m, x, p.fc, 1), x, p, phi);
verifyEqual(t, y, cos(phi)*m, 'AbsTol', 1e-9);
y = coherentDetector(modulate('SSB', m, x, p.fc, 1), x, p, phi);
verifyEqual(t, y, cos(phi)*m + sin(phi)*hilbertTransform(m), 'AbsTol', 1e-9);
end

function testOvermodulationDefeatsEnvelopeDetector(t)
p = t.TestData.p;  x = t.TestData.t;  m = cos(2*pi*1000*x);
clean = envelopeDetector(modulate('AM', m, x, p.fc, 0.9), p);
over  = envelopeDetector(modulate('AM', m, x, p.fc, 1.5), p);
verifyGreaterThan(t, measureSNR(clean, m), 1e6);
verifyLessThan(t, measureSNR(over, m), 100);
end

function testDiagonalClippingLimit(t)
% Just below the limit an exponential from any envelope point stays under
% the envelope; 30 % above the limit it does not.
mu = 0.8;  fm = 1000;  a = @(x) 1 + mu*cos(2*pi*fm*x);
RC = largestTimeConstant(fm, mu);
x0 = linspace(0, 1/fm, 400);  d = 1e-6;
slope = @(RC) max(a(x0)*exp(-d/RC) - a(x0 + d));        % > 0 means diode stays off
verifyLessThanOrEqual(t, slope(0.98*RC), 0);
verifyGreaterThan(t, slope(1.3*RC), 0);
end

function testNoisePerformanceMatchesTheory(t)
p = t.TestData.p;
rng(1);  x = (0:p.fs-1)/p.fs;  m = testMessage(p, x);   % 1 s
cases = {'DSB', 'coherent'; 'SSB', 'coherent'; 'AM', 'envelope'};
for k = 1:3
    snr = simulateLink(cases{k,1}, cases{k,2}, p, m, x, 30);
    theory = 30 + 10*log10(figureOfMerit(cases{k,1}, m, p.mu));
    verifyEqual(t, 10*log10(snr), theory, 'AbsTol', 0.3);
end
end

function testEnvelopeDetectorHasThreshold(t)
p = t.TestData.p;
rng(2);  x = (0:p.fs-1)/p.fs;  m = testMessage(p, x);
env = simulateLink('AM', 'envelope', p, m, x, 0);
coh = simulateLink('AM', 'coherent', p, m, x, 0);
verifyLessThan(t, 10*log10(env/coh), -1);
verifyEqual(t, 10*log10(coh), 10*log10(figureOfMerit('AM', m, p.mu)), 'AbsTol', 0.6);
end
