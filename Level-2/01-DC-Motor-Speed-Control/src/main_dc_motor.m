%MAIN_DC_MOTOR Level-2 Project 01: DC motor modelling and speed control.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'dc_motor_results.txt');
hue = portfolioColours();
grey = 0.4*[1 1 1];
rpm = 60/(2*pi);                                % rad/s -> rpm

p  = motorParameters();
c  = designController(p);
s  = speedScenario(p);
st = designStarter(p);
fprintf('LEVEL-2 PROJECT 01: DC MOTOR MODELLING AND SPEED CONTROL\n');

%% 1. Rated operating point
r = steadyState(p, p.Vrated, p.Trated);
fprintf('\n--- 1. Rated point: 240 V, rated torque %.2f N m ---\n', p.Trated);
fprintf('K = %.4f V s/rad, Ia = %.2f A, Ea = %.1f V\n', p.K, r.ia, r.Ea);
fprintf('Speed %.1f rpm (nameplate 1750), shaft power %.0f W (nameplate %.0f)\n', ...
    r.w*rpm, r.Pshaft, p.Prated);
fprintf('Losses: armature copper %.0f W, field %.0f W, friction %.0f W\n', ...
    r.PcuA, r.Pfield, r.Pfric);
fprintf('Efficiency %.1f %% including the field\n', 100*r.eff);

