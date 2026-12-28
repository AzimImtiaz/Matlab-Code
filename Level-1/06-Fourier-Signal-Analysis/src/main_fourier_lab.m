%MAIN_FOURIER_LAB Project 06: Fourier series and signal analysis.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'fourier_results.txt');
c = portfolioColours();
fprintf('PROJECT 06: FOURIER SERIES AND SIGNAL ANALYSIS LABORATORY\n');
T = 20e-3; f0 = 1/T; A = 1;

%% 1. Sine and cosine signals and their spectrum
fs = 1000; t = (0:199)/fs;                       % 10 periods of 50 Hz
x = 3*sin(2*pi*50*t) + 1.5*cos(2*pi*150*t) + 0.5*sin(2*pi*250*t);
[f, amp] = dftSpectrum(x, fs);
fprintf('\n--- 1. DFT of 3 sin(50 Hz) + 1.5 cos(150 Hz) + 0.5 sin(250 Hz) ---\n');
for target = [50 150 250]
    fprintf('Amplitude at %3d Hz: %.6f\n', target, amp(abs(f - target) < 1e-9));
end
fprintf('Largest amplitude elsewhere: %.2e\n', max(amp(~ismember(round(f), [50 150 250]))));
fig = newFigure('Signals', [1000 400]);
td = linspace(0, 40e-3, 1000);
subplot(1,2,1); plot(1e3*td, 3*sin(2*pi*50*td), 1e3*td, 1.5*cos(2*pi*150*td), 1e3*td, 0.5*sin(2*pi*250*td));
plot(1e3*td, 3*sin(2*pi*50*td) + 1.5*cos(2*pi*150*td) + 0.5*sin(2*pi*250*td), 'k-', 'LineWidth', 1.2);
xlabel('Time (ms)'); ylabel('Amplitude'); title('Time domain'); ylim([-5 7.5]);
legend('3 sin, 50 Hz', '1.5 cos, 150 Hz', '0.5 sin, 250 Hz', 'Sum', 'NumColumns', 2, 'Location', 'north');
subplot(1,2,2); stem(f, amp, 'filled', 'MarkerSize', 4, 'Color', c(1,:)); xlabel('Frequency (Hz)'); ylabel('Amplitude'); title('Frequency domain (DFT)');
exportFigure(fig, root, '01_time_and_frequency.png');

%% 2. Numerical against hand-derived coefficients
types = {'square', 'sawtooth', 'triangle', 'halfwave', 'fullwave'};
titles = {'Square', 'Sawtooth', 'Triangle', 'Half-wave rectified', 'Full-wave rectified'};
Nmax = 50;
fprintf('\n--- 2. Largest coefficient error, harmonics 0 to %d ---\n', Nmax);
for k = 1:5
    wave = @(t) periodicWave(types{k}, t, T, A);
    [a0, a, b] = fourierCoefficients(wave, T, Nmax);
    [e0, ea, eb] = analyticCoefficients(types{k}, Nmax, A);
    fprintf('%-20s %.3e\n', titles{k}, max(abs([a0-e0, a-ea, b-eb])));
end
[~, ~, b] = fourierCoefficients(@(t) periodicWave('square', t, T, A), T, 9);
[~, ~, be] = analyticCoefficients('square', 9, A);
fprintf('Square wave b(n):\n%4s %14s %14s\n', 'n', 'Integrated', '4A/(n*pi)');
fprintf('%4d %14.8f %14.8f\n', [1:2:9; b(1:2:9); be(1:2:9)]);

%% 3. Reconstruction with more harmonics
tp = linspace(-T/2, 3*T/2, 8001);
counts = [1 5 25];
fig = newFigure('Reconstruction', [1050 700]);
for r = 1:2
    type = types{2*r - 1};                       % square, then triangle
    [a0, a, b] = fourierCoefficients(@(t) periodicWave(type, t, T, A), T, Nmax);
    for j = 1:3
        subplot(2, 3, 3*(r-1) + j); n = 1:counts(j);
        plot(1e3*tp, periodicWave(type, tp, T, A), 'Color', [0.6 0.6 0.6]);
        plot(1e3*tp, reconstructSignal(a0, a(n), b(n), T, tp), 'Color', c(1,:), 'LineWidth', 1.2);
        ylim([-1.4 1.4]); xlim([-10 30]);
        if r == 2, xlabel('Time (ms)'); end
        if j == 1, ylabel('Amplitude'); end
        title(sprintf('%s, harmonics up to %d', titles{2*r - 1}, counts(j)));
    end
end
exportFigure(fig, root, '02_reconstruction.png');

%% 4. Approximation error and the Gibbs overshoot
Nerr = 200;
meanSquare = [1 1/3 1/3 1/4 1/2] * A^2;          % exact mean of f^2
fprintf('\n--- 3. RMS error after N harmonics ---\n');
fprintf('%-20s %10s %10s %10s %10s\n', 'Waveform', 'N = 1', 'N = 5', 'N = 25', 'N = 101');
fig = newFigure('Error', [1050 420]);
subplot(1,2,1);
for k = 1:5
    [a0, a, b] = analyticCoefficients(types{k}, Nerr, A);
    e = partialSumRmse(meanSquare(k), a0, a, b);
    fprintf('%-20s %10.6f %10.6f %10.6f %10.6f\n', titles{k}, e([1 5 25 101]));
    loglog(1:Nerr, e, 'Color', c(k,:), 'DisplayName', titles{k});
end
set(gca, 'XScale', 'log', 'YScale', 'log'); xlabel('Highest harmonic N'); ylabel('RMS error');
title('Waves with jumps converge slowly'); legend('Location', 'southwest');
fine = linspace(0, T/2, 200001);
subplot(1,2,2);
fprintf('Square-wave peak (the wave itself is 1):\n');
for j = 1:3
    N = [9 49 199]; N = N(j);
    [a0, a, b] = analyticCoefficients('square', N, A);
    s = reconstructSignal(a0, a, b, T, fine);
    fprintf('N = %3d: peak %.6f, overshoot %.3f %% of the jump\n', N, max(s), 100*(max(s) - 1)/2);
    show = fine <= 3e-3;
    plot(1e3*fine(show), s(show), 'DisplayName', sprintf('N = %d', N), 'LineWidth', 1.2);
end
gibbs = 2/pi*integral(@(x) sin(x)./x, 0, pi);
fprintf('Gibbs limit: peak %.6f, overshoot %.3f %% of the jump\n', gibbs, 100*(gibbs-1)/2);
yline(gibbs, 'k--', 'Gibbs limit', 'HandleVisibility', 'off'); ylim([0.6 1.25]);
xlabel('Time (ms)'); ylabel('Amplitude'); title('Overshoot gets narrower, not smaller'); legend('Location', 'southeast');
exportFigure(fig, root, '03_error_and_gibbs.png');

%% 5. Harmonic spectra
fig = newFigure('Spectra', [1050 560]);
for k = 1:5
    [a0, a, b] = fourierCoefficients(@(t) periodicWave(types{k}, t, T, A), T, 15);
    subplot(2,3,k); stem((0:15)*f0, [abs(a0) hypot(a, b)], 'filled', 'MarkerSize', 4, 'Color', c(1,:));
    title(titles{k}); xlabel('Frequency (Hz)'); ylabel('Amplitude'); ylim([0 1.4]);
end
exportFigure(fig, root, '04_harmonic_spectra.png');
clear logCleaner
