%MAIN_SIGNALS_SYSTEMS Level-2 Project 05: one system by three methods, then sampling.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'signals_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 05: SIGNALS AND SYSTEMS\n');
fc = 150;  fb = 100;                            % filter corner, wanted band [Hz]
[num, den] = butterworthSection(fc);

%% 1. Is the system linear and time-invariant?
t = linspace(0, 1, 2001);  dt = t(2);
systems = {'Low-pass filter',     @(x, t) convolveSignals(x, exp(-20*t), dt, 'fft')
           'Squarer',             @(x, t) x.^2
           'Mixer, x*cos(wt)',    @(x, t) x.*cos(2*pi*5*t)
           'Saturating amplifier', @(x, t) tanh(x)};
yes = {'no', 'yes'};
fprintf('\n--- 1. Black-box tests ---\n%-24s %8s %16s\n', 'System', 'Linear', 'Time-invariant');
for k = 1:size(systems, 1)
    r = checkLTI(systems{k,2}, t);
    fprintf('%-24s %8s %16s\n', systems{k,1}, yes{r.linear + 1}, yes{r.timeInvariant + 1});
end

%% 2. Pulse response in the time domain and in the s domain
dt = 1e-5;  t = 0:dt:0.03;
T = 0.01;                                       % pulse length [s]
x = double(t < T);  x(abs(t - T) < dt/2) = 0.5; % mean value at the edge
h = inverseLaplace(num, den, t);
yConv = convolveSignals(x, h, dt, 'fft');
step_ = @(t) inverseLaplace(num, conv(den, [1 0]), max(t, 0)).*(t >= 0);
yLap = step_(t) - step_(t - T);                 % X(s) = (1 - exp(-sT))/s
fprintf('\n--- 2. Response to a %.0f ms pulse ---\n', 1e3*T);
p = roots(den);
fprintf('Poles %.0f +/- j%.0f 1/s: stable, damping ratio %.3f\n', real(p(1)), abs(imag(p(1))), ...
    -real(p(1))/abs(p(1)));
