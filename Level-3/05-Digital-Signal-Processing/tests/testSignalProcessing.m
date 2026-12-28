function tests = testSignalProcessing
%TESTSIGNALPROCESSING Level-3 Project 05: sampling, transforms and filters.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
rng(1);
end

function toolbox(t), assumeTrue(t, license('test', 'Signal_Toolbox') && ~isempty(which('butter')), 'Signal Processing Toolbox missing'); end

% --- Sampling -----------------------------------------------------------------
function testQuantiser(t)
[y, code, q] = quantise([-1.2 -1 -0.1 0 0.12 0.99 2], 3);
verifyEqual(t, q, 0.25);  verifyEqual(t, code, [-4 -4 0 0 0 3 3]);  verifyEqual(t, y, 0.25*code);
x = 2*rand(1, 1e4) - 1;  [y, ~, q] = quantise(x, 10);
verifyLessThanOrEqual(t, max(abs(y(x < 0.99) - x(x < 0.99))), q/2 + eps);
verifyError(t, @() quantise(1, 0), 'MATLAB:validators:mustBePositive');
end

function testQuantisationNoiseLaw(t)
for c = [6 10 14; 0.5 0.2 0.05]                              % the law is asymptotic
    bits = c(1);
    x = (1 - 2^-bits)*sin(2*pi*(0:65535)*1237/65536);       % no clipping
    e = quantise(x, bits) - x;
    verifyEqual(t, 10*log10(mean(x.^2)/mean(e.^2)), 6.0206*bits + 1.7609, 'AbsTol', c(2));
end
end

function testReconstruction(t)
x = sin(0.4*(0:50));
verifyEqual(t, reconstruct(x, 10, (0:50)/10), x, 'AbsTol', 1e-12);          % exact at the samples
tt = linspace(0.9, 1.1, 100);  g = @(s) cos(2*pi*90*s) + sin(2*pi*30*s);
verifyEqual(t, reconstruct(g((0:4000)/2000), 2000, tt), g(tt), 'AbsTol', 5e-3);
verifyEqual(t, reconstruct([1 2 3], 1, [0.5 1 1.9 2.5], 'hold'), [1 2 2 3]);
end

% --- Systems ------------------------------------------------------------------
function testDifferenceEquation(t)
b = [0.2 -0.3 0.5];  a = [2 -1.1 0.7 0.1];  x = randn(1, 300);
verifyEqual(t, differenceEquation(b, a, x), filter(b, a, x), 'AbsTol', 1e-12);
verifyEqual(t, differenceEquation(3, 1, x), 3*x);
y = differenceEquation(b, a, [zeros(1, 7) x]);
verifyEqual(t, y(8:end), differenceEquation(b, a, x), 'AbsTol', 1e-12);     % time invariance
verifyError(t, @() differenceEquation(1, [0 1], x), 'differenceEquation:leading');
end

function testConvolutions(t)
x = randn(1, 200);  h = randn(1, 33);
verifyEqual(t, convolveDirect(x, h), conv(x, h), 'AbsTol', 1e-12);
verifyEqual(t, convolveCircular(x, h), ifft(fft(x).*fft(h, 200)), 'AbsTol', 1e-12);
verifyEqual(t, convolveCircular(x, h, 232), conv(x, h), 'AbsTol', 1e-12);
for N = [64 128 256]
    verifyEqual(t, overlapAdd(x, h, N), conv(x, h), 'AbsTol', 1e-11);
end
verifyError(t, @() overlapAdd(x, h, 32), 'overlapAdd:length');
verifyError(t, @() convolveCircular(x, h, 10), 'convolveCircular:length');
end

% --- Transforms ---------------------------------------------------------------
function testTransformsAgainstFft(t)
for N = [1 4 16 64 256 1024]
    x = randn(1, N) + 1i*randn(1, N);
    verifyEqual(t, dftDirect(x), fft(x), 'AbsTol', 1e-10);
    verifyEqual(t, fftRadix2(x), fft(x), 'AbsTol', 1e-11);
    verifyEqual(t, fftRadix4(x), fft(x), 'AbsTol', 1e-11);
