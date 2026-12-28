%MAIN_SIGNAL_PROCESSING Level-3 Project 05: sampling, FFT and digital filters.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'signal_processing_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];  rng(5);
dB = @(x) 20*log10(max(abs(x), 1e-12));
fprintf('LEVEL-3 PROJECT 05: DIGITAL SIGNAL PROCESSING\n');

%% 1. Quantisation
fprintf('\n--- 1. Quantisation of a full-scale sine ---\n');
n = 0:2^16-1;  bits = 2:16;  sqnr = zeros(size(bits));
x = sin(2*pi*n*1237/2^16);
for k = 1:numel(bits)
    v = (1 - 2^-bits(k))*x;                                  % peak half a step below full scale: no clipping
    sqnr(k) = 10*log10(mean(v.^2)/mean((quantise(v, bits(k)) - v).^2));
end
theory = 6.0206*bits + 1.7609;
for b = [4 8 12 16], fprintf('%2d bits: %6.2f dB measured, %6.2f dB from 6.02 N + 1.76\n', b, sqnr(bits == b), theory(bits == b)); end
fprintf('With the peak at full scale the largest code clips: %.2f dB for 4 bits\n', 10*log10(mean(x.^2)/mean((quantise(x, 4) - x).^2)));
fig = newFigure('Quantisation', [1200 400]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
t = linspace(0, 1, 400);  s = 0.95*sin(2*pi*t);  [sq, ~, q] = quantise(s, 3);
nexttile;  plot(t, s, 'Color', grey, 'DisplayName', 'input');  stairs(t, sq, 'Color', hue(1,:), 'DisplayName', '3-bit output');
xlabel('Time (s)');  ylabel('Amplitude (1)');  title('Rounding to 8 levels');  legend('Location', 'northeast');
nexttile;  histogram((quantise(0.99*x, 8) - 0.99*x)*2^7, 40, 'Normalization', 'pdf', 'FaceColor', hue(1,:), 'EdgeColor', 'none');
yline(1, '--', 'uniform model');  ylim([0 1.4]);
xlabel('Error (quantisation steps)');  ylabel('Probability density (1)');  title('Error of an 8-bit quantiser');
nexttile;  plot(bits, theory, '--', 'Color', grey, 'DisplayName', '6.02 N + 1.76 dB');
plot(bits, sqnr, 'o', 'Color', hue(1,:), 'DisplayName', 'measured');
xlabel('Word length N (bits)');  ylabel('SQNR (dB)');  title('Signal-to-quantisation-noise ratio');  legend('Location', 'northwest');
exportFigure(fig, root, '01_quantisation.png');

%% 2. Sampling, aliasing and reconstruction
fprintf('\n--- 2. Sampling and reconstruction ---\n');
fs = 1000;  f = 0:5:2500;  seen = zeros(size(f));
for k = 1:numel(f)                                           % frequency found in the spectrum of the samples
    X = abs(fftRadix2([cos(2*pi*f(k)*(0:255)/fs + 0.3), zeros(1, 3840)]));
    [~, i] = max(X(1:2049));  seen(k) = (i - 1)*fs/4096;
end
folded = abs(f - fs*round(f/fs));
fprintf('Apparent frequency of tones from 0 to 2500 Hz at fs = 1 kHz: largest error %.2f Hz against folding rule\n', max(abs(seen - folded)));
g = @(t) sin(2*pi*110*t) + 0.5*cos(2*pi*270*t) + 0.3*sin(2*pi*390*t);     % band limit 390 Hz
rates = 500:50:3000;  err = zeros(2, numel(rates));  method = {'sinc', 'hold'};
tm = linspace(0.45, 0.55, 2001);                             % middle of a 1 s record
for k = 1:numel(rates)
    samples = g((0:rates(k))/rates(k));
    for m = 1:2, err(m,k) = rms(reconstruct(samples, rates(k), tm, method{m}) - g(tm))/rms(g(tm)); end
end
for r = [700 800 1000 2000]
    fprintf('fs = %4d Hz: RMS error %6.2f %% (sinc), %6.2f %% (hold)\n', r, 100*err(:, rates == r));
end
fig = newFigure('Sampling', [1200 700]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(f, folded, 'Color', grey, 'DisplayName', 'folding rule');  plot(f(1:8:end), seen(1:8:end), '.', 'Color', hue(1,:), 'MarkerSize', 11, 'DisplayName', 'found by FFT');
xlabel('True frequency (Hz)');  ylabel('Apparent frequency (Hz)');  title('Aliasing at f_s = 1 kHz');  legend('Location', 'southeast');
nexttile;  semi = plot(rates, 100*err(1,:), rates, 100*err(2,:));  set(gca, 'YScale', 'log');
set(semi(1), 'Color', hue(1,:), 'DisplayName', 'sinc interpolation');  set(semi(2), 'Color', hue(2,:), 'DisplayName', 'zero-order hold');
xline(780, '--', 'Color', grey, 'DisplayName', 'Nyquist rate 780 Hz');
xlabel('Sampling rate (Hz)');  ylabel('RMS error (%)');  title('Reconstruction error');  legend('Location', 'northeast');
for r = [600 1000]
    nexttile;  samples = g((0:r)/r);  z = tm(1:800) >= 0.47;
    plot(1e3*tm(z), g(tm(z)), 'Color', grey, 'LineWidth', 4, 'DisplayName', 'original');
    plot(1e3*tm(z), reconstruct(samples, r, tm(z), 'sinc'), 'Color', hue(1,:), 'DisplayName', 'sinc');
    plot(1e3*tm(z), reconstruct(samples, r, tm(z), 'hold'), 'Color', hue(2,:), 'LineWidth', 1, 'DisplayName', 'hold');
    xlabel('Time (ms)');  ylabel('Amplitude (1)');  title(sprintf('f_s = %d Hz', r));  legend('Location', 'southeast');
end
exportFigure(fig, root, '02_sampling.png');

%% 3. Systems and convolution
fprintf('\n--- 3. Difference equation and convolution ---\n');
b = 1;  a = [1 -1.6 0.81];                                   % poles 0.9 exp(+-j 27.27 deg)
h = differenceEquation(b, a, [1 zeros(1, 59)]);
r = 0.9;  th = acos(0.8/0.9);  n = 0:59;
hc = r.^n.*sin((n + 1)*th)/sin(th);
fprintf('Impulse response against closed form: largest error %.1e\n', max(abs(h - hc)));
x1 = [1 2 3 4 5 4 3 2];  x2 = [1 1 1 1];
c8 = convolveCircular(x1, x2, 8);  c11 = convolveCircular(x1, x2, 11);  lin = convolveDirect(x1, x2);
fprintf('Linear      : %s\nCircular  8 : %s\nCircular 11 : %s\n', num2str(lin), num2str(c8), num2str(c11));
long = randn(1, 65536);
fprintf('Overlap-add against direct convolution, 65536 samples:\n');
taps = 2.^(2:10) + 1;  cost = zeros(2, numel(taps));
for k = 1:numel(taps)
    g1 = randn(1, taps(k));
    best = Inf;
    for N = 2.^(3:14)
        if N < 2*taps(k) - 2, continue, end
        [~, m] = overlapAdd(long(1:16384), g1, N);  best = min(best, m/16384);
    end
    cost(:,k) = [taps(k); best];
end
[y, ~] = overlapAdd(long, g1, 8192);
fprintf('  1025 taps: largest difference %.1e, %.0f against %.0f multiplications per sample\n', ...
    max(abs(y - convolveDirect(long, g1))), cost(2,end), cost(1,end));
cross = taps(find(cost(2,:) < cost(1,:), 1));
fprintf('  Block processing needs fewer multiplications from %d taps (of the lengths tested)\n', cross);
fig = newFigure('Systems', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  stem(n, h, 'filled', 'Color', hue(1,:), 'MarkerSize', 3);  plot(n, [1; -1]*r.^n/sin(th), '--', 'Color', grey, 'LineWidth', 1);
xlabel('Sample n');  ylabel('h[n] (1)');  title('Impulse response, poles 0.9\angle\pm27°');
nexttile;  stem(0:10, lin, 'filled', 'Color', hue(1,:), 'DisplayName', 'linear');  stem((0:7) + 0.2, c8, 'filled', 'Color', hue(2,:), 'DisplayName', 'circular, N = 8');
xlabel('Sample n');  ylabel('y[n] (1)');  title('Circular convolution wraps around');  legend('Location', 'south');
nexttile;  plot(taps, cost(1,:), 'o-', 'Color', hue(2,:), 'DisplayName', 'direct');  plot(taps, cost(2,:), 'o-', 'Color', hue(1,:), 'DisplayName', 'overlap-add, best FFT length');
set(gca, 'XScale', 'log', 'YScale', 'log');  xlabel('Filter length (taps)');  ylabel('Real multiplications per sample');  title('Cost of filtering');  legend('Location', 'northwest');
exportFigure(fig, root, '03_systems_convolution.png');

%% 4. DFT and FFT
fprintf('\n--- 4. DFT and FFT ---\n');
fprintf('%6s | %28s | %23s | %s\n', 'N', 'complex multiplications', 'run time (ms)', 'largest error against fft');
fprintf('%6s | %9s %9s %8s | %7s %7s %7s | %8s %8s %8s\n', '', 'DFT', 'radix-2', 'radix-4', 'DFT', 'radix-2', 'radix-4', 'DFT', 'radix-2', 'radix-4');
Ns = 4.^(2:6);  mult = zeros(3, 5);  time = mult;  acc = mult;
methods_ = {@dftDirect, @fftRadix2, @fftRadix4};
for k = 1:5
    x = randn(1, Ns(k)) + 1i*randn(1, Ns(k));  ref = fft(x);
    for m = 1:3
        [X, c] = methods_{m}(x);  mult(m,k) = c.multiplications;  acc(m,k) = max(abs(X - ref))/max(abs(ref));
        w = zeros(1, 5);
        for i = 1:5, tic;  methods_{m}(x);  w(i) = toc; end
        time(m,k) = 1e3*median(w);
    end
    fprintf('%6d | %9d %9d %8d | %7.2f %7.2f %7.2f | %.1e  %.1e  %.1e\n', Ns(k), mult(:,k), time(:,k), acc(:,k));
end
fprintf('Run times depend on this computer; the operation counts do not.\n');
fig = newFigure('FFT', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
label = {'direct DFT', 'radix-2 FFT', 'radix-4 FFT'};
titles = {'Complex multiplications', 'Run time in MATLAB', 'Rounding error'};
units_ = {'Multiplications', 'Time (ms)', 'Largest relative error (1)'};  data = {mult, time, acc};
for j = 1:3
    nexttile;
    for m = 1:3, plot(Ns, data{j}(m,:), 'o-', 'Color', hue(m,:), 'DisplayName', label{m}); end
    set(gca, 'XScale', 'log', 'YScale', 'log', 'XTick', Ns);  xlabel('Length N');  ylabel(units_{j});  title(titles{j});
    legend('Location', 'northwest');
end
exportFigure(fig, root, '04_fft.png');

%% 5. Leakage, windows and zero padding
fprintf('\n--- 5. Windows ---\n');
names = {'rectangular', 'hann', 'hamming', 'blackman', 'kaiser'};
fprintf('%-12s %18s %15s %17s\n', 'Window', 'main lobe (bins)', 'side lobe (dB)', 'noise bandwidth');
for k = 1:5
    p = windowProperties(windowFunction(names{k}, 512, 8));
    fprintf('%-12s %18.2f %15.1f %17.3f\n', names{k}, p.mainLobe, p.sideLobe, p.noiseBandwidth);
end
fs = 1000;  N = 256;  t = (0:N-1)/fs;  F = (0:4095)*fs/8192;
spectrum = @(x, w) dB(first(fft(x.*w, 8192), 4096)/sum(w)*2);
fig = newFigure('Windows', [1200 700]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
on = 26*fs/N;  off = 26.5*fs/N;
X = @(f0) abs(fftRadix2(sin(2*pi*f0*t)))*2/N;
stem((0:N/2-1)*fs/N, first(X(off), N/2), 'filled', 'Color', hue(2,:), 'MarkerSize', 3, 'DisplayName', sprintf('%.1f Hz, between bins', off));
stem((0:N/2-1)*fs/N, first(X(on), N/2), 'filled', 'Color', hue(1,:), 'MarkerSize', 3, 'DisplayName', sprintf('%.1f Hz, on a bin', on));
xlim([40 170]);  xlabel('Frequency (Hz)');  ylabel('Amplitude (1)');  title('Leakage without window');  legend('Location', 'northeast');
fprintf('Largest line of a unit sine: %.3f on a bin, %.3f between bins\n', max(X(on)), max(X(off)));
nexttile;
weak = sin(2*pi*103.5*t) + 1e-3*sin(2*pi*160*t);
for k = [1 2 4], plot(F, spectrum(weak, windowFunction(names{k}, N)), 'Color', hue(find(k == [1 2 4]),:), 'DisplayName', names{k}); end %#ok<FNDSB>
xline(160, ':', 'weak tone, -60 dB', 'HandleVisibility', 'off');
xlim([40 260]);  ylim([-110 5]);  xlabel('Frequency (Hz)');  ylabel('Magnitude (dB)');  title('A weak tone next to a strong tone');  legend('Location', 'northeast');
close_ = @(M) sin(2*pi*100*(0:M-1)/fs) + sin(2*pi*106*(0:M-1)/fs);
nexttile;  x = close_(100);
plot(F, abs(first(fft(x, 8192), 4096))/50, 'Color', hue(1,:), 'DisplayName', 'padded to 8192 points');
stem((0:49)*10, abs(first(fft(x), 50))/50, 'filled', 'Color', hue(2,:), 'DisplayName', '100-point DFT');
xlim([60 150]);  xlabel('Frequency (Hz)');  ylabel('Amplitude (1)');  title('100 samples: zero padding does not separate 100 and 106 Hz');  legend('Location', 'northeast');
nexttile;  x = close_(400);
plot(F, abs(first(fft(x, 8192), 4096))/200, 'Color', hue(1,:), 'DisplayName', 'padded to 8192 points');
stem((0:199)*2.5, abs(first(fft(x), 200))/200, 'filled', 'Color', hue(2,:), 'DisplayName', '400-point DFT');
xlim([60 150]);  xlabel('Frequency (Hz)');  ylabel('Amplitude (1)');  title('400 samples: a longer record does');  legend('Location', 'northeast');
exportFigure(fig, root, '05_windows.png');

%% 6. FIR filters
fprintf('\n--- 6. FIR low-pass, order 60, cutoff 1200 Hz, fs = 8 kHz ---\n');
fs = 8000;  F = linspace(0, fs/2, 8001);
fprintf('%-12s %14s %22s %17s\n', 'Window', 'attenuation', '-1 dB to stop band', 'predicted lobe');
fig = newFigure('FIR', [1200 700]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for k = 1:4
    h = firWindow(60, 1200, fs, windowFunction(names{k}, 61));
    H = filterResponse(h, 1, F, fs);
    stopEdge = find(diff(abs(H)) > 0 & F(1:end-1) > 1200, 1);  A = -max(dB(H(stopEdge:end)));
    reach = F(find(dB(H) < -A & F > 1200, 1)) - F(find(dB(H) < -1, 1));
    p = windowProperties(windowFunction(names{k}, 61));
    fprintf('%-12s %11.1f dB %19.0f Hz %14.0f Hz\n', names{k}, A, reach, p.mainLobe*fs/61);
    plot(F, dB(H), 'Color', hue(k,:), 'DisplayName', names{k});
end
ylim([-120 5]);  xlabel('Frequency (Hz)');  ylabel('Magnitude (dB)');  title('Same order, four windows');  legend('Location', 'northeast');
spec = struct('pass', 1000, 'stop', 1400, 'ripple', 0.1, 'attenuation', 60);
[order, beta] = kaiserDesign(spec.attenuation, spec.stop - spec.pass, fs);  estimate = order;
while true                                                   % Kaiser's formula is an estimate: check it
    hk = firWindow(order, 1200, fs, windowFunction('kaiser', order + 1, beta));
    if max(dB(filterResponse(hk, 1, F(F >= spec.stop), fs))) <= -spec.attenuation, break, end
    order = order + 2;
end
fprintf('Kaiser window for %d dB: order %d estimated, %d needed\n', spec.attenuation, estimate, order);
nexttile;  kinds = {'low', 'high', 'band', 'stop'};  edges = {1200, 1200, [1000 2000], [1000 2000]};
for k = 1:4
    H = filterResponse(firWindow(80, edges{k}, fs, windowFunction('hamming', 81), kinds{k}), 1, F, fs);
    plot(F, abs(H), 'Color', hue(k,:), 'DisplayName', kinds{k});
end
xlabel('Frequency (Hz)');  ylabel('Magnitude (1)');  title('Four filter types, Hamming, order 80');  legend('Location', 'east');

%% 7. FIR, Butterworth and Chebyshev for the same specification
fprintf('\n--- 7. Same specification: pass 1000 Hz (%.1f dB), stop 1400 Hz (%d dB) ---\n', spec.ripple, spec.attenuation);
nb = minimumOrder('butterworth', spec.pass, spec.stop, spec.ripple, spec.attenuation, fs);
nc = minimumOrder('chebyshev', spec.pass, spec.stop, spec.ripple, spec.attenuation, fs);
Wc = tan(pi*spec.pass/fs)/(10^(spec.ripple/10) - 1)^(1/(2*nb));
bw = designIir('butterworth', nb, fs/pi*atan(Wc), fs);
ch = designIir('chebyshev', nc, spec.pass, fs, 'low', spec.ripple);
filters = {hk, 1, order, sprintf('Kaiser FIR, order %d', order), order/2 + 1; ...
    bw.b, bw.a, nb, sprintf('Butterworth, order %d', nb), 0; ch.b, ch.a, nc, sprintf('Chebyshev I, order %d', nc), 0};
filters(2:3, 5) = {2*ceil(nb/2) + 1, 2*ceil(nc/2) + 1};      % zeros at z = -1 need no products
fprintf('%-24s %12s %12s %14s %18s\n', 'Filter', 'pass (dB)', 'stop (dB)', 'mult./sample', 'delay (samples)');
axH = nexttile;  axD = nexttile;
for k = 1:3
    [H, ~, d] = filterResponse(filters{k,1}, filters{k,2}, F, fs);
    pass = F <= spec.pass;
    fprintf('%-24s %12.3f %12.1f %14d %9.1f to %.1f\n', filters{k,4}, min(dB(H(pass))), max(dB(H(F >= spec.stop))), filters{k,5}, min(d(pass)), max(d(pass)));
    plot(axH, F, dB(H), 'Color', hue(k,:), 'DisplayName', filters{k,4});
    plot(axD, F(F < 1300), d(F < 1300), 'Color', hue(k,:), 'DisplayName', filters{k,4});
end
patch(axH, [spec.stop 4000 4000 spec.stop], [-60 -60 5 5], grey, 'FaceAlpha', 0.12, 'EdgeColor', 'none', 'DisplayName', 'forbidden');
ylim(axH, [-100 5]);  xlabel(axH, 'Frequency (Hz)');  ylabel(axH, 'Magnitude (dB)');  title(axH, 'Same specification');  legend(axH, 'Location', 'southwest');
xline(axD, spec.pass, '--', 'pass-band edge', 'HandleVisibility', 'off');
xlabel(axD, 'Frequency (Hz)');  ylabel(axD, 'Group delay (samples)');  title(axD, 'Price of the low order: phase distortion');  legend(axD, 'Location', 'northwest');
exportFigure(fig, root, '06_filters.png');

fig = newFigure('Phase and poles', [1200 760]);
tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:3
    [~, phase] = filterResponse(filters{k,1}, filters{k,2}, F, fs);
    nexttile(k);  in = F < 1380;  plot(F(in), phase(in)*180/pi, 'Color', hue(k,:));
    xlabel('Frequency (Hz)');  ylabel('Phase (degrees)');  title([filters{k,4} ': phase']);
end
for k = 1:3
    ax = nexttile(3 + k);  u = linspace(0, 2*pi, 200);
    plot(ax, cos(u), sin(u), 'Color', grey, 'LineWidth', 1);
    if k == 1, z = roots(hk);  p = 0; elseif k == 2, z = bw.z;  p = bw.p; else, z = ch.z;  p = ch.p; end
    plot(ax, real(z), imag(z), 'o', 'Color', hue(1,:), 'LineWidth', 1);  plot(ax, real(p), imag(p), 'x', 'Color', hue(2,:), 'MarkerSize', 8);
    axis(ax, 'equal');  xlim(ax, [-1.6 1.9]);  ylim(ax, [-1.5 1.5]);
    if k > 1, mult_ = numel(z);  text(ax, -1.2, 0.12, sprintf('%d', mult_)); end
    xlabel(ax, 'Real part (1)');  ylabel(ax, 'Imaginary part (1)');  title(ax, [filters{k,4} ': zeros (o), poles (x)']);
end
exportFigure(fig, root, '07_phase_and_poles.png');

%% 8. Bilinear transform
fprintf('\n--- 8. Frequency warping of the bilinear transform ---\n');
fd = 0:10:3990;  fa = fs/pi*tan(pi*fd/fs);
fig = newFigure('Warping', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(fd, fa, 'Color', hue(1,:), 'DisplayName', 'bilinear');  plot(fd, fd, '--', 'Color', grey, 'DisplayName', 'equal frequencies');
ylim([0 12000]);  xlabel('Digital frequency (Hz)');  ylabel('Analogue frequency (Hz)');  title('Frequency warping');  legend('Location', 'northwest');
nexttile;  [p, k] = analogPrototype('butterworth', 4);
for want = [500 1500 3000]
    f1 = designIir('butterworth', 4, want, fs);  naive = designIir('butterworth', 4, fs/pi*atan(pi*want/fs), fs);
    H1 = filterResponse(f1.b, f1.a, F, fs);  H2 = filterResponse(naive.b, naive.a, F, fs);
    fprintf('Wanted %4d Hz: -3 dB at %6.1f Hz with prewarping, %6.1f Hz without\n', want, crossing(F, H1), crossing(F, H2));
    v = {'HandleVisibility', 'off'};  if want == 500, v = {}; end
    plot(F, dB(H1), 'Color', hue(1,:), 'DisplayName', 'prewarped', v{:});  plot(F, dB(H2), '--', 'Color', hue(2,:), 'DisplayName', 'not prewarped', v{:});
    xline(want, ':', 'Color', grey, 'HandleVisibility', 'off');
end
ylim([-60 5]);  xlabel('Frequency (Hz)');  ylabel('Magnitude (dB)');  title('Butterworth, cutoff 500, 1500, 3000 Hz');  legend('Location', 'southwest');
nexttile;
for k = 1:4
    f1 = designIir('chebyshev', 4, edges{k}, fs, kinds{k}, 1);
    plot(F, dB(filterResponse(f1.b, f1.a, F, fs)), 'Color', hue(k,:), 'DisplayName', kinds{k});
end
ylim([-60 5]);  xlabel('Frequency (Hz)');  ylabel('Magnitude (dB)');  title('Chebyshev I, prototype order 4, 1 dB');  legend('Location', 'south');
exportFigure(fig, root, '08_bilinear.png');

%% 9. Finite word length
fprintf('\n--- 9. Coefficient quantisation: Chebyshev order 8, 200 Hz at 8 kHz ---\n');
f8 = designIir('chebyshev', 8, 200, fs, 'low', 1);
Hd = cascade(f8.sos, F, fs);                                % sections: the reference
fig = newFigure('Word length', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
axs = [nexttile nexttile];  range_ = F <= 200;
plot(axs(1), F, dB(Hd), 'Color', grey, 'LineWidth', 4, 'DisplayName', 'double precision');
fprintf('Largest pole radius of the filter: %.4f\n', max(abs(f8.p)));
for B = [32 24 16 12]
    ad = roundTo(f8.a, B, ceil(log2(max(abs(f8.a)))));
    sos = f8.sos;  sos(:, 5:6) = roundTo(sos(:, 5:6), B, 1);
    Hs = cascade(sos, F, fs);
    fprintf('%2d bits: direct form largest pole radius %.4f (%s), pass-band error of sections %.3f dB\n', B, max(abs(roots(ad))), ...
        stable(max(abs(roots(ad))) < 1), max(abs(dB(Hs(range_)) - dB(Hd(range_)))));
    k = find(B == [24 16 12]);  if isempty(k), continue, end
    plot(axs(1), F, dB(Hs), 'Color', hue(k,:), 'DisplayName', sprintf('sections, %d bits', B));
    r = roots(ad);  plot(axs(2), real(r), imag(r), 'x', 'Color', hue(k,:), 'DisplayName', sprintf('direct form, %d bits', B));
end
plot(axs(2), real(f8.p), imag(f8.p), 'ko', 'DisplayName', 'exact');  u = linspace(-0.6, 0.6, 200);
plot(axs(2), cos(u), sin(u), 'Color', grey, 'LineWidth', 1, 'DisplayName', 'unit circle');
xlim(axs(1), [0 600]);  ylim(axs(1), [-80 10]);  xlabel(axs(1), 'Frequency (Hz)');  ylabel(axs(1), 'Magnitude (dB)');  title(axs(1), 'Second-order sections');  legend(axs(1), 'Location', 'northeast');
axis(axs(2), 'equal');  xlabel(axs(2), 'Real part (1)');  ylabel(axs(2), 'Imaginary part (1)');  title(axs(2), 'Poles after rounding the coefficients');  legend(axs(2), 'Location', 'eastoutside');
exportFigure(fig, root, '09_word_length.png');
clear logCleaner

function H = cascade(sos, F, fs)
H = ones(size(F));
for k = 1:size(sos, 1), H = H.*filterResponse(sos(k,1:3), sos(k,4:6), F, fs); end
end
function y = first(x, n), y = x(1:n); end
function f = crossing(F, H), k = find(abs(H) < sqrt(0.5), 1);  f = interp1(abs(H(k-1:k)), F(k-1:k), sqrt(0.5)); end
function c = roundTo(c, B, integerBits), q = 2^(integerBits - B + 1);  c = q*round(c/q); end
function s = stable(y), if y, s = 'stable'; else, s = 'UNSTABLE'; end, end
