function tests = testBiomedicalAudio
%TESTBIOMEDICALAUDIO Level-3 Project 06: filters, QRS detection, audio.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.e = syntheticEcg(40, 360, 70, 0, 3);
end

function toolbox(t), assumeTrue(t, license('test', 'Signal_Toolbox') && ~isempty(which('butter')), 'Signal Processing Toolbox missing'); end
function H = gain(sos, f, fs)
z = exp(-2i*pi*f/fs);  H = ones(size(f));
for s = sos.', H = H.*(s(1) + s(2)*z + s(3)*z.^2)./(1 + s(5)*z + s(6)*z.^2); end
end

% --- Signals ------------------------------------------------------------------
function testSyntheticEcg(t)
e = t.TestData.e;
verifyEqual(t, e, syntheticEcg(40, 360, 70, 0, 3));                          % reproducible
verifyEqual(t, heartRate(e.r, 360).rate, 70, 'AbsTol', 1.5);
f = ecgFeatures(e.x, e.r, 360);
verifyEqual(t, mean(f.ST), e.st, 'AbsTol', 0.01);  verifyEqual(t, mean(f.R), 1.1, 'AbsTol', 0.05);
o = syntheticEcg(120, 360, 70, 0.2, 5);  k = find(o.ectopic);
verifyNotEmpty(t, k);  rr = diff(o.r)/360;
verifyLessThan(t, max(rr(k - 1)), 0.7*60/70 + 0.1);                         % early
verifyError(t, @() syntheticEcg(10, 50), 'MATLAB:validators:mustBeGreaterThanOrEqual');
end

function testNoiseSources(t)
tt = (0:3599)/360;
verifyEqual(t, rms(ecgNoise('muscle', tt)), 0.03, 'RelTol', 1e-12);
verifyEqual(t, rms(ecgNoise('mains', tt)), sqrt((0.2^2 + 0.03^2)/2), 'RelTol', 1e-3);
verifyError(t, @() ecgNoise('thunder', tt), 'ecgNoise:kind');
end

function testSnrDefinition(t)
c = sin(2*pi*(0:7999)/80);  n = randn(1, 8000);  n = n*rms(c)/rms(n)/10;
[a, b] = snrDb(c, c + n, 8000);
verifyEqual(t, a, 20, 'AbsTol', 1e-9);  verifyEqual(t, b, 20, 'AbsTol', 0.3);
end

% --- Filters ------------------------------------------------------------------
function testButterworthAgainstToolbox(t)
toolbox(t);
f = 1:5:179;
for kind = {'low', 'high'}
    for order = [2 4 6]
        [b, a] = butter(order, 25/180, kind{1});
        verifyEqual(t, gain(butterworthSections(order, 25, 360, kind{1}), f, 360), freqz(b, a, f, 360), 'AbsTol', 1e-9);
    end
end
verifyError(t, @() butterworthSections(3, 25, 360, 'low'), 'butterworthSections:order');
verifyError(t, @() butterworthSections(2, 200, 360, 'low'), 'butterworthSections:cutoff');
end

function testNotch(t)
s = notchSection(50, 25, 360);
verifyLessThan(t, abs(gain(s, 50, 360)), 1e-12);
verifyEqual(t, abs(gain(s, [0 180], 360)), [1 1], 'AbsTol', 1e-12);
g = @(f) abs(gain(s, f, 360)) - sqrt(0.5);
verifyEqual(t, fzero(g, [50.2 55]) - fzero(g, [45 49.8]), 2, 'AbsTol', 1e-3);          % f0/Q
toolbox(t);  [b, a] = iirnotch(50/180, 50/180/25);
verifyEqual(t, s, [b a], 'AbsTol', 1e-12);
end

function testZeroPhaseFiltering(t)
x = t.TestData.e.x;  sos = butterworthSections(2, 40, 360, 'low');
y = zeroPhase(sos, x);
c = @(k) sum(x(100:end-100).*y((100:end-100) + k));
verifyGreaterThan(t, c(0), max(c(1), c(-1)));                               % no delay
verifyEqual(t, zeroPhase(sos, 3*ones(1, 500)), 3*ones(1, 500), 'AbsTol', 1e-9);
toolbox(t);  z = filtfilt(sos(1:3), sos(4:6), x);
verifyEqual(t, y(200:end-200), z(200:end-200), 'AbsTol', 1e-9);
end

function testApplySections(t)
sos = [butterworthSections(4, 40, 360, 'low'); notchSection(50, 10, 360)];  x = randn(1, 500);  y = x;
for s = sos.', y = filter(s(1:3), s(4:6), y); end
verifyEqual(t, applySections(sos, x), y, 'AbsTol', 1e-12);
end

function testFirZeroDelay(t)
n = (0:3599)/360;  mid = 400:3200;
[y, h] = firZeroDelay(sin(2*pi*50*n) + sin(2*pi*10*n), [45 55], 360, 200, 'stop');
verifyEqual(t, y(mid), sin(2*pi*10*n(mid)), 'AbsTol', 5e-3);  verifyEqual(t, h, fliplr(h), 'AbsTol', 1e-15);
[y, h] = firZeroDelay(2 + sin(2*pi*10*n), 5, 360, 400, 'high');
verifyEqual(t, sum(h), 0, 'AbsTol', 1e-14);  verifyEqual(t, y(mid), sin(2*pi*10*n(mid)), 'AbsTol', 5e-3);
verifyError(t, @() firZeroDelay(n, 5, 360, 21, 'low'), 'firZeroDelay:design');
end

