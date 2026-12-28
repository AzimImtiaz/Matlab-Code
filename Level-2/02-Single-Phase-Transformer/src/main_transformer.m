%MAIN_TRANSFORMER Level-2 Project 02: single-phase transformer analysis.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'transformer_results.txt');
hue = portfolioColours();
grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 02: SINGLE-PHASE TRANSFORMER\n');

%% 1. Equivalent circuit from the two tests
d = transformerData();
c = equivalentCircuit(d);
fprintf('\n--- 1. Equivalent circuit, %.0f kVA, %d:%d V, referred to the HV side ---\n', ...
    d.S/1e3, d.VH, d.VL);
fprintf('%-28s %10s %10s\n', '', 'ohm', 'per unit');
rows = {'Series resistance Req', 'Req'; 'Series reactance Xeq', 'Xeq'
        'Core-loss resistance Rc', 'Rc'; 'Magnetising reactance Xm', 'Xm'};
for k = 1:4
    fprintf('%-28s %10.4g %10.4g\n', rows{k,1}, c.(rows{k,2}), c.([rows{k,2} '_pu']));
end
v = virtualTests(c);
fprintf('Tests repeated on the full circuit: OC %.3f A, %.1f W (read %.2f A, %d W)\n', ...
    v.oc.I, v.oc.P, d.oc.I, d.oc.P);
fprintf('                                    SC %.2f V, %.1f W (read %d V, %d W)\n', ...
    v.sc.V, v.sc.P, d.sc.V, d.sc.P);

%% 2. Voltage regulation
o = optimumPoints(c);
fprintf('\n--- 2. Full-load voltage regulation ---\n');
fprintf('%-14s %12s %14s\n', 'Power factor', 'Exact (%)', 'Approx. (%)');
cases = {'0.8 lagging', 0.8; 'unity', 1; '0.8 leading', -0.8};
for k = 1:3
    s = loadPoint(c, 1, cases{k,2});
    fprintf('%-14s %12.3f %14.3f\n', cases{k,1}, 100*s.regulation, 100*s.regulationA);
end
fprintf('Highest at power factor %.3f lagging, zero at %.3f leading\n', ...
    o.pfMaxReg, -o.pfZeroReg);