end
x = randn(1, 512);  verifyEqual(t, fftRadix2(x), fft(x), 'AbsTol', 1e-11);
verifyError(t, @() dftDirect([]), 'MATLAB:validators:mustBeNonempty');
end

function testTransformProperties(t)
x = randn(1, 256);  y = randn(1, 256);  X = fftRadix4(x);
verifyEqual(t, sum(abs(X).^2)/256, sum(x.^2), 'RelTol', 1e-13);             % Parseval
verifyEqual(t, X(2:128), conj(X(256:-1:130)), 'AbsTol', 1e-12);             % real input
verifyEqual(t, fftRadix4(2*x - 3*y), 2*X - 3*fftRadix4(y), 'AbsTol', 1e-11);
k = 0:255;
verifyEqual(t, fftRadix4(circshift(x, 9)), X.*exp(-2i*pi*9*k/256), 'AbsTol', 1e-11);
end

function testOperationCounts(t)
% textbook formulas; products with W = 1 excluded
for m = 2:2:10
    N = 2^m;  [~, c2] = fftRadix2(ones(1, N));  [~, c4] = fftRadix4(ones(1, N));
    verifyEqual(t, c2.multiplications, N/2*m - (N - 1));
    verifyEqual(t, c4.multiplications, 3*N/4*(m/2) - (N - 1));
    verifyEqual(t, [c2.additions c4.additions], N*m*[1 1]);
end
verifyError(t, @() fftRadix2(1:12), 'fftRadix2:length');
verifyError(t, @() fftRadix4(1:8), 'fftRadix4:length');
end