function testMedianBaseline(t)
x = t.TestData.e.x(1:3600) + 0.3;
verifyEqual(t, medianBaseline(x, 360), movmedian(movmedian([repmat(x(1), 1, 500) x repmat(x(end), 1, 500)], 73), 217) * [zeros(500, 3600); eye(3600); zeros(500, 3600)], 'AbsTol', 0.02);
verifyEqual(t, median(medianBaseline(x, 360)), 0.3, 'AbsTol', 0.02);
end

function testLmsCancellerIsANotch(t)
% Widrow: 3 dB bandwidth mu*fs/pi for a unit reference pair with update 2*mu
fs = 360;  mu = 0.005;  n = 0:20000;  B = mu*fs/pi;
[~, w] = lmsCanceller(0.7*sin(2*pi*50*n/fs + 0.3), 50, fs, mu);
verifyEqual(t, hypot(w(1,end), w(2,end)), 0.7, 'AbsTol', 1e-9);
e = lmsCanceller(sin(2*pi*(50 + B/2)*n/fs), 50, fs, mu);
verifyEqual(t, rms(e(10000:end))*sqrt(2), sqrt(0.5), 'RelTol', 0.02);
verifyError(t, @() lmsCanceller(n, 50, fs, 2), 'MATLAB:validators:mustBeInRange');
end

function testZeroPhaseKeepsStSegment(t)
% the published reason for zero-phase baseline filters
e = t.TestData.e;  sos = butterworthSections(2, 0.5, 360, 'high');
err = @(y) mean(abs(ecgFeatures(y, e.r, 360).ST - e.st));
causal = err(applySections(sos, e.x));  zero = err(zeroPhase(sos, e.x));
verifyLessThan(t, zero, 0.03);  verifyGreaterThan(t, causal, 2*zero);
end

% --- Beat detection -----------------------------------------------------------
function testDetectorOnSyntheticRecords(t)
for seed = 1:4
    e = syntheticEcg(60, 360, 50 + 25*seed, 0.05, seed);
    x = e.x + ecgNoise('baseline', e.t, seed) + ecgNoise('mains', e.t) + ecgNoise('muscle', e.t, seed);
    s = scoreBeats(detectQrs(x, 360), e.r, 360);
    verifyEqual(t, [s.FN s.FP], [0 0]);  verifyLessThan(t, rms(s.offset), 0.02);
end
end

function testDetectorInvariances(t)
e = t.TestData.e;  r = detectQrs(e.x, 360);
verifyEqual(t, detectQrs(5*e.x, 360), r);                                   % amplitude
verifyEqual(t, detectQrs(-e.x, 360), r);                                    % polarity
verifyError(t, @() detectQrs(e.x, 50), 'MATLAB:validators:mustBeGreaterThanOrEqual');
end

function testDetectorOnRealRecord(t)
m = loadSample('ecg');  assumeNotEmpty(t, m, 'mit200.mat is not installed');
s = scoreBeats(detectQrs(m.x, m.fs), m.r, m.fs);
verifyGreaterThan(t, s.sensitivity, 95);  verifyGreaterThan(t, s.precision, 95);
end

function testScoring(t)
s = scoreBeats([100 210 400 405], [100 200 300 402], 100, 0.15);
verifyEqual(t, [s.TP s.FN s.FP], [3 1 1]);
s = scoreBeats([], [5 9], 100);  verifyEqual(t, [s.TP s.FN s.FP], [0 2 0]);
h = heartRate([0 100 210 300], 100);
verifyEqual(t, h.rate, 60, 'RelTol', 1e-12);  verifyEqual(t, h.rmssd, sqrt((100^2 + 200^2)/2), 'RelTol', 1e-12);
end

% --- Audio --------------------------------------------------------------------
function testStftReconstruction(t)
x = randn(1, 5003);
for hop = [32 64 128]
    X = stft(x, 8000, 256, hop);  verifyEqual(t, istft(X, 256, hop, numel(x)), x, 'AbsTol', 1e-12);
end
verifyError(t, @() stft(x, 8000, 256, 100), 'stft:hop');
end

function testStftAgainstToolbox(t)
toolbox(t);
x = randn(1, 4096);  X = stft(x, 8000, 256, 64);
S = spectrogram(x, hann(256, 'periodic'), 192, 256, 8000);
verifyEqual(t, X(:, 5:4 + size(S, 2)), S, 'AbsTol', 1e-10);
end

function testNoiseSuppressionGain(t)
fs = 8192;  c = [zeros(1, 4096) syntheticSpeech(3, fs, 1)];  s = RandStream('mt19937ar', 'Seed', 2);
n = randn(s, size(c));  n = n*rms(c)/rms(n)*10^(-5/20);
base = snrDb(c, c + n);
% Residual in pauses: power subtraction with factor 2 leaves E[(g-2)+] = exp(-2) of
% exponentially distributed noise power; the Wiener rule must stay below that.
for rule = {'subtraction', 'wiener'; sqrt(exp(-2)), 0.15}
    y = suppressNoise(c + n, fs, 0.5, rule{1});
    verifyGreaterThan(t, snrDb(c, y), base + 3, rule{1});
    verifyLessThan(t, rms(y(500:3500)), rule{2}*rms(n(500:3500)), rule{1});
end
verifyError(t, @() suppressNoise(c, fs, 0.05, 'wiener'), 'suppressNoise:lead');
end

function testSyntheticSpeech(t)
x = syntheticSpeech(2, 8192, 1);
verifyEqual(t, x, syntheticSpeech(2, 8192, 1));  verifyEqual(t, max(abs(x)), 0.8, 'AbsTol', 1e-12);
verifyError(t, @() loadSample('cat'), 'loadSample:name');
end
