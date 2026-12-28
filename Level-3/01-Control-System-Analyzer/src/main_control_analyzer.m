%MAIN_CONTROL_ANALYZER Level-3 Project 01: control system design and stability.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'control_results.txt');
grey = 0.4*[1 1 1];  deg = char(176);
p = servoParameters();
G = plantModel('position', p);
fprintf('LEVEL-3 PROJECT 01: CONTROL SYSTEM DESIGN AND STABILITY ANALYZER\n');

%% 1. Time response: first, second and third order
rlc  = plantModel('rlc', struct('R', 20, 'L', 10e-3, 'C', 10e-6));
mass = plantModel('mass', struct('m', 2, 'c', 4, 'k', 200));
fprintf('\n--- 1. Models and time response ---\n');
report2(rlc, 'Series RLC, 20 ohm, 10 mH, 10 uF');
report2(mass, 'Mass-spring-damper, 2 kg, 4 N s/m, 200 N/m');
fig = newFigure('Time response', [1150 400]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
t = linspace(0, 6, 1201);
nexttile;
for T = [0.5 1 2], plot(t, stepResponse(makeTf(1, [T 1]), t), 'DisplayName', sprintf('T = %g s', T)); end
yline(1 - exp(-1), ':', '63.2 %', 'Color', grey, 'HandleVisibility', 'off');
finish('First order: 1/(Ts + 1)', 'Time (s)', 'Output');
nexttile;
t = linspace(0, 14, 1401);
for z = [0.1 0.3 0.7 1 2]
    plot(t, stepResponse(makeTf(1, [1 2*z 1]), t), 'DisplayName', sprintf('\\zeta = %g', z));
end
finish('Second order, \omega_n = 1 rad/s', 'Time (s)', 'Output');
nexttile;
z = 0.5;  two = makeTf(1, [1 2*z 1]);
fprintf('\nThird pole at a multiple of the dominant real part (zeta = 0.5):\n');
base = stepMetrics(t, stepResponse(two, t), 1);
for ratio = [2 5 10]
    y = stepResponse(connectTf('series', two, makeTf(1, [1/(ratio*z) 1])), t);
    m = stepMetrics(t, y, 1);
    fprintf('  %2d x: overshoot %.1f %%, settling %.2f s\n', ratio, m.overshoot, m.settling);
    plot(t, y, 'DisplayName', sprintf('third pole %d\\times', ratio));
end
fprintf('  two poles only: overshoot %.1f %%, settling %.2f s\n', base.overshoot, base.settling);
plot(t, stepResponse(two, t), '--', 'Color', grey, 'DisplayName', 'two poles only');
finish('Dominant poles in a third-order system', 'Time (s)', 'Output');
exportFigure(fig, root, '01_time_response.png');

%% 2. Signal flow graph and Mason's rule
simc = tunePid('SIMC', p);
[edges, names] = servoGraph(p, pidTransfer(simc));
s = 1i*logspace(0, 3, 50);
[T, info] = masonGain(edges, 1, 7, s);
direct = connectTf('feedback', connectTf('series', pidTransfer(simc), G), makeTf(1, 1));
fprintf('\n--- 2. Signal flow graph of the position servo ---\n');
for q = info.paths, fprintf('Forward path: %s\n', strjoin(names(q{1}), ' > ')); end
for q = info.loops, fprintf('Loop:         %s\n', strjoin(names(q{1}), ' > ')); end
fprintf('Mason against block-diagram reduction: largest relative difference %.1e\n', ...
    max(abs(T./evalTf(direct, s) - 1)));
fig = newFigure('Signal flow graph', [1000 340]);
drawGraph(edges, names);
exportFigure(fig, root, '02_signal_flow_graph.png');

%% 3. Routh, root locus, Bode and Nyquist of the servo
[Ku, wu] = ultimateGain(G);
[nRight, table] = routhTable(closedLoopPolynomial(G, 1.5*Ku));
m = loopMargins(G);
fprintf('\n--- 3. Stability of the servo with proportional control ---\n');
fprintf('Open-loop poles: %s rad/s\n', strjoin(compose('%.2f', sort(roots(G.den), 'descend')), ', '));
fprintf('Routh: stable for 0 < K < %.3f V/rad, oscillation at %.2f rad/s\n', Ku, wu);
fprintf('By hand:  K < %.3f V/rad at %.2f rad/s\n', handLimit(p), sqrt((p.R*p.b + p.K^2)/(p.L*p.J)));
fprintf('Bode (K = 1): gain margin %.2f dB = factor %.3f at %.2f rad/s, phase margin %.1f deg\n', ...
    m.gm, 10^(m.gm/20), m.wpc, m.pm);
fprintf('First column of the Routh array at 1.5 Ku: %s -> %d right-half-plane poles\n', ...
    strjoin(compose('%.3g', table(:,1)), ', '), nRight);
fig = newFigure('Root locus', [1100 480]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
K = [0 logspace(-3, log10(30*Ku), 4000)];
d = rootLocusData(G, K);
fprintf('Root locus: centroid %.1f rad/s, asymptotes %s deg, breakaway at %.2f rad/s (K = %.3f)\n', ...
    d.centroid, strjoin(compose('%g', d.angles), ', '), d.breakaway(1), d.breakawayGain(1));
nexttile; drawLocus(d, wu);  xlim([-600 300]);  ylim([-450 450]);
title('Root locus of the servo');
nexttile; drawLocus(d, wu);  xlim([-9 3]);  ylim([-90 90]);
title(sprintf('Near the origin: crossing at K_u = %.1f V/rad', Ku));
exportFigure(fig, root, '03_root_locus.png');

fig = newFigure('Bode and Nyquist', [1150 500]);
layout = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
w = logspace(-0.5, 3.5, 800);
levels = [0.25 1 1.5]*Ku;
ax1 = nexttile(1);  ax2 = nexttile(3);  ax3 = nexttile(2, [2 1]);
for k = levels
    L = connectTf('series', makeTf(k, 1), G);
    [mag, phase] = loopFrequency(L, w);
    n = nyquistCount(L);  q = loopMargins(L);
    fprintf('K = %5.2f: phase margin %6.1f deg, encirclements N = %d, P = %d, unstable poles Z = %d\n', ...
        k, q.pm, n.N, n.P, n.Z);
    label = sprintf('K = %.2f K_u', k/Ku);
    plot(ax1, w, 20*log10(mag), 'DisplayName', label);
    if k == levels(1), plot(ax2, w, phase); end
    plot(ax3, real(n.curve), imag(n.curve), 'DisplayName', sprintf('%s, Z = %d', label, n.Z));
end
yline(ax1, 0, ':', 'Color', grey, 'HandleVisibility', 'off');
yline(ax2, -180, ':', ['-180' deg], 'Color', grey);  xline(ax2, wu, ':', '\omega_u', 'Color', grey);
set([ax1 ax2], 'XScale', 'log');  legend(ax1, 'Box', 'off', 'Location', 'southwest');
ylabel(ax1, 'Gain (dB)');  title(ax1, 'Bode plot (the phase does not depend on K)');
ylabel(ax2, 'Phase (degrees)');  xlabel(ax2, 'Frequency (rad/s)');  ylim(ax2, [-280 -80]);
plot(ax3, -1, 0, 'k+', 'MarkerSize', 12, 'DisplayName', 'critical point -1');
xlim(ax3, [-2.5 0.5]);  ylim(ax3, [-1.5 1.5]);  axis(ax3, 'square');
xlabel(ax3, 'Real part');  ylabel(ax3, 'Imaginary part');  title(ax3, 'Nyquist plot, \omega > 0');
legend(ax3, 'Box', 'off', 'Location', 'northwest');
exportFigure(fig, root, '04_bode_nyquist.png');

%% 4. Lead and lag compensators
kv = polyval(plantModel('speed', p).num, 0)/polyval(plantModel('speed', p).den, 0);
Kc = 100/kv;                                    % velocity constant of 100 1/s
fprintf('\n--- 4. Lead and lag for a velocity constant of 100 1/s (K = %.2f) and 50 deg ---\n', Kc);
sets = {'Gain only', makeTf(Kc, 1)};
[lead, a] = designCompensator('lead', G, Kc, 50);
[lag, b] = designCompensator('lag', G, Kc, 50);
fprintf('Lead: ratio %.2f, T = %.4g s;  lag: ratio %.2f, T = %.4g s\n', a.a, a.T, b.a, b.T);
sets = [sets; {'Lead', lead; 'Lag', lag}];
fig = newFigure('Lead and lag', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
t = linspace(0, 8, 16001);
for k = 1:3
    L = connectTf('series', sets{k,2}, G);
    q = loopMargins(L);
    y = stepResponse(connectTf('feedback', L, makeTf(1, 1)), t);
    u = stepMetrics(t, y, 1);
    fprintf('%-10s phase margin %5.1f deg at %5.1f rad/s, overshoot %5.1f %%, settling %.3f s\n', ...
        sets{k,1}, q.pm, q.wgc, u.overshoot, u.settling);
    plot(ax1, w, 20*log10(loopFrequency(L, w)), 'DisplayName', sets{k,1});
    plot(ax2, t, y, 'DisplayName', sprintf('%s, %.0f%s', sets{k,1}, q.pm, deg));
end
set(ax1, 'XScale', 'log');  yline(ax1, 0, ':', 'Color', grey, 'HandleVisibility', 'off');
axes(ax1); finish('Open-loop gain, same low-frequency gain', 'Frequency (rad/s)', 'Gain (dB)');
axes(ax2); finish('Closed-loop unit step', 'Time (s)', 'Angle (rad)');  xlim([0 2]);
exportFigure(fig, root, '05_lead_lag.png');

%% 5. P, PI, PD and PID with the Ziegler-Nichols rules
fprintf('\n--- 5. Controller types: 1 rad step, then 0.1 N m load at 0.6 s ---\n');
sc = servoScenario('nominal');
types = cellfun(@(q) tunePid(q, p), {'P', 'PI', 'PD', 'PID'});
compareControllers(p, types, sc, 'Controller types, Ziegler-Nichols gains');
exportFigure(gcf, root, '06_controller_types.png');

%% 6. Tuning methods and optimisation
limits = struct('Ms', 1.7, 'overshoot', 10, 'noiseGain', 1/p.quantum);
fprintf('\n--- 6. Tuning methods (optimiser limits: Ms %.1f, overshoot %g %%, noise gain %.0f V/rad) ---\n', ...
    limits.Ms, limits.overshoot, limits.noiseGain);
methods = cellfun(@(q) tunePid(q, p), {'PID', 'TL', 'SIMC'});
methods(1).name = 'Ziegler-Nichols';  methods(2).name = 'Tyreus-Luyben';
[best, history] = optimisePid(p, methods([3 2 1]), limits);
fprintf('Cost at the start and end of each search: %s\n', ...
    strjoin(compose('%.3f > %.3f', history(:,1), history(:,2)), ', '));
all_ = [methods best];
compareControllers(p, all_, sc, 'PID tuning methods');
exportFigure(gcf, root, '07_tuning_methods.png');

%% 7. Conditions the optimiser has not seen
fprintf('\n--- 7. Other operating conditions ---\n');
fprintf('%-16s %17s %17s %18s %18s\n', '', 'inertia x 3', '5 Hz ripple', 'encoder', '0.05 rad step');
fprintf('%-16s %17s %17s %18s %18s\n', 'Controller', 'overshoot (%)', 'error (mrad)', ...
    'chatter (V rms)', 'overshoot (%)');
fig = newFigure('Robustness', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
for c = all_
    a = servoPerformance(p, c, servoScenario('inertia'));
    b = servoPerformance(p, c, servoScenario('ripple'));
    e = servoPerformance(p, c, servoScenario('encoder'));
    small = servoPerformance(p, c, servoScenario('small'));
    late = b.run.t > 0.8;
    fprintf('%-16s %17.1f %17.2f %18.3f %18.1f\n', c.name, a.overshoot, ...
        1e3*max(abs(1 - b.run.theta(late))), e.ripple, small.overshoot);
    plot(ax1, a.run.t, a.run.theta, 'DisplayName', c.name);
    plot(ax2, b.run.t, 1e3*(1 - b.run.theta), 'DisplayName', c.name);
end
axes(ax1); finish('Three times the inertia', 'Time (s)', 'Angle (rad)');  xlim([0 1.2]);
axes(ax2); finish('Error with 5 Hz torque ripple', 'Time (s)', 'Error (mrad)');
xlim([0.6 1.2]);  ylim([-450 450]);
exportFigure(fig, root, '08_robustness.png');

%% 8. Simulink cross-check
if license('test', 'Simulink')
    file = fullfile(root, 'simulink', 'position_servo.slx');
    buildServoModel(file, p, best, sc);
    mine = simulateServo(p, best, sc);
    ref = runServoModel(file, mine.t);
    fprintf('\n--- 8. Largest difference between this code and Simulink ---\n');
    fprintf('Angle %.1e rad, current %.1e A\n', max(abs(mine.theta - ref.theta)), max(abs(mine.i - ref.i)));
    load_system(file);
    print('-sposition_servo', '-dpng', '-r150', fullfile(root, 'figures', '09_simulink_model.png'));
    close_system('position_servo', 0);
    fprintf('Saved figure: figures/09_simulink_model.png\n');
end
clear logCleaner

%% Local functions
function finish(name, xText, yText)
title(name);  xlabel(xText);  ylabel(yText);  legend('Box', 'off', 'Location', 'best');
end

function report2(G, name)
wn = sqrt(G.den(3));  z = G.den(2)/(2*wn);
t = linspace(0, 20/(z*wn), 40001);
m = stepMetrics(t, stepResponse(G, t), G.num(end)/G.den(end));
fprintf('%s: wn = %.4g rad/s, zeta = %.3f\n', name, wn, z);
fprintf('  overshoot %.2f %% (formula %.2f %%), settling %.4g s (4/(zeta wn) = %.4g s)\n', ...
    m.overshoot, 100*exp(-pi*z/sqrt(1 - z^2)), m.settling, 4/(z*wn));
end

function K = handLimit(p)                       % Routh for a s^3 + b s^2 + c s + K*Kt
K = (p.L*p.b + p.R*p.J)*(p.R*p.b + p.K^2)/(p.L*p.J)/p.K;
end

function drawLocus(d, wu)
h = plot(real(d.poles), imag(d.poles));
set(h(2:end), 'HandleVisibility', 'off');  h(1).DisplayName = 'branches';
plot(real(d.openPoles), imag(d.openPoles), 'kx', 'MarkerSize', 10, 'DisplayName', 'open-loop poles');
plot(d.breakaway, 0*d.breakaway, 'ks', 'DisplayName', 'breakaway');
plot([0 0], [-wu wu], 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'stability limit');
for k = 1:numel(d.angles)
    plot(d.centroid + [0 2000*cosd(d.angles(k))], [0 2000*sind(d.angles(k))], ':', ...
        'Color', 0.4*[1 1 1], 'LineWidth', 1, 'HandleVisibility', 'off');
end
xline(0, 'Color', 0.7*[1 1 1], 'HandleVisibility', 'off');
xlabel('Real part (rad/s)');  ylabel('Imaginary part (rad/s)');
legend('Location', 'northwest', 'Box', 'off');
end

function drawGraph(edges, names)
% Forward branches are straight lines; feedback branches are arcs below them.
labels = {'1', 'C(s)', '1', '1/(Ls+R)', 'K/(Js+b)', '-K', '1/s', '-1'};
c = portfolioColours();
axis off;  axis equal;  xlim([0.7 7.3]);  ylim([-1.75 0.55]);
for k = 1:numel(edges)
    a = edges(k).from;  b = edges(k).to;
    u = linspace(0, 1, 60);
    x = a + (b - a)*u;
    depth = 0.28*(abs(b - a) - 1)*(b < a);
    y = -4*depth*u.*(1 - u);
    plot(x, y, 'Color', c(1 + (b < a), :), 'LineWidth', 1.8);
    slope = atan2(y(32) - y(30), x(32) - x(30));
    tip = [x(31) y(31)] + 0.07*[cos(slope) sin(slope)];
    wing = tip - 0.14*[cos(slope + [0.4 -0.4]); sin(slope + [0.4 -0.4])].';
    patch([tip(1) wing(:,1).'], [tip(2) wing(:,2).'], c(1 + (b < a), :), 'EdgeColor', 'none');
    text(x(31), y(31) + 0.15, labels{k}, 'HorizontalAlignment', 'center', 'FontSize', 11);
end
plot(1:7, zeros(1, 7), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7);
for k = 1:7
    text(k, 0.32, names{k}, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
title('Signal flow graph of the position servo');
end

function compareControllers(p, list, sc, name)
fprintf('%-16s %7s %7s %7s %6s %6s %9s %8s %8s %9s %9s\n', 'Controller', 'Kp', 'Ki', 'Kd', ...
    'PM', 'Ms', 'Overshoot', 'Rise', 'Settling', 'Load dip', 'ITAE');
fprintf('%-16s %7s %7s %7s %6s %6s %9s %8s %8s %9s %9s\n', '', 'V/rad', 'V/rad/s', 'V s/rad', ...
    'deg', '', '%', 'ms', 'ms', 'mrad', 'mrad s2');
fig = newFigure(name, [950 640]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  ax2 = nexttile;
for c = list
    q = servoPerformance(p, c, sc);
    m = loopMargins(connectTf('series', pidTransfer(c), plantModel('position', p)));
    settle = sprintf('%.1f', 1e3*q.settling);
    if isnan(q.settling), settle = '> 600'; end
    if m.pm < 0, settle = 'unstable'; end
    fprintf('%-16s %7.2f %7.1f %7.3f %6.1f %6.2f %9.1f %8.1f %8s %9.1f %9.2f\n', c.name, ...
        c.Kp, c.Ki, c.Kd, m.pm, m.Ms, q.overshoot, 1e3*q.rise, settle, 1e3*q.dip, 1e3*q.itae);
    plot(ax1, q.run.t, q.run.theta, 'DisplayName', c.name);
    plot(ax2, q.run.t, q.run.u, 'DisplayName', c.name);
end
yline(ax1, 1, ':', 'Color', 0.4*[1 1 1], 'HandleVisibility', 'off');
ylabel(ax1, 'Angle (rad)');  title(ax1, [name ': 1 rad step, 0.1 N m load at 0.6 s']);
legend(ax1, 'Box', 'off', 'Location', 'southeast');
ylabel(ax2, 'Motor voltage (V)');  xlabel(ax2, 'Time (s)');  ylim(ax2, [-26 26]);
linkaxes([ax1 ax2], 'x');  xlim(ax1, [0 1.2]);
end