%% 2. Three ways to change speed
T = linspace(0, 1.5*p.Trated, 200);
V = [240 180 120];  R = [0 2 4];  F = [1 0.8 0.6];
fig = newFigure('Torque-speed', [1150 400]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
plotCurves(T, arrayfun(@(v) steadyState(p, v, T), V), rpm, p.Trated, ...
    'Armature voltage', compose('%d V', V));
ylabel('Speed (rpm)');
plotCurves(T, arrayfun(@(x) steadyState(p, p.Vrated, T, x), R), rpm, p.Trated, ...
    'Added armature resistance (240 V)', compose('+%d \\Omega', R));
plotCurves(T, arrayfun(@(k) steadyState(p, p.Vrated, T, 0, k), F), rpm, p.Trated, ...
    'Field weakening (240 V)', compose('%d%% field current', round(100*F)));

target = 1000/rpm;                              % same speed, same torque
Vneed = p.K*target + p.Ra*(p.Trated + p.Tf + p.B*target)/p.K;
a = steadyState(p, Vneed, p.Trated);
Rneed = fzero(@(x) steadyState(p, p.Vrated, p.Trated, x).w - target, [0 6]);
b = steadyState(p, p.Vrated, p.Trated, Rneed);
fw = steadyState(p, p.Vrated, p.Trated, 0, 0.8);
fprintf('\n--- 2. Speed control methods at rated torque ---\n');
fprintf('1000 rpm by armature voltage: %.1f V, efficiency %.1f %%\n', Vneed, 100*a.eff);
fprintf('1000 rpm by added resistance: %.2f ohm, efficiency %.1f %%, %.0f W in the resistor\n', ...
    Rneed, 100*b.eff, Rneed*b.ia^2);
fprintf('80 %% field: %.0f rpm, but Ia rises to %.1f A (%.0f %% of rated)\n', ...
    fw.w*rpm, fw.ia, 100*fw.ia/p.Irated);
exportFigure(fig, root, '01_torque_speed.png');

%% 3. Starting: direct on line and with the stepped starter
seg = @(d, R, sw, T) struct('duration', d, 'V', p.Vrated, 'Rext', R, ...
                            'Tload', T, 'Iswitch', sw);
dol = simulateOpenLoop(p, seg(1, 0, NaN, p.Trated));
steps = arrayfun(@(k) seg(3, st.Rext(k), st.I2, p.Trated), 1:st.n);
soft = simulateOpenLoop(p, [steps seg(0.6, 0, NaN, p.Trated)]);
fprintf('\n--- 3. Starting against rated torque ---\n');
fprintf('Locked-rotor current V/Ra = %.1f A (%.1f x rated)\n', ...
    p.Vrated/p.Ra, p.Vrated/p.Ra/p.Irated);
fprintf('Direct on line: simulated peak %.1f A (%.1f x rated)\n', ...
    max(dol.ia), max(dol.ia)/p.Irated);
fprintf('Starter: %d sections, %s ohm, I1 = %.1f A, I2 = %.1f A\n', ...
    st.n, strjoin(compose('%.2f', st.sections), ' + '), st.I1, st.I2);
fprintf('Sections cut out at %s s, simulated peak %.1f A (%.1f x rated)\n', ...
    strjoin(compose('%.3f', soft.tSwitch(1:st.n)), ' and '), max(soft.ia), max(soft.ia)/p.Irated);
fig = newFigure('Starting', [900 560]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(dol.t, dol.ia, soft.t, soft.ia);
guide(st.I1, 'I_1 (design limit)', grey); guide(p.Irated, 'rated', grey);
ylabel('Armature current (A)'); xlim([0 0.8]);
title('Starting against rated torque');
legend('Direct on line', 'Stepped starter', 'Box', 'off');
nexttile; plot(dol.t, dol.w*rpm, soft.t, soft.w*rpm);
ylabel('Speed (rpm)'); xlabel('Time (s)'); xlim([0 0.8]);
exportFigure(fig, root, '02_starting.png');

%% 4. Closed-loop speed control
cl = simulateClosedLoop(p, c, s);
L = linearModels(p, c).speedLoop;
[~, pm, ~, wc] = margin(L);
over = 100*max(0, max(cl.w(cl.t < s.tRef2))/s.wRef1 - 1);
loaded = cl.t > s.tLoad;
dip = (s.wRef2 - min(cl.w(loaded)))*rpm;
last = find(loaded & abs(cl.w - s.wRef2) > 0.01*s.wRef2, 1, 'last');
fprintf('\n--- 4. Cascaded PI control ---\n');
fprintf('Current loop: Kp = %.2f V/A, Ki = %.0f V/(A s)\n', c.Kpi, c.Kii);
fprintf('Speed loop:   Kp = %.3f A s/rad, Ki = %.1f A/rad, set-point weight %.3f\n', ...
    c.Kpw, c.Kiw, c.b);
fprintf('Phase margin %.1f deg at %.0f rad/s\n', pm, wc);
fprintf('0 to 1000 rpm: overshoot %.2f %%\n', over);
fprintf('Peak current %.1f A (limit %.1f A), peak voltage %.0f V (DC link %.0f V)\n', ...
    max(cl.ia), c.Imax, max(cl.V), c.Vdc);
fprintf('Rated load step: dip %.0f rpm, back within 1 %% after %.0f ms\n', ...
    dip, 1e3*(cl.t(last) - s.tLoad));
fig = newFigure('Closed loop', [900 760]);
tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(cl.t, cl.w*rpm);
plot(cl.t, cl.wref*rpm, '--', 'Color', grey, 'LineWidth', 1.2);
ylabel('Speed (rpm)'); xlim([0 s.tEnd]);
title('Two reference steps, then rated load torque at 0.8 s');
legend('Speed', 'Reference', 'Location', 'southeast', 'Box', 'off');
nexttile; plot(cl.t, cl.ia); guide(c.Imax, 'current limit', grey);
ylabel('Armature current (A)'); xlim([0 s.tEnd]); ylim([-10 50]);
nexttile; plot(cl.t, cl.V); guide(c.Vdc, 'DC link', grey);
ylabel('Armature voltage (V)'); xlabel('Time (s)'); xlim([0 s.tEnd]); ylim([0 330]);
exportFigure(fig, root, '03_closed_loop.png');

w = logspace(0, 4, 500);
[mag, phase] = bode(L, w);
fig = newFigure('Bode', [800 540]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; semilogx(w, 20*log10(squeeze(mag))); set(gca, 'XScale', 'log');
guide(0, '', grey); xline(wc, ':', sprintf('%.0f rad/s', wc), 'Color', grey);
ylabel('Gain (dB)'); title(sprintf('Speed loop: phase margin %.1f%s', pm, char(176)));
nexttile; semilogx(w, squeeze(phase)); set(gca, 'XScale', 'log');
yline(-180, ':', ['-180' char(176)], 'Color', grey, 'LabelVerticalAlignment', 'bottom'); xline(wc, ':', 'Color', grey);
ylabel('Phase (degrees)'); xlabel('Frequency (rad/s)'); ylim([-200 -80]);
exportFigure(fig, root, '04_speed_loop_bode.png');

%% 5. Simulink cross-checks
fprintf('\n--- 5. Largest difference from ode45 over the whole run ---\n');
if license('test', 'Simulink')
    file = fullfile(root, 'src', 'dc_motor_speed_control.slx');
    buildSimulinkModel(file, p, c, s);
    [ew, ei] = largestDifference(cl, runSimulinkModel(file), s.tEnd);
    fprintf('Simulink block diagram (closed loop): %.2g rad/s, %.2g A\n', ew, ei);
    exportModelPictures(file, fullfile(root, 'figures'));
end
if license('test', 'Simulink') && license('test', 'Power_System_Blocks')
    w0 = 1;                                     % rad/s, see runReferenceMachine
    mine = simulateOpenLoop(p, [seg(0.5, 0, NaN, 0) seg(0.4, 0, NaN, p.Trated)], [0; w0]);
    ref = runReferenceMachine(p, w0, 0.5, 0.9);
    [ew, ei] = largestDifference(mine, ref, 0.9);
    fprintf('MathWorks DC Machine (open loop):     %.2g rad/s, %.2g A\n', ew, ei);
    fig = newFigure('Cross-check', [900 560]);
    tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    nexttile; plot(mine.t, mine.ia, 'LineWidth', 3.5);
    plot(ref.t, ref.ia, '--', 'Color', hue(2,:));
    ylabel('Armature current (A)'); xlim([0 0.9]);
    title('No-load start at 240 V, rated load applied at 0.5 s');
    legend('This project (ode45)', 'MathWorks DC Machine block', 'Box', 'off');
    nexttile; plot(mine.t, mine.w*rpm, 'LineWidth', 3.5);
    plot(ref.t, ref.w*rpm, '--', 'Color', hue(2,:));
    ylabel('Speed (rpm)'); xlabel('Time (s)'); xlim([0 0.9]);
    exportFigure(fig, root, '05_cross_check.png');
end

%% 6. Braking from rated speed without shaft load
wStop = 0.01*p.wRated;
methods = {'dynamic', 'plugging', 'regenerative', 'regenerative'};
gentle = c;  gentle.Imax = p.Irated;             % last case: half the current
drives = {c, c, c, gentle};
names = {'Dynamic', 'Plugging', 'Regenerative', 'Regenerative, rated current'};
kinetic = p.J*p.wRated^2/2;
fprintf('\n--- 6. Braking from 1750 rpm to 17.5 rpm, kinetic energy %.0f J ---\n', kinetic);
fprintf('%-28s %8s %10s %9s %11s %13s\n', 'Method', 'R (ohm)', 'Time (ms)', ...
    'Peak (A)', 'Supply (J)', 'Resistor (J)');
fig = newFigure('Braking', [900 560]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
axW = nexttile; axI = nexttile;
for k = 1:numel(methods)
    b = simulateBraking(p, drives{k}, methods{k}, p.wRated, wStop);
    fprintf('%-28s %8.2f %10.0f %9.1f %11.0f %13.0f\n', names{k}, b.Rext, ...
        1e3*b.time, max(abs(b.ia)), b.Esupply, b.Eresistor);
    plot(axW, 1e3*b.t, b.w*rpm);
    plot(axI, 1e3*b.t, b.ia);
end
ylabel(axW, 'Speed (rpm)'); title(axW, 'Braking from rated speed, no shaft load');
legend(axW, names, 'Box', 'off');
yline(axI, -c.Imax, ':', 'current limit', 'Color', grey, 'FontSize', 9, ...
    'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
ylabel(axI, 'Armature current (A)'); xlabel(axI, 'Time from start of braking (ms)');
ylim(axI, [-50 5]); linkaxes([axW axI], 'x');
exportFigure(fig, root, '08_braking.png');
clear logCleaner

%% Local functions
function plotCurves(T, sets, rpm, Trated, name, labels)
ax = nexttile;
for i = 1:numel(sets)
    plot(ax, T, sets(i).w*rpm);
end
xline(ax, Trated, ':', 'rated torque', 'Color', 0.4*[1 1 1], 'FontSize', 9, ...
    'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'horizontal', ...
    'HandleVisibility', 'off');
xlim(ax, [0 T(end)]); ylim(ax, [0 3800]);
xlabel(ax, 'Load torque (N m)'); title(ax, name);
legend(ax, labels, 'Location', 'northeast', 'Box', 'off');
end

function guide(y, label, colour)
yline(y, ':', label, 'Color', colour, 'FontSize', 9, 'HandleVisibility', 'off');
end

function exportModelPictures(file, folder)
[~, name] = fileparts(file);
load_system(file);
closer = onCleanup(@() close_system(name, 0));
print(['-s' name], '-dpng', '-r150', fullfile(folder, '06_simulink_model.png'));
print(['-s' name '/DC Motor'], '-dpng', '-r150', fullfile(folder, '07_simulink_motor.png'));
fprintf('Saved figures: 06_simulink_model.png, 07_simulink_motor.png\n');
end
