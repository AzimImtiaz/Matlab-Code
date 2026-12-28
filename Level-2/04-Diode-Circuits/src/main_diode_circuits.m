%MAIN_DIODE_CIRCUITS Level-2 Project 04: rectifiers, filter, Zener, clipper, clamper.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'diode_circuits_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 04: DIODE CIRCUITS\n');
p = circuitData();
theta = 2*pi*(0:3999)/4000;
vs = p.Vm*sin(theta);
ms = 1e3*(0:3999)/4000/p.f;

%% 1. Unfiltered rectifiers
fprintf('\n--- 1. Rectifiers, 12 V rms secondary, %d ohm load ---\n', p.RL);
fprintf('%-10s %10s %10s %14s %14s\n', 'Type', 'DC (V)', 'Ideal (V)', 'Efficiency (%)', 'Ripple factor');
types = {'half', 'bridge'};  ideal = p.Vm*[1 2]/pi;
fig = newFigure('Rectifiers', [900 420]);
plot(ms, vs, ':', 'Color', grey);
for k = 1:2
    r = rectifier(p, types{k}, vs);
    plot(ms, r.v, 'Color', hue(k,:));
    fprintf('%-10s %10.2f %10.2f %14.1f %14.3f\n', types{k}, r.dc, ideal(k), 100*r.eff, r.ripple);
end
fprintf('Ideal limits: efficiency 40.5 %% and 81.1 %%, ripple factor 1.211 and 0.483\n');
xlabel('Time (ms)'); ylabel('Voltage (V)'); title('Unfiltered rectifiers');
legend('Secondary voltage', 'Half-wave output', 'Bridge output', 'Location', 'southwest', 'Box', 'off');
exportFigure(fig, root, '01_rectifiers.png');

%% 2. Reservoir capacitor
fprintf('\n--- 2. Bridge with reservoir capacitor, 50 mA load ---\n');
fprintf('%10s %12s %14s %14s %12s\n', 'C (uF)', 'Ripple (V)', 'I/(2fC) (V)', 'Peak diode (A)', 'Surge (A)');
Cs = [100 220 470 1000 2200]*1e-6;  I = 0.05;
out = zeros(numel(Cs), 4);
% Constant current above 1 V, proportional to voltage below it
loadCurrent = @(v) I*min(max(v, 0), 1);
for k = 1:numel(Cs)
    r = simulateFilter(p, Cs(k), loadCurrent, 0.3);
    out(k,:) = [r.vMax - r.vMin, I/(2*p.f*Cs(k)), r.iPeak, r.iSurge];
    fprintf('%10.0f %12.3f %14.3f %14.2f %12.1f\n', 1e6*Cs(k), out(k,:));