% --- Windows ------------------------------------------------------------------
function testWindowsAgainstToolbox(t)
toolbox(t);
N = 41;  ref = {rectwin(N), hann(N), hamming(N), blackman(N), kaiser(N, 7)};
name = {'rectangular', 'hann', 'hamming', 'blackman', 'kaiser'};
for k = 1:5, verifyEqual(t, windowFunction(name{k}, N, 7), ref{k}.', 'AbsTol', 1e-12, name{k}); end
verifyError(t, @() windowFunction('house', 5), 'windowFunction:name');
end

function testWindowProperties(t)
r = windowProperties(windowFunction('rectangular', 512));
h = windowProperties(windowFunction('hann', 512));
verifyEqual(t, [r.mainLobe h.mainLobe], [2 4], 'AbsTol', 0.02);
verifyEqual(t, [r.sideLobe h.sideLobe], [-13.26 -31.47], 'AbsTol', 0.05);   % published values
verifyEqual(t, [r.noiseBandwidth h.noiseBandwidth], [1 1.5], 'AbsTol', 0.004);
end

% --- Filters ------------------------------------------------------------------
function testFirAgainstToolbox(t)
toolbox(t);
w = windowFunction('hamming', 51);
band = {'low', 1000, 'low'; 'high', 1000, 'high'; 'band', [800 2000], 'bandpass'; 'stop', [800 2000], 'stop'};
for k = 1:4
    verifyEqual(t, firWindow(50, band{k,2}, 8000, w, band{k,1}), fir1(50, band{k,2}/4000, band{k,3}, w.', 'noscale'), 'AbsTol', 1e-12);
end
[~, beta] = kaiserDesign(60, 400, 8000);
[~, ~, ref] = kaiserord([1000 1400], [1 0], [0.001 0.001], 8000);
verifyEqual(t, beta, ref, 'AbsTol', 1e-10);
end

function testFirErrors(t)
w = ones(1, 52);
verifyError(t, @() firWindow(51, 1000, 8000, w, 'high'), 'firWindow:order');
verifyError(t, @() firWindow(51, 5000, 8000, w), 'firWindow:edge');
verifyError(t, @() firWindow(51, [1 2], 8000, w), 'firWindow:edge');
verifyError(t, @() firWindow(50, 1000, 8000, w), 'firWindow:window');
end

function testLinearPhase(t)
h = firWindow(40, 1000, 8000, windowFunction('blackman', 41));
verifyEqual(t, h, fliplr(h), 'AbsTol', 1e-16);
[~, ~, d] = filterResponse(h, 1, 0:50:900, 8000);
verifyEqual(t, d, 20*ones(size(d)), 'AbsTol', 1e-9);
end

function testIirAgainstToolbox(t)
toolbox(t);
band = {'low', 700, 'low'; 'high', 2500, 'high'; 'band', [900 1800], 'bandpass'; 'stop', [900 1800], 'stop'};
for order = [1 2 3 5]
    for k = 1:4
        f = designIir('butterworth', order, band{k,2}, 8000, band{k,1});
        [b, a] = butter(order, band{k,2}/4000, band{k,3});
        verifyEqual(t, [f.b f.a], [b a], 'AbsTol', 1e-9);
        f = designIir('chebyshev', order, band{k,2}, 8000, band{k,1}, 0.5);
        [b, a] = cheby1(order, 0.5, band{k,2}/4000, band{k,3});
        verifyEqual(t, [f.b f.a], [b a], 'AbsTol', 1e-9);
    end
end
end

function testAnalogPrototypeAnalytic(t)
w = 0:0.05:3;
for n = 1:6
    [p, k] = analogPrototype('butterworth', n);
    H = abs(k./polyval(poly(p), 1i*w));
    verifyEqual(t, H, 1./sqrt(1 + w.^(2*n)), 'AbsTol', 1e-12);
    [p, k] = analogPrototype('chebyshev', n, 2);
    T = real(cosh(n*acosh(complex(w))));                                    % Chebyshev polynomial
    verifyEqual(t, abs(k./polyval(poly(p), 1i*w)), 1./sqrt(1 + (10^0.2 - 1)*T.^2), 'AbsTol', 1e-10);
end
verifyError(t, @() analogPrototype('elliptic', 2), 'analogPrototype:type');
end

function testSectionsEqualDirectForm(t)
x = randn(1, 400);
for order = 1:6
    for band = {{'low', 700}, {'stop', [900 1800]}}
        f = designIir('chebyshev', order, band{1}{2}, 8000, band{1}{1}, 1);
        verifyEqual(t, sosFilter(f.sos, x), differenceEquation(f.b, f.a, x), 'AbsTol', 1e-7);
        verifyLessThan(t, max(abs(f.p)), 1);
    end
end
end

function testResponseAgainstFreqz(t)
toolbox(t);
f = designIir('butterworth', 4, 1000, 8000);  F = 0:25:3500;
[H, phase, d] = filterResponse(f.b, f.a, F, 8000);
verifyEqual(t, H, freqz(f.b, f.a, F, 8000), 'AbsTol', 1e-10);
g = grpdelay(f.b, f.a, F, 8000);  verifyEqual(t, d, reshape(g, 1, []), 'AbsTol', 1e-6);
numeric = -gradient(phase, 2*pi*25/8000);
verifyEqual(t, d(2:end-1), numeric(2:end-1), 'AbsTol', 0.02);
end

function testMinimumOrderMeetsSpecification(t)
toolbox(t);
n = [minimumOrder('butterworth', 1000, 1400, 0.1, 60, 8000), minimumOrder('chebyshev', 1000, 1400, 0.1, 60, 8000)];
verifyEqual(t, n, [buttord(0.25, 0.35, 0.1, 60), cheb1ord(0.25, 0.35, 0.1, 60)]);
f = designIir('chebyshev', n(2), 1000, 8000, 'low', 0.1);
H = 20*log10(abs(filterResponse(f.b, f.a, [linspace(0, 1000, 200) 1400:50:3950], 8000)));
verifyGreaterThan(t, min(H(1:200)), -0.1 - 1e-6);  verifyLessThan(t, max(H(201:end)), -60);
g = designIir('chebyshev', n(2) - 1, 1000, 8000, 'low', 0.1);
verifyGreaterThan(t, 20*log10(abs(filterResponse(g.b, g.a, 1400, 8000))), -60);   % one less is not enough
end

function testDesignErrors(t)
verifyError(t, @() designIir('butterworth', 2, 4000, 8000), 'designIir:edge');
verifyError(t, @() designIir('butterworth', 2, [2000 1000], 8000, 'band'), 'designIir:edge');
verifyError(t, @() designIir('butterworth', 2.5, 1000, 8000), 'MATLAB:validators:mustBeInteger');
end