x = linspace(0, 1.25, 200);
fig = newFigure('Regulation', [1000 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for k = 1:3
    plot(100*x, 100*loadPoint(c, x, cases{k,2}).regulation);
end
yline(0, ':', 'Color', grey, 'HandleVisibility', 'off');
xlabel('Load (% of rated kVA)'); ylabel('Voltage regulation (%)');
title('Regulation against load'); xlim([0 125]);
legend(cases(:,1), 'Location', 'northwest', 'Box', 'off');
nexttile;
phi = linspace(-89, 89, 400);                   % positive = lagging
pf = cosd(phi).*sign(phi);
plot(phi, 100*loadPoint(c, 1, pf).regulation);
yline(0, ':', 'Color', grey);
xline(acosd(o.pfMaxReg), ':', 'highest', 'Color', grey, 'FontSize', 9, ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal');
xline(-acosd(-o.pfZeroReg), ':', 'zero', 'Color', grey, 'FontSize', 9, ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal');
xlabel('Load angle (degrees, lagging positive)'); ylabel('Voltage regulation (%)');
title('Full load, all power factors'); xlim([-90 90]);
exportFigure(fig, root, '01_regulation.png');

%% 3. Losses and efficiency
s = loadPoint(c, 1, 0.8);
fprintf('\n--- 3. Losses and efficiency ---\n');
fprintf('Full load, 0.8 lagging: core %.1f W, copper %.1f W\n', s.Pcore, s.Pcopper);
fprintf('Efficiency %.3f %% (exact), %.3f %% (approximate)\n', 100*s.eff, 100*s.effA);
best = loadPoint(c, o.xMaxEff, 1);
fprintf('Highest at %.1f %% load, where copper loss = core loss = %d W: %.3f %% at unity pf\n', ...
    100*o.xMaxEff, d.oc.P, 100*best.effA);
x = linspace(0.02, 1.25, 400);
fig = newFigure('Efficiency', [1000 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
pfs = [1 0.8 0.6];
for k = 1:3
    plot(100*x, 100*loadPoint(c, x, pfs(k)).eff);
end
xline(100*o.xMaxEff, ':', 'copper = core', 'Color', grey, 'FontSize', 9, ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal', ...
    'HandleVisibility', 'off');
ylim([90 100]); xlabel('Load (% of rated kVA)'); ylabel('Efficiency (%)');
title('Efficiency'); xlim([0 125]); legend(compose('pf %.1f', pfs), 'Location', 'southeast', 'Box', 'off');
nexttile;
s = loadPoint(c, x, 1);
plot(100*x, s.Pcopper, 100*x, s.Pcore);
xlabel('Load (% of rated kVA)'); ylabel('Loss (W)'); title('Losses at unity power factor'); xlim([0 125]);
legend('Copper', 'Core', 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '02_efficiency.png');

%% 4. Inrush current
rated = sqrt(2)*c.I;                            % peak of rated current
worst = simulateInrush(c, 0, d.residual, 0.1);
best  = simulateInrush(c, 90, 0, 0.1);
h = harmonicContent(worst.t, worst.i, d.f, 0, 0:3);
fprintf('\n--- 4. Inrush current (assumed core saturation, see README) ---\n');
fprintf('Closed at voltage zero, %.1f pu residual flux: peak flux %.2f pu, peak %.0f A\n', ...
    d.residual, max(worst.flux), worst.peak);
fprintf('That is %.1f x rated peak current; lossless hand calculation gives %.0f A\n', ...
    worst.peak/rated, losslessInrushPeak(c, 0, d.residual));
fprintf('Closed at voltage peak, no residual flux: %.2f A\n', best.peak);
fprintf('First cycle: DC %.0f %%, 2nd harmonic %.0f %%, 3rd %.0f %% of the fundamental\n', ...
    100*h([1 3 4])/h(2));
fig = newFigure('Inrush', [900 560]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(1e3*worst.t, worst.flux, 1e3*best.t, best.flux);
yline(d.kneeFlux*[1 -1], ':', 'Color', grey, 'HandleVisibility', 'off');
text(1, -d.kneeFlux, 'saturation knee', 'Color', grey, 'FontSize', 9, ...
    'VerticalAlignment', 'top');
ylabel('Core flux (pu)'); title('Switching on the unloaded transformer'); ylim([-2 3.6]);
legend('Voltage zero, 0.5 pu residual flux', 'Voltage peak, no residual flux', ...
    'Box', 'off', 'Location', 'northeast', 'Orientation', 'horizontal');
nexttile; plot(1e3*worst.t, worst.i, 1e3*best.t, best.i);
yline(rated, ':', 'Color', grey);
legend('', '', 'Peak of rated current', 'Box', 'off');
ylabel('Primary current (A)'); xlabel('Time (ms)');
exportFigure(fig, root, '03_inrush.png');

angles = 0:7.5:90;
residuals = [0.5 0];
fig = newFigure('Closing angle', [760 420]);
for k = 1:2
    peak = arrayfun(@(g) simulateInrush(c, g, residuals(k), 0.02).peak, angles);
    plot(angles, peak/rated, '-o', 'MarkerSize', 5, 'MarkerFaceColor', hue(k,:));
end
yline(1, ':', 'rated', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off', ...
    'LabelHorizontalAlignment', 'left');
xlabel('Closing angle after voltage zero (degrees)');
ylabel('First inrush peak (multiple of rated peak)');
title('Inrush depends on when the switch closes'); xlim([0 90]); xticks(0:15:90);
legend('0.5 pu residual flux', 'No residual flux', 'Box', 'off');
exportFigure(fig, root, '04_closing_angle.png');

%% 5. Cross-check with the MathWorks transformer
if license('test', 'Simulink') && license('test', 'Power_System_Blocks')
    fprintf('\n--- 5. MathWorks Saturable Transformer block ---\n');
    file = fullfile(root, 'src', 'transformer_inrush.slx');
    buildReferenceModel(file, c, Inf, 0, d.residual, 0.1);
    ref = runReferenceModel(file);
    t = linspace(0, 0.1, 5000);
    [tu, k] = unique(ref.t);
    gap = max(abs(interp1(tu, ref.i1(k), t) - interp1(worst.t, worst.i, t)));
    fprintf('Largest inrush difference: %.2f A on a %.0f A peak (%.2f %%)\n', ...
        gap, worst.peak, 100*gap/worst.peak);
    fig = newFigure('Cross-check', [900 380]);
    plot(1e3*worst.t, worst.i, 'LineWidth', 3.5);
    plot(1e3*ref.t, ref.i1, '--', 'Color', hue(2,:));
    xlabel('Time (ms)'); ylabel('Primary current (A)');
    title('Worst-case inrush: two independent solutions');
    legend('This project (ode15s)', 'MathWorks Saturable Transformer', 'Box', 'off');
    exportFigure(fig, root, '05_cross_check.png');
    [~, name] = fileparts(file);
    load_system(file);
    print(['-s' name], '-dpng', '-r150', fullfile(root, 'figures', '06_simulink_model.png'));
    close_system(name, 0);
    fprintf('Saved figure: figures/06_simulink_model.png\n');
end
clear logCleaner