end
fig = newFigure('Filter', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for k = [1 3 5]
    r = simulateFilter(p, Cs(k), loadCurrent, 0.1);
    plot(1e3*r.t, r.v);
end
xlabel('Time (ms)'); ylabel('Capacitor voltage (V)'); title('Start-up and ripple'); ylim([0 18]);
legend(compose('%d \\muF', round(1e6*Cs([1 3 5]))), 'Location', 'southeast', 'Box', 'off');
nexttile;
loglog(1e6*Cs, out(:,1), '-o', 1e6*Cs, out(:,2), '--', 'MarkerFaceColor', hue(1,:));
set(gca, 'XScale', 'log', 'YScale', 'log', 'XTick', round(1e6*Cs), 'YTick', [0.2 0.5 1 2 5]); ylim([0.15 6]); xlim([90 2500]);
xlabel('Capacitance (\muF)'); ylabel('Peak-to-peak ripple (V)'); title('Ripple and the hand formula');
legend('Simulated', 'I/(2fC)', 'Box', 'off');
exportFigure(fig, root, '02_reservoir_capacitor.png');

%% 3. Zener-regulated supply, mains -10 % to +10 %
low = p;   low.Vm = 0.9*p.Vm;
high = p;  high.Vm = 1.1*p.Vm;
rLow = simulateFilter(low, p.C, @(v) (p.ILmax + p.IzMin)*min(max(v, 0), 1), 0.3);
rHigh = simulateFilter(high, p.C, @(v) v/1e5, 0.3);
s = designRegulator(p, rLow.vMin, rHigh.vMax);
RLmin = 5/p.ILmax;
fprintf('\n--- 3. Zener-regulated supply, 0 to %.0f mA, mains +/-10 %% ---\n', 1e3*p.ILmax);
fprintf('Capacitor voltage range: %.2f V to %.2f V\n', rLow.vMin, rHigh.vMax);
fprintf('Series resistor between %.0f and %.0f ohm, chosen %d ohm\n', s.Rmin, s.Rmax, s.R);
fprintf('Resistor dissipation below %.2f W\n', s.PR);
a = zenerRegulator(p, rLow.vMin, s.R, RLmin);
b = zenerRegulator(p, rHigh.vMax, s.R, Inf);
fprintf('Worst cases: %.3f V with %.1f mA in the Zener; %.3f V with %.2f W in the Zener\n', ...
    a.vo, 1e3*a.iz, b.vo, b.pz);
r = simulateFilter(p, p.C, @(v) zenerRegulator(p, v, s.R, RLmin).iin, 0.2);
vo = zenerRegulator(p, r.v, s.R, RLmin).vo;
last = r.t > 0.18;
rin = max(r.v(last)) - min(r.v(last));  rout = max(vo(last)) - min(vo(last));
fprintf('Nominal mains, full load: ripple %.2f V before and %.1f mV after regulation (%.0f times less)\n', ...
    rin, 1e3*rout, rin/rout);
fig = newFigure('Regulator', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(1e3*r.t, r.v, 1e3*r.t, vo); xlim([0 100]); ylim([0 18]);
xlabel('Time (ms)'); ylabel('Voltage (V)'); title('Regulated supply at full load');
legend('Capacitor', 'Regulated output', 'Location', 'east', 'Box', 'off');
nexttile; IL = linspace(0, 0.09, 400);
for V = [rLow.vMin rHigh.vMax]
    RL = arrayfun(@(i) loadFor(p, V, s.R, i), IL);
    plot(1e3*IL, RL);
end
xline(1e3*p.ILmax, ':', 'design limit', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off', ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal');
xlabel('Load current (mA)'); ylabel('Output voltage (V)'); title('Load characteristic'); ylim([0 7]);
legend('Lowest input', 'Highest input', 'Location', 'southwest', 'Box', 'off');
exportFigure(fig, root, '03_zener_regulator.png');

%% 4. Clipper and clamper
vi = p.clip.Vm*sin(theta);
vo = clipper(p, vi);
c = simulateClamper(p, 0.2);
last = c.t > 0.16;
fprintf('\n--- 4. Clipper and clamper ---\n');
fprintf('Clipper: +/-%d V input limited to %.2f V and %.2f V\n', p.clip.Vm, max(vo), min(vo));
fprintf('Clamper: +/-%d V input moved to %.2f V ... %.2f V\n', p.clamp.Vm, min(c.vo(last)), max(c.vo(last)));
fig = newFigure('Wave shaping', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(ms, vi, ':', 'Color', grey); plot(ms, vo, 'Color', hue(1,:));
xlabel('Time (ms)'); ylabel('Voltage (V)'); title('Two-sided clipper');
legend('Input', 'Output', 'Box', 'off');
nexttile; plot(1e3*c.t, c.vi, ':', 'Color', grey); plot(1e3*c.t, c.vo, 'Color', hue(1,:)); xlim([0 100]);
xlabel('Time (ms)'); ylabel('Voltage (V)'); title('Positive clamper'); ylim([-6 13]);
legend('Input', 'Output', 'Location', 'northeast', 'Orientation', 'horizontal', 'Box', 'off');
exportFigure(fig, root, '04_clipper_clamper.png');

%% 5. Comparison with LTspice
ref = readtable(fullfile(root, 'ltspice', 'reference.csv'));
v = interp1(r.t, r.v, ref.time);
w = 2*pi*p.f*ref.time.';
fprintf('\n--- 5. Largest difference from LTspice over 200 ms ---\n');
gap = @(x, y) 1e3*max(abs(x(:) - y(:)));
fprintf('Half-wave %.2f mV, bridge %.2f mV, clipper %.2f mV\n', ...
    gap(rectifier(p, 'half', p.Vm*sin(w)).v, ref.hout), ...
    gap(rectifier(p, 'bridge', p.Vm*sin(w)).v, ref.bout), ...
    gap(clipper(p, p.clip.Vm*sin(w)), ref.kout));
fprintf('Capacitor %.2f mV, regulated output %.2f mV, clamper %.2f mV\n', gap(v, ref.cap), ...
    gap(zenerRegulator(p, v, s.R, RLmin).vo, ref.reg), gap(interp1(c.t, c.vo, ref.time), ref.mout));
clear logCleaner

function vo = loadFor(p, V, R, IL)
% Output voltage at a given load current (0 when the supply cannot give it).
vo = V - R*IL;                                  % Zener off
if vo > p.Vz0, vo = (V/R - IL + p.Vz0/p.rz)/(1/R + 1/p.rz); end
vo = max(vo, 0);
end
