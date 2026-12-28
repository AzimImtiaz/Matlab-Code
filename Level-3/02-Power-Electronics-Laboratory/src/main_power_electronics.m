%MAIN_POWER_ELECTRONICS Level-3 Project 02: converter design and simulation.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'power_electronics_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-3 PROJECT 02: POWER ELECTRONICS CONVERTER LABORATORY\n');

%% 1. Semiconductor devices
d = deviceData();
i = linspace(0.1, 30, 300);
f = logspace(3, 5.5, 300);
fprintf('\n--- 1. Devices ---\n');
iEqual = d.igbt.V0/(d.mosfet.r - d.igbt.r);
fprintf('On-state voltage of MOSFET and IGBT is equal at %.1f A\n', iEqual);
Pm = deviceLoss(d.mosfet, 20, 0.5, f);  Pi = deviceLoss(d.igbt, 20, 0.5, f);
fEqual = 0.5*(20*d.mosfet.r*20 - d.igbt.V0*20 - d.igbt.r*400)/(20*(d.igbt.Esw - d.mosfet.Esw));
fprintf('At 20 A and 50 %% duty the MOSFET has less loss above %.1f kHz\n', fEqual/1e3);
fig = newFigure('Devices', [1150 400]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for name = {'diode', 'thyristor', 'mosfet', 'igbt'}
    plot(i, d.(name{1}).V0 + d.(name{1}).r*i, 'DisplayName', name{1});
end
finish('On-state characteristics', 'Current (A)', 'Voltage drop (V)', 'northwest');
nexttile;
loglog(f/1e3, Pm, f/1e3, Pi);  set(gca, 'XScale', 'log', 'YScale', 'log');
xline(fEqual/1e3, ':', 'Color', grey);  legend('MOSFET', 'IGBT', 'Box', 'off', 'Location', 'northwest');
title('Loss at 20 A, 50 % duty');  xlabel('Switching frequency (kHz)');  ylabel('Loss (W)');
nexttile;
t = linspace(0, 1e-3, 1000);
for g = [50e-6 200e-6]
    r = thyristorPulse(d.thyristor, 100, 20, 0.1, g, t);
    plot(1e3*t, r.i, 'DisplayName', sprintf('%g \\mus gate pulse', 1e6*g));
end
yline(d.thyristor.Ilatch, ':', 'latching current', 'Color', grey, 'HandleVisibility', 'off');
finish('Thyristor with inductive load', 'Time (ms)', 'Current (A)', 'northwest');
fprintf('Thyristor on 100 V, 20 ohm, 0.1 H: gate pulse must last at least %.0f us\n', 1e6*r.minPulse);
exportFigure(fig, root, '01_devices.png');

%% 2. DC-DC converters: circuits
names = {'buck', 'boost', 'buck-boost', 'cuk', 'sepic'};
titles = {'Buck', 'Boost', 'Buck-boost', 'Cuk', 'SEPIC'};
fig = newFigure('Circuits', [1150 560]);
tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:5, drawCircuit(nexttile, converterCircuit(names{k}), titles{k}); end
exportFigure(fig, root, '02_dc_dc_circuits.png');

%% 3. The same duty cycle on five topologies
s = converterSpec();  ideal = s;  ideal.rL = 0;  ideal.Ron = 0;  ideal.Vd = 0;  ideal.rd = 0;
fprintf('\n--- 2. DC-DC converters at D = 0.4 (24 V, 10 ohm, 100 kHz) ---\n');
fprintf('%-11s %9s %9s %10s %10s %10s %10s %9s %9s\n', 'Converter', 'Vo ideal', 'Vo real', ...
    'di ideal', 'di real', 'dv ideal', 'dv real', 'Eff.', 'Eff. sw.');
fprintf('%-11s %9s %9s %10s %10s %10s %10s %9s %9s\n', '', 'V', 'V', 'A', 'A', 'mV', 'mV', '%', '%');
fig = newFigure('Waveforms', [1150 560]);
tiledlayout(fig, 2, 5, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:5
    r = steadyConverter(converterModel(names{k}, s), 0.4);
    q = idealRipple(names{k}, s, 0.4);
    fprintf('%-11s %9.2f %9.2f %10.3f %10.3f %10.1f %10.1f %9.1f %9.1f\n', titles{k}, q.Vo, r.Vo, ...
        q.di, r.rippleI, 1e3*q.dv, 1e3*r.rippleV, 100*r.effConduction, 100*r.eff);
    nexttile(k);  plot(1e6*r.t, r.iL, 'DisplayName', 'i_{L1}');
    if size(r.x, 1) == 4, plot(1e6*r.t, r.x(2, :), 'DisplayName', 'i_{L2}');  legend('Box', 'off'); end
    title(titles{k});  if k == 1, ylabel('Inductor current (A)'); end
    nexttile(k + 5);  plot(1e6*r.t, 1e3*(r.vo - r.Vo), 'Color', hue(2,:));
    xlabel('Time (\mus)');  if k == 1, ylabel('Output ripple (mV)'); end
end
exportFigure(fig, root, '03_dc_dc_waveforms.png');

%% 4. Gain, efficiency and conduction mode against duty cycle
D = 0.05:0.025:0.95;
fig = newFigure('Gain and efficiency', [1150 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
for k = [1 2 3]
    m = converterModel(names{k}, s);
    r = arrayfun(@(x) steadyConverter(m, x), D);
    plot(ax1, D, [r.Vo]/s.Vin, 'Color', hue(k,:), 'DisplayName', titles{k});
    plot(ax1, D, m.gain(D), ':', 'Color', hue(k,:), 'DisplayName', [titles{k} ', ideal']);
    plot(ax2, D, 100*[r.eff], 'Color', hue(k,:), 'DisplayName', titles{k});
    if k == 2
        [top, j] = max([r.Vo]/s.Vin);
        fprintf('Boost: largest real gain %.1f at D = %.3f; the ideal formula has no limit\n', top, D(j));
    end
end
axes(ax1);  finish('Voltage gain', 'Duty cycle', 'V_o/V_{in}', 'northwest');  ylim([0 10]);
axes(ax2);  finish('Efficiency with switching loss', 'Duty cycle', 'Efficiency (%)', 'southwest');  ylim([0 100]);
ax3 = nexttile;
light = s;  light.R = 100;
q = idealRipple('buck', light, 0.4);
r = steadyConverter(converterModel('buck', light), 0.4);
fprintf('Buck with 100 ohm: critical inductance %.0f uH > %.0f uH, so %s, Vo = %.2f V instead of %.2f V\n', ...
    1e6*q.Lcrit, 1e6*s.L, r.mode, r.Vo, q.Vo);
plot(ax3, 1e6*r.t, r.iL, 'DisplayName', 'R = 100 \Omega (DCM)');
r = steadyConverter(converterModel('buck', s), 0.4);
plot(ax3, 1e6*r.t, r.iL, 'DisplayName', 'R = 10 \Omega (CCM)');
axes(ax3);  finish('Buck: conduction modes', 'Time (\mus)', 'Inductor current (A)', 'northeast');
exportFigure(fig, root, '04_gain_efficiency_modes.png');

%% 5. Loss breakdown and design to a specification
fprintf('\n--- 3. Loss breakdown at 24 V output, 57.6 W (24 V input, buck: 12 V) ---\n');
target = [12 48 24 24 24];
for k = 1:5
    m = converterModel(names{k}, s);
    x = fzero(@(x) steadyConverter(m, x).Vo - target(k), [0.2 0.75]);
    r = steadyConverter(m, x);  L = r.loss;
    fprintf('%-11s D = %.3f, Vo = %4.1f V: inductor %.2f, MOSFET %.2f, diode %.2f, switching %.2f W, efficiency %.1f %%\n', ...
        titles{k}, x, r.Vo, L.inductor, L.switchOn, L.diode, L.switching, 100*r.eff);
end

%% 6. Simscape cross-check including the start-up transient
if license('test', 'Simulink') && license('test', 'Power_System_Blocks')
    fprintf('\n--- 4. Start-up against Simscape Electrical, 3 ms, D = 0.4 ---\n');
    fig = newFigure('Cross-check', [1100 420]);
    tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    for k = 1:2
        file = fullfile(root, 'simulink', [names{k} '_converter.slx']);
        buildSwitchedModel(file, names{k}, s, 0.4, 3e-3);
        ref = runSwitchedModel(file);
        mine = simulateStartup(converterModel(names{k}, s), 0.4, 300);
        [tr, j] = unique(ref.t);
        e = max(abs(interp1(tr, ref.vo(j), mine.t, 'linear', 'extrap') - mine.vo));
        fprintf('%-6s largest voltage difference %.3f V of %.1f V peak\n', titles{k}, e, max(mine.vo));
        nexttile;  plot(1e3*mine.t, mine.vo, 'LineWidth', 3.5);
        plot(1e3*ref.t, ref.vo, '--', 'Color', hue(2,:));
        title([titles{k} ' start-up']);  xlabel('Time (ms)');  ylabel('Output voltage (V)');
        legend('This project', 'Simscape Electrical', 'Box', 'off', 'Location', 'southeast');
        load_system(file);
        print(['-s' names{k} '_converter'], '-dpng', '-r150', ...
            fullfile(root, 'figures', sprintf('1%d_simulink_%s.png', k - 1, names{k})));
        close_system([names{k} '_converter'], 0);
    end
    exportFigure(fig, root, '05_simscape_check.png');
end

%% 7. Controlled rectifiers
fprintf('\n--- 5. Rectifiers: 230 V single-phase, 400 V three-phase, 10 ohm + 100 mH ---\n');
fprintf('%-24s %6s %9s %9s %8s %8s %8s\n', 'Bridge', 'alpha', 'Vo (V)', 'Theory', 'Io (A)', 'THD (%)', 'PF');
sets = {1 'full'; 1 'half'; 3 'full'; 3 'half'};
label = {'Single-phase, full', 'Single-phase, half', 'Three-phase, full', 'Three-phase, half'};
fig = newFigure('Rectifier waveforms', [1150 620]);
tiledlayout(fig, 2, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:4
    V = 230;  if sets{k,1} == 3, V = 400; end
    for alpha = [0 30 60]
        r = rectifier(sets{k,1}, sets{k,2}, alpha, V, 10, 0.1);
        fprintf('%-24s %6d %9.1f %9.1f %8.2f %8.1f %8.3f\n', label{k}, alpha, r.Vo, ...
            rectifierTheory(sets{k,1}, sets{k,2}, alpha, V), r.Io, 100*r.thd, r.pf);
    end
    nexttile(k);  plot(r.th, r.vo);  yline(r.Vo, ':', 'mean', 'Color', grey);
    title([label{k} ', \alpha = 60' char(176)]);  xlim([0 360]);  xticks(0:90:360);
    if k == 1, ylabel('Output voltage (V)'); end
    nexttile(k + 4);  plot(r.th, r.is, 'DisplayName', 'supply');  plot(r.th, r.io, 'DisplayName', 'load');
    xlim([0 360]);  xticks(0:90:360);  xlabel('Angle (degrees)');
    if k == 1, ylabel('Current (A)');  legend('Box', 'off', 'Location', 'southwest'); end
end
exportFigure(fig, root, '06_rectifier_waveforms.png');

fig = newFigure('Rectifier control', [1150 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
drawCircuit(nexttile, converterCircuit('bridge3'), 'Three-phase bridge');
alpha = 0:5:170;
ax1 = nexttile;  ax2 = nexttile;
for q = {0 'Resistive load', 1; 0.1 'Inductive load', 2}.'
    r = arrayfun(@(a) rectifier(3, 'full', a, 400, 10, q{1}), alpha);
    plot(ax1, alpha, [r.Vo], 'Color', hue(q{3},:), 'DisplayName', q{2});
end
plot(ax1, alpha, rectifierTheory(3, 'full', alpha, 400), 'k:', 'DisplayName', 'V_{d0} cos \alpha');
axes(ax1);  finish('Fully controlled, 400 V', 'Firing angle (degrees)', 'Mean voltage (V)', 'northeast');
ylim([-100 600]);
for k = 3:4
    r = arrayfun(@(a) rectifier(3, sets{k,2}, a, 400, 10, 0.1), 0:5:120);
    plot(ax2, [r.Vo]/540.2, [r.pf], 'DisplayName', label{k});
end
axes(ax2);  finish('Power factor at reduced voltage', 'V_o/V_{d0}', 'Power factor', 'northwest');
exportFigure(fig, root, '07_rectifier_control.png');

%% 8. Inverters
fprintf('\n--- 6. Inverters: 400 V DC, 10 ohm + 20 mH, 50 Hz, m = 0.8, mf = 21 ---\n');
fprintf('%-26s %12s %12s %10s %10s %9s\n', 'Inverter', 'V1 rms (V)', 'Theory (V)', 'THD v (%)', 'THD i (%)', 'P (W)');
types = {'square', 'bipolar', 'unipolar', 'sixstep', 'pwm3'};
label = {'Single-phase square wave', 'Single-phase PWM, bipolar', 'Single-phase PWM, unipolar', ...
    'Three-phase six-step', 'Three-phase PWM'};
V1 = 400*[4/pi 0.8 0.8 2/pi 0.4]/sqrt(2);
fig = newFigure('Inverters', [1150 760]);
tiledlayout(fig, 3, 5, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:5
    r = inverter(types{k}, 400, 0.8, 21);
    fprintf('%-26s %12.1f %12.1f %10.1f %10.2f %9.0f\n', label{k}, abs(r.V(1))/sqrt(2), V1(k), ...
        100*r.thdV, 100*r.thdI, r.P);
    nexttile(k);  plot(1e3*r.t, r.v, 'LineWidth', 0.7);  title(label{k}, 'FontSize', 9);  ylim([-450 450]);
    if k == 1, ylabel('Voltage (V)'); end
    nexttile(k + 5);  plot(1e3*r.t, r.i, 'Color', hue(2,:));  xlabel('Time (ms)');
    if k == 1, ylabel('Current (A)'); end
    nexttile(k + 10);  stem(1:60, abs(r.V(1:60)), 'Marker', 'none', 'LineWidth', 2, 'Color', hue(1,:));
    xlabel('Harmonic order');  if k == 1, ylabel('Voltage amplitude (V)'); end
end
exportFigure(fig, root, '08_inverters.png');

fig = newFigure('Inverter control', [1150 400]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
drawCircuit(nexttile, converterCircuit('inverter1'), 'Single-phase bridge inverter');
ax1 = nexttile;  ax2 = nexttile;
m = 0.1:0.1:2;
for type = {'bipolar', 'pwm3'}
    v = arrayfun(@(x) abs(inverter(type{1}, 1, x, 21).V(1)), m);
    plot(ax1, m, v, 'DisplayName', type{1});
end
xline(ax1, 1, ':', 'overmodulation', 'Color', grey, 'HandleVisibility', 'off');
axes(ax1);  finish('Fundamental amplitude', 'Modulation index', 'V_1/V_{dc}', 'northwest');
mf = [9 15 21 33 45 63 99];
for type = {'bipolar', 'unipolar'}
    v = arrayfun(@(x) 100*inverter(type{1}, 400, 0.8, x).thdI, mf);
    plot(ax2, mf, v, 'o-', 'DisplayName', type{1});
end
axes(ax2);  finish('Current distortion', 'Carrier frequency / 50 Hz', 'Current THD (%)', 'northeast');
exportFigure(fig, root, '09_inverter_control.png');

fprintf('\nLoad inductance and current THD (bipolar PWM): ');
for L = [0 5e-3 20e-3], fprintf('%g mH: %.1f %%  ', 1e3*L, 100*inverter('bipolar', 400, 0.8, 21, 10, L).thdI); end
fprintf('\n');
clear logCleaner

function finish(name, xText, yText, place)
title(name);  xlabel(xText);  ylabel(yText);  legend('Box', 'off', 'Location', place);
end
