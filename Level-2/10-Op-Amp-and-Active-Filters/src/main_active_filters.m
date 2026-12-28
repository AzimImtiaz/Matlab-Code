%MAIN_ACTIVE_FILTERS Level-2 Project 10: op-amp limits and anti-aliasing filter.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'active_filters_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 10: OP-AMP AND ACTIVE FILTER DESIGN\n');
amps = [opAmp('741') opAmp('TL07x')];
dB = @(H) 20*log10(abs(H));

%% 1. Limits of a real op-amp
fprintf('\n--- 1. Op-amp limits ---\n%-8s %20s %20s %26s\n', 'Type', 'Bandwidth, gain 1', ...
    'Bandwidth, gain 100', 'Undistorted 10 V peak to');
for a = amps
    fprintf('%-8s %16.0f kHz %16.0f kHz %22.1f kHz\n', a.name, a.GBW/1e3, a.GBW/1e5, a.SR/(2*pi*10)/1e3);
end
fig = newFigure('Op-amp', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; f = logspace(0, 7, 300);  a = amps(1);
plot(f, dB(a.A0./(1 + 1i*f*a.A0/a.GBW)), '--', 'Color', grey);
for G = [100 10 1], plot(f, dB(closedLoopGain(a, G, f))); end
set(gca, 'XScale', 'log'); ylim([-20 120]); xticks(10.^(0:7));
xlabel('Frequency (Hz)'); ylabel('Gain (dB)'); title('741: gain times bandwidth is constant');
legend('Open loop', 'Gain 100', 'Gain 10', 'Gain 1', 'Box', 'off');
nexttile; r = readtable(fullfile(root, 'ltspice', 'slew_reference.csv'));
v = follower(a, @(t) 10*sin(2*pi*20e3*t), r.time);
fprintf('741 follower, 10 V peak at 20 kHz: output peak %.2f V; LTspice differs by at most %.2f mV\n', ...
    max(v(r.time > 1e-4)), 1e3*max(abs(v - r.vout)));
plot(1e6*r.time, r.vin, '--', 'Color', grey); plot(1e6*r.time, v);
plot(1e6*r.time(1:12:end), r.vout(1:12:end), 'o', 'Color', hue(2,:), 'MarkerSize', 5);
xlabel('Time (\mus)'); ylabel('Voltage (V)'); title('741 follower at 20 kHz: slew limited'); ylim([-11 16]);
legend('Input', 'Output', 'LTspice', 'Orientation', 'horizontal', 'Location', 'north', 'Box', 'off');
exportFigure(fig, root, '01_op_amp_limits.png');

%% 2. Filter design
spec = filterSpec();
types = {'butterworth', 'chebyshev'};  names = {'Butterworth', 'Chebyshev'};
g = cell(1, 2);  s = cell(1, 2);
fprintf('\n--- 2. Filter: within %.1f dB up to %.1f kHz, %d dB down at %d kHz ---\n', ...
    spec.limit, spec.fp/1e3, spec.As, spec.fs/1e3);
f = logspace(2, 5, 500);
fig = newFigure('Filters', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax(1) = nexttile;  ax(2) = nexttile;
for k = 1:2
    n = filterOrder(types{k}, spec);
    s{k} = filterSections(types{k}, n, spec);
    g{k} = designStages(s{k}, spec.C2, true);
    H = idealResponse(g{k}, [linspace(0, spec.fp, 400) spec.fs]);
    fprintf('%s, order %d, %d op-amps\n', names{k}, n, numel(g{k}));
    fprintf('%10s %8s %10s %10s %8s %8s\n', 'f0 (Hz)', 'Q', 'R1 (kohm)', 'R2 (kohm)', 'C1 (nF)', 'C2 (nF)');
    for j = 1:numel(g{k})
        fprintf('%10.0f %8.3f %10.2f %10.2f %8.1f %8.1f\n', s{k}(j).w0/2/pi, s{k}(j).Q, ...
            g{k}(j).R1/1e3, g{k}(j).R2/1e3, g{k}(j).C1*1e9, g{k}(j).C2*1e9);
    end
    fprintf('  passband %.2f to %.2f dB, at %d kHz %.1f dB\n', min(dB(H(1:end-1))), max(dB(H(1:end-1))), spec.fs/1e3, dB(H(end)));
    plot(ax(1), f/1e3, dB(idealResponse(g{k}, f)));
    plot(ax(2), f/1e3, dB(idealResponse(g{k}, f)));
end
fill(ax(1), [3.4 0.1 0.1 3.4], [-5 -5 -1 -1], grey, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
fill(ax(1), [3.4 0.1 0.1 3.4], [3 3 1 1], grey, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
fill(ax(2), [10 100 100 10], [0 0 -40 -40], grey, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
xlim(ax(1), [0 5]); ylim(ax(1), [-5 3]); title(ax(1), 'Passband'); legend(ax(1), [names {'Not allowed'}], 'Location', 'southwest', 'Box', 'off');
set(ax(2), 'XScale', 'log'); xlim(ax(2), [1 100]); ylim(ax(2), [-120 10]); xticks(ax(2), [1 3.4 10 100]); title(ax(2), 'Stopband');
for q = ax, xlabel(q, 'Frequency (kHz)'); ylabel(q, 'Gain (dB)'); end
exportFigure(fig, root, '02_filter_design.png');
writeNetlist(fullfile(root, 'ltspice', 'active_filters.cir'), g, amps);

%% 3. Time domain
t = linspace(0, 2e-3, 1000);  f = linspace(0, spec.fp, 300);
fprintf('\n--- 3. Time domain ---\n');
fig = newFigure('Time', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax(1) = nexttile;  ax(2) = nexttile;
for k = 1:2
    r = stepAndDelay(s{k}, t, f);
    plot(ax(1), t*1e3, r.v);  plot(ax(2), f/1e3, r.delay*1e6);
    fprintf('%-12s overshoot %.1f %%, delay %.0f us at low frequency, up to %.0f us in the passband\n', ...
        names{k}, 100*(max(r.v) - 1), 1e6*r.delay(1), 1e6*max(r.delay));
end
xlabel(ax(1), 'Time (ms)'); ylabel(ax(1), 'Output (V)'); title(ax(1), 'Step response'); legend(ax(1), names, 'Location', 'southeast', 'Box', 'off');
xlabel(ax(2), 'Frequency (kHz)'); ylabel(ax(2), 'Group delay (\mus)'); title(ax(2), 'Delay is not equal for all frequencies'); ylim(ax(2), [0 700]);
exportFigure(fig, root, '03_time_domain.png');

%% 4. Real op-amps
r = readtable(fullfile(root, 'ltspice', 'filters_reference.csv'));
f = r.frequency.';
fprintf('\n--- 4. Real op-amps ---\n%-12s %-6s %16s %16s %16s %14s\n', 'Filter', 'Type', 'at 3.4 kHz (dB)', ...
    'at 10 kHz (dB)', 'at 10 MHz (dB)', 'LTspice (dB)');
fig = newFigure('Real', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:2
    nexttile; plot(f, dB(idealResponse(g{k}, f)), '--', 'Color', grey);
    for j = 1:2
        H = realResponse(g{k}, amps(j), f);
        ref = r.([types{k} '_' amps(j).name '_dB']).';
        plot(f, dB(H), 'Color', hue(j,:));
        plot(f(1:4:end), ref(1:4:end), 'o', 'Color', hue(j,:), 'MarkerSize', 5);
        fprintf('%-12s %-6s %16.2f %16.2f %16.1f %14.1e\n', names{k}, amps(j).name, ...
            dB(realResponse(g{k}, amps(j), [spec.fp spec.fs 1e7])), max(abs(dB(H) - ref)));
    end
    set(gca, 'XScale', 'log'); ylim([-200 20]); xlim([100 1e7]); xticks(10.^(2:7));
    xlabel('Frequency (Hz)'); ylabel('Gain (dB)'); title(names{k});
    if k == 1, legend('Ideal op-amp', '741', '741, LTspice', 'TL07x', 'TL07x, LTspice', 'Location', 'southwest', 'Box', 'off'); end
end
exportFigure(fig, root, '04_real_op_amps.png');

%% 5. Component tolerance
fprintf('\n--- 5. Yield of 2000 units, 1 %% resistors ---\n%-12s', 'Capacitors');
tol = [0.10 0.05 0.02];
fprintf(' %8.0f %%', 100*tol); fprintf('\n');
fig = newFigure('Yield', [1100 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:2
    fprintf('%-12s', names{k});
    nexttile;
    for c = tol
        y = toleranceYield(g{k}, spec, 0.01, c, 2000);
        fprintf(' %8.1f %%', 100*y.yield);
        histogram(y.pass, 0:0.1:4, 'EdgeColor', 'none', 'FaceAlpha', 0.6);
    end
    fprintf('\n');
    xline(spec.limit, '--', 'limit', 'Color', grey, 'FontSize', 9);
    xlabel('Largest passband error (dB)'); ylabel('Units'); title(names{k});
    legend(compose('%.0f %% capacitors', 100*tol), 'Box', 'off');
end
exportFigure(fig, root, '05_tolerance.png');
clear logCleaner
