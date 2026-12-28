%MAIN_STABILITY_OSCILLATORS Level-2 Project 11: feedback stability and oscillators.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'stability_oscillators_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 11: FEEDBACK AMPLIFIER STABILITY AND OSCILLATORS\n');
dB = @(x) 20*log10(abs(x));

%% 1. Amplifier without compensation
a = amplifierData();
none = zeros(1, 0);
Tc = criticalLoopGain(a.fp);
fprintf('\n--- 1. Three-pole amplifier, 100 dB, poles at 0.1, 1 and 10 MHz ---\n');
fprintf('Largest stable loop gain %.1f, so the closed-loop gain must be above %.0f\n', Tc, a.A0/Tc);
fprintf('%14s %18s %14s %18s\n', 'Closed loop', 'Phase margin (deg)', 'Gain margin', 'Rightmost pole');
f = logspace(3, 8, 400);
fig = newFigure('Uncompensated', [1100 440]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax(1) = nexttile;  ax(2) = nexttile;
G = [10000 1000 100];
for k = 1:3
    L = struct('T0', a.A0/G(k), 'fp', a.fp, 'fz', none);
    m = stabilityMargins(L);
    fprintf('%14d %18.1f %11.1f dB %14.2e /s\n', G(k), m.pm, m.gm, max(real(closedLoopPoles(L))));
    plot(ax(1), f, dB(loopGain(L, f)));
    T = loopGain(L, logspace(4, 9, 2000));
    plot(ax(2), real(T), imag(T));
end
yline(ax(1), 0, ':', 'Color', grey); xline(ax(1), stabilityMargins(L).f180, ':', '-180\circ', 'Color', grey, 'FontSize', 9);
set(ax(1), 'XScale', 'log'); ylim(ax(1), [-60 70]); xticks(ax(1), 10.^(3:8));
xlabel(ax(1), 'Frequency (Hz)'); ylabel(ax(1), 'Loop gain (dB)'); title(ax(1), 'Loop gain');
legend(ax(1), compose('Gain %d', G), 'Location', 'southwest', 'Box', 'off');
plot(ax(2), -1, 0, 'k+', 'MarkerSize', 10, 'LineWidth', 1.6);
xlim(ax(2), [-3 1]); ylim(ax(2), [-2.5 1.5]);
xlabel(ax(2), 'Real part'); ylabel(ax(2), 'Imaginary part'); title(ax(2), 'Nyquist plot near the point -1');
exportFigure(fig, root, '01_uncompensated.png');

%% 2. Compensation for unity gain
methods = {'added', 'moved', 'miller'};  labels = {'Additional pole', 'First pole moved', 'Miller capacitor'};
fprintf('\n--- 2. Compensation for a follower with 60 deg phase margin ---\n');
fprintf('%-18s %16s %16s %16s\n', 'Method', 'First pole (Hz)', 'Bandwidth (kHz)', 'Gain margin (dB)');
f = logspace(-1, 8, 500);
fig = newFigure('Compensation', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(f, dB(loopGain(struct('T0', a.A0, 'fp', a.fp, 'fz', none), f)), '--', 'Color', grey);
for k = 1:3
    [L, x] = compensate(a, methods{k}, 60);
    m = stabilityMargins(L);
    fprintf('%-18s %16.2f %16.0f %16.1f\n', labels{k}, min(L.fp), m.fc/1e3, m.gm);
    plot(f, dB(loopGain(L, f)));
end
fprintf('Miller capacitor %.0f pF: poles move from 0.1 and 1 MHz to %.1f Hz and %.1f MHz\n', ...
    1e12*x, L.fp(1), L.fp(2)/1e6);
yline(0, ':', 'Color', grey, 'HandleVisibility', 'off');
set(gca, 'XScale', 'log'); ylim([-40 110]); xticks(10.^(0:2:8));
xlabel('Frequency (Hz)'); ylabel('Loop gain (dB)'); title('Three ways to 60\circ phase margin');
legend([{'No compensation'} labels], 'Location', 'southwest', 'Box', 'off');
nexttile; C = logspace(-14, -9, 200);  p = zeros(200, 2);
for k = 1:200, p(k,:) = millerPoles(a, C(k)); end
plot(C*1e12, p(:,1)); plot(C*1e12, p(:,2)); xline(1e12*x, ':', 'chosen', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off');
set(gca, 'XScale', 'log', 'YScale', 'log'); xlabel('Miller capacitor (pF)'); ylabel('Pole frequency (Hz)');
title('Pole splitting'); legend('First pole', 'Second pole', 'Location', 'west', 'Box', 'off');
exportFigure(fig, root, '02_compensation.png');

%% 3. Follower with a capacitive load
o = struct('A0', 2e5, 'GBW', 3e6, 'Ro', 125);
fprintf('\n--- 3. TL07x-type follower with capacitive load ---\n');
fprintf('%10s %18s %14s %24s\n', 'Load (nF)', 'Phase margin (deg)', 'Overshoot', 'Resistor for 60 deg (ohm)');
t = linspace(0, 100e-6, 20001);
for CL = [0.1 1 10 100]*1e-9
    L = followerLoop(o, CL, 0);
    fprintf('%10.1f %18.1f %12.0f %% %24.0f\n', CL*1e9, stabilityMargins(L).pm, ...
        100*max(max(closedLoopStep(L, t)) - 1, 0), isolationResistor(o, CL, 60));
end
r = readtable(fullfile(root, 'ltspice', 'load_reference.csv'));
x = max(r.time - 1.0005e-6, 0);
v1 = 100*closedLoopStep(followerLoop(o, 10e-9, 0), x);
v2 = 100*closedLoopStep(followerLoop(o, 10e-9, 30), x);
fprintf('Largest difference from LTspice for a 100 mV step: %.3f mV\n', ...
    max(abs([v1 - 1e3*r.direct; v2 - 1e3*r.isolated])));
fig = newFigure('Load', [760 430]);
plot(1e6*r.time, v1); plot(1e6*r.time, v2);
q = 1:12:numel(x);
plot(1e6*r.time(q), 1e3*r.direct(q), 'o', 'Color', hue(1,:), 'MarkerSize', 5);
plot(1e6*r.time(q), 1e3*r.isolated(q), 'o', 'Color', hue(2,:), 'MarkerSize', 5);
xlabel('Time (\mus)'); ylabel('Load voltage (mV)'); title('Follower with 10 nF load'); xlim([0 15]); ylim([0 220]);
legend('Direct', 'With 30 \Omega', 'LTspice', 'Box', 'off');
exportFigure(fig, root, '03_capacitive_load.png');

%% 4. Wien-bridge oscillator
w = wienData();
f0 = 1/(2*pi*w.R*w.C);
r = readtable(fullfile(root, 'ltspice', 'wien_reference.csv'));
s = simulateWien(w, r.time, 1e-3);
z = simulateWien(w, (0:1e-6:40e-3).', 1e-3);
k = z.t > 30e-3;
m = measureSine(z.t(k), z.vo(k));
fprintf('\n--- 4. Wien-bridge oscillator, start gain %.2f ---\n', 1 + (w.Rf1 + w.Rf2)/w.Rg);
fprintf('Frequency %.1f Hz (theory %.1f Hz), output %.2f V peak, distortion %.2f %%\n', m.f, f0, m.amplitude, 100*m.thd);
fprintf('Amplitude from the describing function: %.2f V\n', 3*wienAmplitude(w));
fprintf('Largest difference from LTspice over 40 ms: %.1f mV\n', 1e3*max(abs(s.vo - r.vout)));
fprintf('%16s %12s %14s %14s\n', 'Rf2 (kohm)', 'Start gain', 'Output (V)', 'Distortion');
Rf2 = [2.1 2.4 2.7 3.3 4.7 6.8]*1e3;  K = 1 + (w.Rf1 + Rf2)/w.Rg;  A = zeros(1, 6);  D = A;
for j = 1:6
    q = w;  q.Rf2 = Rf2(j);
    y = simulateWien(q, (0:2e-6:20e-3).', wienAmplitude(q));    % start near the final value
    n = measureSine(y.t(y.t > 14e-3), y.vo(y.t > 14e-3));
    A(j) = n.amplitude;  D(j) = 100*n.thd;
    fprintf('%16.1f %12.2f %14.2f %12.2f %%\n', Rf2(j)/1e3, K(j), A(j), D(j));
end
fig = newFigure('Wien', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(1e3*s.t, s.vo, 'LineWidth', 0.9); plot(1e3*r.time(1:37:end), r.vout(1:37:end), '.', 'Color', hue(2,:), 'MarkerSize', 9);
yline(3*wienAmplitude(w)*[-1 1], ':', 'Color', grey);
xlabel('Time (ms)'); ylabel('Output (V)'); title('Start from 1 mV'); ylim([-11 14]); xlim([0 30]);
legend('This project', 'LTspice', 'Describing function', 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
nexttile; plot(K, D, '-o', 'MarkerFaceColor', hue(1,:));
xlabel('Gain at the start'); ylabel('Distortion (%)'); title('More start gain, more distortion');
exportFigure(fig, root, '04_wien_bridge.png');

%% 5. Frequency accuracy
fprintf('\n--- 5. Frequency accuracy ---\nWien bridge with a 1 MHz op-amp:\n');
fprintf('%14s %14s %10s %12s\n', 'Design (Hz)', 'Real (Hz)', 'Error', 'Gain needed');
for q = [1e3 1e4 1e5]
    [fr, Kr] = wienWithOpAmp(q, 1e6);
    fprintf('%14.0f %14.0f %8.1f %% %12.3f\n', q, fr, 100*(fr/q - 1), Kr);
end
names = {'wien', 'shift'};  x0 = [1 1/sqrt(6)];  h = 1e-4;
fprintf('%-14s %14s %26s\n', 'Network', 'Gain needed', 'Phase slope (deg per %)');
for k = 1:2
    H = feedbackNetwork(names{k}, x0(k)*[1-h 1 1+h]);
    slope = rad2deg(angle(H(3)/H(1)))/(2*h)/100;
    fprintf('%-14s %14.1f %26.3f\n', names{k}, 1/abs(H(2)), slope);
end
clear logCleaner
