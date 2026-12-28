function tests = testActiveFilters
%TESTACTIVEFILTERS Level-2 Project 10 against theory, filter tables and LTspice.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.lt = fullfile(root, 'ltspice');
t.TestData.spec = filterSpec();
end

function testClosedLoopBandwidth(t)
a = opAmp('741');
for G = [1 10 100]
    f = a.GBW/G*(1 + G/a.A0);                   % exact 3 dB frequency
    verifyEqual(t, abs(closedLoopGain(a, G, f)), G/(1 + G/a.A0)/sqrt(2), 'RelTol', 1e-10);
end
verifyError(t, @() opAmp('x'), 'opAmp:name');
end

function testSmallAndLargeSteps(t)
a = opAmp('741');
tau = 1/(2*pi*a.GBW);
x = linspace(0, 5*tau, 21).';                   % 1 mV: linear, time constant tau
verifyEqual(t, follower(a, @(q) 1e-3*(q > 0), x), 1e-3*(1 - exp(-x/tau)), 'AbsTol', 1e-6);
x = [0; 5e-6; 10e-6];                           % 10 V: ramp at the slew rate
v = follower(a, @(q) 10*(q > 0), x);
verifyEqual(t, (v(3) - v(2))/5e-6, a.SR, 'RelTol', 1e-4);
end

function testSlewingOutputIsTriangle(t)
% Far above the full-power bandwidth: peak SR/(4*f).
a = opAmp('741');  f = 50e3;
x = linspace(0, 40/f, 8001).';
v = follower(a, @(q) 10*sin(2*pi*f*q), x);
last = v(x > 36/f);
verifyEqual(t, (max(last) - min(last))/2, a.SR/(4*f), 'RelTol', 0.03);
end

function testButterworthTable(t)
% Standard fourth- and fifth-order values.
s = filterSections('butterworth', 4, t.TestData.spec);
verifyEqual(t, [s.Q], [0.5412 1.3066], 'AbsTol', 5e-5);
s = filterSections('butterworth', 5, t.TestData.spec);
verifyEqual(t, [s.Q], [0.5 0.6180 1.6180], 'AbsTol', 5e-5);
verifyEqual(t, [s.first], [true false false]);
end

function testChebyshevEqualsPolynomial(t)
spec = t.TestData.spec;
f = linspace(10, 3e4, 500);
for n = [3 4 7]
    H = idealResponse(designStages(filterSections('chebyshev', n, spec), 1e-9, false), f);
    T = real(cosh(n*acosh(complex(f/spec.fp))));
    e2 = 10^(spec.Ap/10) - 1;
    G = 1./sqrt(1 + e2*T.^2);
    if mod(n, 2) == 0, G = G*sqrt(1 + e2); end  % unity gain at zero frequency
    verifyEqual(t, abs(H), G, 'RelTol', 1e-8);
end
end

function testLowestOrder(t)
spec = t.TestData.spec;
for type = {'butterworth', 'chebyshev'}
    n = filterOrder(type{1}, spec);
    A = zeros(1, 2);
    for k = 1:2                                 % one order less, then the chosen one
        g = designStages(filterSections(type{1}, n - 2 + k, spec), 1e-9, false);
        d = 20*log10(abs(idealResponse(g, [linspace(0, spec.fp, 200) spec.fs])));
        A(k) = max(d(1:end-1)) - d(end) >= spec.As && max(d(1:end-1)) - min(d(1:end-1)) <= spec.Ap + 1e-9;
    end
    verifyEqual(t, A, [0 1], type{1});
end
end

function testComponentsGiveSections(t)
s = filterSections('butterworth', 6, t.TestData.spec);
g = designStages(s, 1e-9, false);
w0 = 1./sqrt([g.R1].*[g.R2].*[g.C1].*[g.C2]);
Q = 1./(w0.*[g.C2].*([g.R1] + [g.R2]));
verifyEqual(t, [w0 Q], [s.w0 s.Q], 'RelTol', 1e-10);
end

function testPreferredValues(t)
verifyEqual(t, preferredValue([4730 10060 98e3], 'E96'), [4750 10000 97600], 'RelTol', 1e-12);
verifyEqual(t, preferredValue([4.9e-9 9.7e-9], 'E12'), [4.7e-9 10e-9], 'RelTol', 1e-12);
end

function testRealBecomesIdeal(t)
a = struct('A0', 1e7, 'GBW', 1e12, 'SR', Inf, 'Ro', 1);
g = designStages(filterSections('chebyshev', 5, t.TestData.spec), 1e-9, true);
f = logspace(2, 5, 40);
verifyEqual(t, realResponse(g, a, f), idealResponse(g, f), 'AbsTol', 1e-5);
end

function testStepResponseAndDelay(t)
s = filterSections('chebyshev', 4, t.TestData.spec);
r = stepAndDelay(s, [0 10e-3], [0 1000]);
verifyEqual(t, r.v, [0 1], 'AbsTol', 1e-9);
g = designStages(s, 1e-9, false);
d = 0.5;                                        % delay = -d(phase)/d(omega)
num = @(f) -angle(idealResponse(g, f + d)/idealResponse(g, f - d))/(2*pi*2*d);
verifyEqual(t, r.delay, [num(0) num(1000)], 'RelTol', 1e-5);
end

function testAgreesWithLTspiceFrequency(t)
r = readtable(fullfile(t.TestData.lt, 'filters_reference.csv'));
verifyEqual(t, height(r), 101);
types = {'butterworth', 'chebyshev'};  amps = {'741', 'TL07x'};
for i = 1:2
    g = designStages(filterSections(types{i}, filterOrder(types{i}, t.TestData.spec), t.TestData.spec), 1e-9, true);
    for j = 1:2
        H = realResponse(g, opAmp(amps{j}), r.frequency.');
        n = [types{i} '_' amps{j}];
        ref = 10.^(r.([n '_dB'])/20).*exp(1i*deg2rad(r.([n '_deg'])));
        verifyLessThan(t, max(abs(20*log10(abs(H(:)./ref)))), 0.01, n);
        verifyLessThan(t, max(abs(rad2deg(angle(H(:)./ref)))), 0.05, n);
    end
end
end

function testAgreesWithLTspiceSlew(t)
r = readtable(fullfile(t.TestData.lt, 'slew_reference.csv'));
v = follower(opAmp('741'), @(q) 10*sin(2*pi*20e3*q), r.time);
verifyEqual(t, v, r.vout, 'AbsTol', 5e-3);
end