fprintf('Overshoot %.2f %% (theory %.2f %%)\n', 100*(max(yLap) - 1), 100*exp(-pi));
fprintf('Largest difference, convolution and Laplace: %.1e\n', max(abs(yConv - yLap)));
fig = newFigure('Time domain', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(1e3*t, h); xlabel('Time (ms)'); ylabel('h(t) (1/s)'); title('Impulse response'); xlim([0 15]);
nexttile; plot(1e3*t, x, ':', 'Color', grey); plot(1e3*t, yConv, 'Color', hue(1,:), 'LineWidth', 3.5);
plot(1e3*t, yLap, '--', 'Color', hue(2,:));
xlabel('Time (ms)'); ylabel('Amplitude'); title('Pulse response by two methods'); ylim([-0.2 1.3]);
legend('Input', 'Convolution', 'Laplace', 'Box', 'off');
exportFigure(fig, root, '01_time_domain.png');

%% 3. Frequency response by three methods
f = logspace(1, 3.3, 300);
H = frequencyResponse(num, den, f);
Hf = fourierTransform(h, t, f);
fm = [20 50 100 150 300 600 1200];              % measured with sine waves
Hm = zeros(size(fm));
for k = 1:numel(fm)
    ts = 0:dt:0.1;
    y = convolveSignals(sin(2*pi*fm(k)*ts), inverseLaplace(num, den, ts), dt, 'fft');
    s = ts > 0.05;
    Hm(k) = toneAmplitude(y(s), ts(s), fm(k));
end
fprintf('\n--- 3. Frequency response ---\n%12s %12s %12s\n', 'f (Hz)', '|H| exact', '|H| measured');
fprintf('%12d %12.4f %12.4f\n', [fm; abs(frequencyResponse(num, den, fm)); Hm]);
fprintf('Largest difference, H(jw) and transform of h(t): %.1e\n', max(abs(H - Hf)));
fig = newFigure('Frequency domain', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(real(p), imag(p), 'x', 'MarkerSize', 12, 'LineWidth', 2);
a = linspace(pi/2, 3*pi/2, 100); plot(2*pi*fc*cos(a), 2*pi*fc*sin(a), ':', 'Color', grey);
xline(0, 'Color', grey); yline(0, 'Color', grey); axis equal; xlim([-1400 600]); ylim([-1000 1000]);
xlabel('Real part (1/s)'); ylabel('Imaginary part (rad/s)'); title('Poles of the filter');
nexttile; plot(f, 20*log10(abs(H)), 'LineWidth', 3.5); plot(f, 20*log10(abs(Hf)), '--');
plot(fm, 20*log10(Hm), 'o', 'Color', 'k', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
set(gca, 'XScale', 'log'); xlim([10 2000]); ylim([-50 5]);
xlabel('Frequency (Hz)'); ylabel('Gain (dB)'); title('Frequency response by three methods');
legend('H(j\omega)', 'Transform of h(t)', 'Sine-wave test', 'Location', 'southwest', 'Box', 'off');
exportFigure(fig, root, '02_frequency_domain.png');

%% 4. Aliasing of an interfering tone
fs = 500;  tones = [40 90 430];  A = [1 0.5 0.6];
wanted = @(t) A(1)*sin(2*pi*tones(1)*t) + A(2)*sin(2*pi*tones(2)*t);
dirty = @(t) wanted(t) + A(3)*sin(2*pi*tones(3)*t);
G = frequencyResponse(num, den, tones);
filtered = @(t) imag((A.*G)*exp(2i*pi*tones.'*t));   % steady state
n = (0:499)/fs;  fa = aliasFrequency(tones(3), fs);
before = toneAmplitude(dirty(n), n, [tones(1:2) fa]);
after  = toneAmplitude(filtered(n), n, [tones(1:2) fa]);
fprintf('\n--- 4. Sampling at %d Hz with a %d Hz interference ---\n', fs, tones(3));
fprintf('It appears at %d Hz, inside the %d Hz band\n', fa, fb);
fprintf('%-18s %8s %8s %8s\n', 'Amplitude at', '40 Hz', '90 Hz', '70 Hz');
fprintf('%-18s %8.3f %8.3f %8.3f\n', 'Without filter', before);
fprintf('%-18s %8.3f %8.3f %8.3f\n', 'With filter', after);
fsGood = requiredSamplingRate(fc, fb, 0.01);
fprintf('Rate for aliases below 1 %%: %.0f Hz, %.1f x the Nyquist rate\n', fsGood, fsGood/(2*fb));
fig = newFigure('Aliasing', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; t = linspace(0, 0.03, 2000);  k = n <= 0.03;
plot(1e3*t, sin(2*pi*430*t), 'Color', [hue(1,:) 0.6]); plot(1e3*t, -sin(2*pi*fa*t), '--', 'Color', hue(2,:));
plot(1e3*n(k), sin(2*pi*430*n(k)), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
xlabel('Time (ms)'); ylabel('Amplitude'); title('430 Hz and 70 Hz give the same samples'); ylim([-1.2 1.6]);
legend('430 Hz', '70 Hz, inverted', 'Samples at 500 Hz', 'Orientation', 'horizontal', 'Box', 'off');
nexttile; b = bar([before; after].', 'EdgeColor', 'none');
b(1).FaceColor = hue(2,:); b(2).FaceColor = hue(1,:);
set(gca, 'XTick', 1:3, 'XTickLabel', {'40 Hz', '90 Hz', '70 Hz (alias)'}); ylabel('Amplitude after sampling');
title('Effect of the anti-aliasing filter'); legend('Without filter', 'With filter', 'Box', 'off');
exportFigure(fig, root, '03_aliasing.png');

%% 5. Reconstruction of the wanted signal
rates = [150 170 185 200 250 350 500 1000];     % highest wanted tone is 90 Hz
t = linspace(-0.05, 0.05, 4001);
err = zeros(numel(rates), 2);
for k = 1:numel(rates)
    ts = -4:1/rates(k):4;
    err(k,1) = rms(reconstruct(ts, wanted(ts), t, 'sinc') - wanted(t))/rms(wanted(t));
    err(k,2) = rms(reconstruct(ts, wanted(ts), t, 'hold') - wanted(t))/rms(wanted(t));
end
fprintf('\n--- 5. Reconstruction error, highest tone 90 Hz ---\n');
fprintf('%10s %14s %14s\n', 'fs (Hz)', 'Sinc (%)', 'Hold (%)');
fprintf('%10d %14.3f %14.1f\n', [rates; 100*err.']);
fig = newFigure('Reconstruction', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; ts = -4:1/250:4;  s = abs(ts) <= 0.03;
plot(1e3*t, wanted(t), 'LineWidth', 3.5); plot(1e3*t, reconstruct(ts, wanted(ts), t, 'sinc'), '--');
plot(1e3*t, reconstruct(ts, wanted(ts), t, 'hold'));
plot(1e3*ts(s), wanted(ts(s)), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
xlim([-20 20]); ylim([-1.7 2.4]); xlabel('Time (ms)'); ylabel('Amplitude'); title('Samples at 250 Hz');
legend('Original', 'Sinc', 'Zero-order hold', 'Samples', 'NumColumns', 2, 'Box', 'off');
nexttile; plot(rates, 100*err, '-o'); set(gca, 'YScale', 'log');
xline(180, ':', 'Nyquist rate', 'Color', grey, 'FontSize', 9, 'LabelOrientation', 'horizontal', ...
    'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
xlabel('Sampling rate (Hz)'); ylabel('Reconstruction error (%)'); title('Error against sampling rate');
legend('Sinc', 'Zero-order hold', 'Box', 'off');
exportFigure(fig, root, '04_reconstruction.png');
clear logCleaner
