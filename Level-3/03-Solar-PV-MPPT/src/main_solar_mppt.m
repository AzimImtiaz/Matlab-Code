%MAIN_SOLAR_MPPT Level-3 Project 03: PV string, boost converter and MPPT.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'solar_mppt_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
m = fitModule(moduleDatasheet());  b = converterData();
fprintf('LEVEL-3 PROJECT 03: SOLAR PV MPPT AND POWER CONVERSION\n');

%% 1. Module model
fprintf('\n--- 1. KC200GT single-diode model ---\n');
fprintf('Rs = %.4f ohm, Rsh = %.1f ohm, Iph = %.4f A, I0 = %.4g A\n', m.Rs, m.Rsh, m.Iph, m.I0);
fprintf('Villalva et al. (2009): Rs = 0.221 ohm, Rsh = 415.4 ohm\n');
one = stringCurve(m, 1000, m.Tref, 20000);
fprintf('Maximum power %.2f W at %.2f V (data sheet: %.2f W at %.1f V)\n', ...
    one.Pmp, one.Vmp, m.Vmp*m.Imp, m.Vmp);
fig = newFigure('Module curves', [1100 720]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
axs = [nexttile(1) nexttile(2) nexttile(3) nexttile(4)];
Glist = [1000 800 600 400 200];
for k = 1:5
    G = Glist(k);
    c = stringCurve(m, G, m.Tref);
    plot(axs(1), c.V, c.I, 'Color', hue(k,:), 'DisplayName', sprintf('%d W/m^2', G));
    plot(axs(3), c.V, c.V.*c.I, 'Color', hue(k,:));
    plot(axs(3), c.Vmp, c.Pmp, 'k.', 'MarkerSize', 12);
end
for k = 1:4
    T = 25*(k - 1);
    c = stringCurve(m, 1000, T + 273.15);
    plot(axs(2), c.V, c.I, 'Color', hue(k,:), 'DisplayName', sprintf('%d %sC', T, char(176)));
    plot(axs(4), c.V, c.V.*c.I, 'Color', hue(k,:));  plot(axs(4), c.Vmp, c.Pmp, 'k.', 'MarkerSize', 12);
    fprintf('%2d degC: Voc %.2f V, Pmax %.1f W\n', T, c.Voc, c.Pmp);
end
title(axs(1), ['Irradiance, 25 ' char(176) 'C']);  title(axs(2), 'Cell temperature, 1000 W/m^2');
title(axs(3), 'Maximum power points marked');
for k = 1:2, ylabel(axs(k), 'Current (A)');  ylim(axs(k), [0 9]);  legend(axs(k), 'Location', 'southwest'); end
for k = 3:4, ylabel(axs(k), 'Power (W)');  ylim(axs(k), [0 240]); end
for k = 1:4, xlabel(axs(k), 'Voltage (V)');  xlim(axs(k), [0 37]); end
exportFigure(fig, root, '01_module_curves.png');

%% 2. Partial shading of the four-module string
fprintf('\n--- 2. Partial shading, four modules in series ---\n');
cases = {[1000 1000 1000 1000], [1000 1000 500 200], [1000 700 400 200]};
fig = newFigure('Partial shading', [1050 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
for k = 1:3
    q = cases(k);  c = stringCurve(m, q{1}, m.Tref);
    label = strjoin(string(q{1}), ' / ');
    fprintf('%-24s W/m^2: peaks %s W, sum of single modules %.0f W\n', label, ...
        strjoin(compose('%.0f', c.peakPower), ', '), sum(arrayfun(@(g) stringCurve(m, g, m.Tref).Pmp, q{1})));
    plot(ax1, c.V, c.I, 'Color', hue(k,:), 'DisplayName', label);
    plot(ax2, c.V, c.V.*c.I, 'Color', hue(k,:));  plot(ax2, c.Vmp, c.Pmp, 'k.', 'MarkerSize', 14, 'HandleVisibility', 'off');
end
title(ax1, 'Current with bypass diodes');  ylabel(ax1, 'Current (A)');  legend(ax1, 'Box', 'off', 'Location', 'best');
title(ax2, 'Power: one peak per irradiance level');  ylabel(ax2, 'Power (W)');
xlabel(ax1, 'String voltage (V)');  xlabel(ax2, 'String voltage (V)');
exportFigure(fig, root, '02_partial_shading.png');

%% 3. Converter: switching model against averaged model
D = 0.47;
sw = simulateSwitching(m, b, 1000, m.Tref, D, 0.03);
hold_ = b;  hold_.D0 = D;
av = simulateTracking(m, hold_, @(s, v, i, q) deal(q.D0, 1), ...
    struct('G', @(t) 1000*ones(1, 4), 'T', @(t) m.Tref, 'tEnd', 0.4));
tail = sw.t > 0.025;
fprintf('\n--- 3. Converter at D = %.2f ---\n', D);
fprintf('Mean PV voltage: switching %.2f V, averaged %.2f V;  mean inductor current: %.3f A, %.3f A\n', ...
    mean(sw.v(tail)), av.v(end), mean(sw.iL(tail)), av.iL(end));
fprintf('Ripple: PV voltage %.2f V, inductor current %.2f A (formula V D T/L = %.2f A)\n', ...
    range_(sw.v(tail)), range_(sw.iL(tail)), mean(sw.v(tail))*D/b.fsw/b.L);
fig = newFigure('Switching', [900 560]);
tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
use = sw.t > 0.0298;  t0 = sw.t(find(use, 1));
nexttile;  stairs(1e6*(sw.t(use) - t0), double(sw.gate(use)));  ylabel('Gate');  ylim([-0.1 1.2]);
title('PWM signal and converter waveforms at D = 0.47');
nexttile;  plot(1e6*(sw.t(use) - t0), sw.iL(use));  ylabel('Inductor current (A)');
yline(av.iL(end), ':', 'averaged model', 'Color', grey);
nexttile;  plot(1e6*(sw.t(use) - t0), sw.v(use));  ylabel('PV voltage (V)');  xlabel('Time (\mus)');
yline(av.v(end), ':', 'averaged model', 'Color', grey);
exportFigure(fig, root, '03_switching.png');

%% 4. Trackers under four profiles
trackers = {@trackPerturb, @trackIncremental, @trackSwarm};
names = {'P&O', 'Incremental conductance', 'Particle swarm + P&O'};
profiles = {'steps', 'ramp', 'temperature', 'shading'};
run_ = cell(4, 3);
fprintf('\n--- 4. Energy from the string relative to the available energy (%%) ---\n');
fprintf('%-26s %9s %9s %12s %9s\n', 'Tracker', profiles{:});
for k = 1:3
    for j = 1:4, run_{j,k} = simulateTracking(m, b, trackers{k}, irradianceProfile(profiles{j})); end
    fprintf('%-26s %9.2f %9.2f %12.2f %9.2f\n', names{k}, cellfun(@(r) 100*r.efficiency, run_(:, k)));
end
fprintf('\nIntervals of the step profile and of the shading profile:\n');
fprintf('%-26s %-22s %12s %12s %10s %12s\n', 'Tracker', 'Interval', 'Settling (s)', 'Ripple (%)', 'Final (%)', 'Energy (%)');
spans = {1, 0, 1, 'start to 1000 W/m^2'; 1, 1, 2, '1000 to 400 W/m^2'; 1, 2, 3, '400 to 800 W/m^2'
    4, 0, 1.5, 'uniform'; 4, 1.5, 4.5, 'partial shading'};
for j = 1:size(spans, 1)
    for k = 1:3
        q = trackingMetrics(run_{spans{j,1}, k}, b, spans{j,2}, spans{j,3});
        fprintf('%-26s %-22s %12.2f %12.2f %10.2f %12.2f\n', names{k}, spans{j,4}, q.settling, q.ripple, q.final, q.efficiency);
    end
end
plotRuns(run_(1, :), names, 'Irradiance steps 1000, 400, 800 W/m^2');  exportFigure(gcf, root, '04_irradiance_steps.png');
plotRuns(run_(2, :), names, 'Irradiance ramp 300 to 1000 W/m^2');      exportFigure(gcf, root, '05_irradiance_ramp.png');
plotRuns(run_(3, :), names, ['Cell temperature rising from 25 to 55 ' char(176) 'C']);  exportFigure(gcf, root, '06_temperature.png');
plotRuns(run_(4, :), names, 'Partial shading 1000/1000/500/200 W/m^2 from 1.5 s');  exportFigure(gcf, root, '07_shading.png');

%% 5. Which shading patterns trap the conventional trackers?
rng(3);
patterns = 100*randi([2 10], 24, 4);
eff = zeros(24, 3);
for j = 1:24
    p = struct('G', @(t) patterns(j, :), 'T', @(t) m.Tref, 'tEnd', 3);
    for k = 1:3
        r = simulateTracking(m, b, trackers{k}, p);
        eff(j, k) = 100*mean(r.P(r.t > 2.8))/r.Pmax(end);
    end
end
fprintf('\n--- 5. 24 random static shading patterns: final power / global maximum (%%) ---\n');
for k = 1:3
    fprintf('%-26s mean %.1f, worst %.1f, within 2 %% of the maximum in %d of 24\n', ...
        names{k}, mean(eff(:,k)), min(eff(:,k)), nnz(eff(:,k) > 98));
end
fig = newFigure('Random patterns', [950 380]);
bar(eff);  legend(names, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
xlabel('Shading pattern');  ylabel('Final power / global maximum (%)');  title('24 random shading patterns');
exportFigure(fig, root, '08_random_patterns.png');

%% 6. Simulink cross-check of the P&O run
if license('test', 'Simulink')
    file = fullfile(root, 'simulink', 'pv_mppt.slx');
    buildTrackingModel(file, m, b, 2);
    ref = runTrackingModel(file);
    p = irradianceProfile('steps');  p.G = @(t) (1000 - 600*(t >= 1 - 1e-9))*ones(1, 4);  p.tEnd = 2;
    mine = simulateTracking(m, b, @trackPerturb, p);
    [t, j] = unique(ref.t);  P = interp1(t, ref.P(j), mine.t, 'linear', 'extrap');
    fprintf('\n--- 6. P&O in Simulink, 2 s with an irradiance step ---\n');
    fprintf('Energy: this code %.2f J, Simulink %.2f J (difference %.3f %%)\n', ...
        trapz(mine.t, mine.P), trapz(mine.t, P), 100*abs(trapz(mine.t, P)/trapz(mine.t, mine.P) - 1));
    fig = newFigure('Simulink check', [900 400]);
    plot(mine.t, mine.P, 'LineWidth', 3);  plot(mine.t, P, '--');
    legend('This project', 'Simulink', 'Box', 'off', 'Location', 'southeast');
    title('P&O tracking: PV power');  xlabel('Time (s)');  ylabel('Power (W)');
    exportFigure(fig, root, '09_simulink_check.png');
    load_system(file);
    print('-spv_mppt', '-dpng', '-r150', fullfile(root, 'figures', '10_simulink_model.png'));
    close_system('pv_mppt', 0);
end
clear logCleaner

function y = range_(x), y = max(x) - min(x); end

function plotRuns(r, names, heading)
fig = newFigure(heading, [950 620]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
stairs(ax1, r{1}.tD, r{1}.Pmax, 'k:', 'LineWidth', 1.2, 'DisplayName', 'available');
ax1.ColorOrderIndex = 1;
for k = 1:numel(r)
    plot(ax1, r{k}.t(1:20:end), r{k}.P(1:20:end), 'LineWidth', 1.2, 'DisplayName', names{k});
    stairs(ax2, r{k}.tD, r{k}.D);
end
title(ax1, heading);  ylabel(ax1, 'PV power (W)');  ylim(ax1, [0 inf]);
legend(ax1, 'Box', 'off', 'Location', 'southeast');
ylabel(ax2, 'Duty cycle');  xlabel(ax2, 'Time (s)');  ylim(ax2, [0 1]);
linkaxes([ax1 ax2], 'x');  xlim(ax1, [0 r{1}.t(end)]);
end
