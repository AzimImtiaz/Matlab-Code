%MAIN_DC_GENERATOR Level-2 Project 03: voltage build-up and load characteristics.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'dc_generator_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 03: DC GENERATOR CHARACTERISTICS\n');
g = generatorParameters();

%% 1. Open-circuit curve and self-excitation
c = criticalValues(g);
If0 = fzero(@(x) openCircuitVoltage(g, x) - (g.Rf + g.Ra)*x, [1 5]);
fprintf('\n--- 1. Self-excitation at %d rpm ---\n', g.n0);
fprintf('Field circuit %d ohm, critical resistance %.0f ohm\n', g.Rf, c.Rcritical);
fprintf('Critical speed with this field circuit: %.0f rpm\n', c.nCritical);
fprintf('No-load operating point: If = %.3f A, V = %.1f V\n', If0, g.Rf*If0);
x = linspace(0, 3, 300);
fig = newFigure('Build-up', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(x, openCircuitVoltage(g, x));
plot(x, (g.Rf + g.Ra)*x, x, (c.Rcritical + g.Ra)*x);
plot(If0, (g.Rf + g.Ra)*If0, 'ko', 'MarkerFaceColor', 'k', 'HandleVisibility', 'off');
ylim([0 320]); xlabel('Field current (A)'); ylabel('Voltage (V)');
title('Open-circuit curve and field lines');
legend('Generated voltage', sprintf('Field line, %d \\Omega', g.Rf), ...
    sprintf('Critical line, %.0f \\Omega', c.Rcritical), 'Location', 'southeast', 'Box', 'off');
nexttile;
Rset = [g.Rf 200 1.1*c.Rcritical];
for k = 1:3
    r = simulateBuildUp(g, Rset(k), g.n0, 3);
    plot(r.t, r.V);
    fprintf('Rf = %3.0f ohm: %5.1f V after 3 s, 95 %% of it at %.2f s\n', ...
        Rset(k), r.V(end), r.t(find(r.V >= 0.95*r.V(end), 1)));
end
xlabel('Time (s)'); ylabel('Terminal voltage (V)'); title('Voltage build-up from residual flux');
legend(compose('%.0f \\Omega', Rset), 'Location', 'northeast', 'Box', 'off'); ylim([0 320]);
exportFigure(fig, root, '01_build_up.png');

%% 2. Load characteristics
Ia = linspace(0, 1.4*g.I, 400);
flat = fzero(@(Nr) voltageAt(g, 'compound', g.I, Nr) - voltageAt(g, 'compound', 0, Nr), [0.003 0.02]);
sets = {'separate', 0, 'Separately excited'; 'shunt', 0, 'Shunt'
        'compound', flat, 'Flat compound'; 'compound', 1.5*flat, 'Over-compound'};
fprintf('\n--- 2. Voltage regulation at rated load current %.1f A ---\n', g.I);
fprintf('%-20s %12s %12s %14s\n', 'Connection', 'No load (V)', 'Full (V)', 'Regulation (%)');
fig = newFigure('Load', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for k = 1:4
    r = terminalVoltage(g, sets{k,1}, Ia, 'Nr', sets{k,2});
    plot(r.I(r.I >= 0), r.V(r.I >= 0));
    V0 = voltageAt(g, sets{k,1}, 0, sets{k,2});
    V1 = voltageAt(g, sets{k,1}, g.I, sets{k,2});
    fprintf('%-20s %12.1f %12.1f %14.1f\n', sets{k,3}, V0, V1, 100*(V0 - V1)/V1);
end
xline(g.I, ':', 'rated', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off', ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal');
xlim([0 55]); ylim([180 290]); xlabel('Load current (A)'); ylabel('Terminal voltage (V)');
title('Load characteristics'); legend(sets(:,3), 'Location', 'southwest', 'Box', 'off');
fprintf('Flat compounding needs %.1f series turns per 1000 shunt turns\n', 1000*flat);

%% 3. Overload of the shunt generator
Im = maximumArmatureCurrent(g);
Ia = linspace(0, Im*(1 - 1e-9), 2000);
r = terminalVoltage(g, 'shunt', Ia);
low = r.Vlow >= 0;
nexttile; plot(r.I(r.I >= 0), r.V(r.I >= 0));
plot(Ia(low) - r.Vlow(low)/g.Rf, r.Vlow(low), '--', 'Color', hue(2,:));
plot(g.I, voltageAt(g, 'shunt', g.I, 0), 'ko', 'MarkerFaceColor', 'k');
xlabel('Load current (A)'); ylabel('Terminal voltage (V)');
title('Shunt generator under overload');
legend('Normal range', 'Beyond breakdown', 'Rated load', 'Location', 'northeast', 'Box', 'off');
exportFigure(fig, root, '02_load_characteristics.png');
[Ibreak, k] = max(r.I);
fprintf('\n--- 3. Shunt generator under overload ---\n');
fprintf('Largest load current %.0f A (%.1f x rated) at %.0f V\n', Ibreak, Ibreak/g.I, r.V(k));
short = fzero(@(I) openCircuitVoltage(g, -g.kAR*I) - g.Ra*I, [0 g.Er/g.Ra]);
fprintf('Steady short circuit: %.1f A (residual voltage only; %.0f A without armature reaction)\n', ...
    short, g.Er/g.Ra);

%% 4. Simulink cross-check
if license('test', 'Simulink')
    file = fullfile(root, 'src', 'dc_generator_build_up.slx');
    buildBuildUpModel(file, g, 3);
    m = runBuildUpModel(file);
    r = simulateBuildUp(g, g.Rf, g.n0, m.t);
    gap = max(abs(m.V - r.V));
    fprintf('\n--- 4. Simulink block diagram ---\nLargest build-up difference: %.2g V\n', gap);
    [~, name] = fileparts(file);
    load_system(file);
    print(['-s' name], '-dpng', '-r150', fullfile(root, 'figures', '03_simulink_model.png'));
    close_system(name, 0);
    fprintf('Saved figure: figures/03_simulink_model.png\n');
end
clear logCleaner

function V = voltageAt(g, connection, I, Nr)
% Terminal voltage at a given LOAD current (armature = load + shunt field).
if strcmp(connection, 'separate')
    V = terminalVoltage(g, connection, I).V;
else
    f = @(Ia) terminalVoltage(g, connection, Ia, 'Nr', Nr).I - I;
    V = terminalVoltage(g, connection, fzero(f, I + [0 4]), 'Nr', Nr).V;
end
end
