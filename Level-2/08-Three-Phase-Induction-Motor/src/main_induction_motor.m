%MAIN_INDUCTION_MOTOR Level-2 Project 08: torque, tests, starting, speed control.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'induction_motor_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 08: THREE-PHASE INDUCTION MOTOR\n');
m = motorData();
ns = 60*m.f/m.p;

%% 1. Full load and torque-speed characteristic
r = solveMotor(m, m.sFull);
q = maximumTorque(m);
fprintf('\n--- 1. Full load, slip %.2f ---\n', m.sFull);
fprintf('Speed %.0f rpm, current %.1f A, power factor %.3f\n', r.rpm, abs(r.I1), r.pf);
fprintf('Losses (W): stator copper %.0f, rotor copper %.0f, friction %d\n', r.Pscl, r.Prcl, m.Prot);
fprintf('Output %.2f kW, load torque %.1f N m, efficiency %.2f %%\n', r.Pout/1e3, r.Tload, 100*r.eff);
fprintf('Pull-out torque %.1f N m (%.2f x full load) at slip %.3f, %.0f rpm\n', q.T, q.T/r.T, q.s, ns*(1 - q.s));
s = [linspace(1, 0.2, 200) linspace(0.2, 1e-4, 400)];
c = solveMotor(m, s);
Rext = [0 0.6 1.8 startingMethods(m).Rext];
fig = newFigure('Characteristic', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for k = 1:4, plot(c.rpm, solveMotor(m, s, m.V, m.f, Rext(k)).T); end
xlabel('Speed (rpm)'); ylabel('Torque (N m)'); title('Torque with added rotor resistance'); ylim([0 150]); xlim([0 1800]);
legend(compose('+%.1f \\Omega', Rext), 'Location', 'northwest', 'NumColumns', 2, 'Box', 'off');
nexttile; plot(c.rpm, abs(c.I1)); plot(r.rpm, abs(r.I1), 'ko', 'MarkerFaceColor', 'k');
xlabel('Speed (rpm)'); ylabel('Line current (A)'); title('Current without added resistance'); ylim([0 75]); xlim([0 1800]);
text(r.rpm - 30, abs(r.I1), 'full load', 'HorizontalAlignment', 'right', 'FontSize', 9);
exportFigure(fig, root, '01_characteristics.png');

%% 2. Parameters from the standard tests
t = standardTests(m, 15);
p = parametersFromTests(t, m.f);
fprintf('\n--- 2. Standard tests and recovered parameters ---\n');
fprintf('No load: %d V, %.2f A, %.0f W. Locked rotor at %d Hz: %.1f V, %.1f A, %.0f W\n', ...
    t.noLoad.V, t.noLoad.I, t.noLoad.P, t.locked.f, t.locked.V, t.locked.I, t.locked.P);
fprintf('%-12s %8s %8s %8s %8s %8s\n', '', 'R1', 'X1', 'R2', 'X2', 'Xm');
fprintf('%-12s %8.3f %8.3f %8.3f %8.3f %8.2f\n', 'True', m.R1, m.X1, m.R2, m.X2, m.Xm);
fprintf('%-12s %8.3f %8.3f %8.3f %8.3f %8.2f\n', 'From tests', p.R1, p.X1, p.R2, p.X2, p.Xm);

%% 3. Starting
a = startingMethods(m);
fprintf('\n--- 3. Starting, relative to full load ---\n%-34s %10s %10s\n', 'Method', 'Current', 'Torque');
for k = 1:4, fprintf('%-34s %10.2f %10.2f\n', a.name{k}, a.current(k), a.torque(k)); end
fan = @(w) r.Tload*(w/r.w).^2;
w0 = 2*pi*m.f/m.p;
star = fzero(@(w) solveMotor(m, 1 - w/w0).T/3 - fan(w), [20 w0*(1 - q.s)]);
z = solveMotor(m, 1 - star/w0);
fprintf('Star connection with a fan load reaches only %.0f rpm; the change to delta there\n', star*30/pi);
fprintf('draws %.2f x full-load current, against %.2f x for direct starting\n', abs(z.I1)/abs(r.I1), a.current(1));
fig = newFigure('Starting', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; b = bar([a.current a.torque], 'EdgeColor', 'none');
b(1).FaceColor = hue(2,:); b(2).FaceColor = hue(1,:); yline(1, ':', 'Color', grey);
set(gca, 'XTick', 1:4, 'XTickLabel', {'Direct', 'Star-delta', 'Auto 65 %', 'Rotor R'});
ylabel('Multiple of full load'); title('Standstill current and torque'); legend('Line current', 'Torque', 'Box', 'off');
nexttile; plot(c.rpm, c.T, c.rpm, c.T/3); plot(c.rpm, fan(c.w), '--', 'Color', grey);
plot(star*30/pi, fan(star), 'ko', 'MarkerFaceColor', 'k');
xlabel('Speed (rpm)'); ylabel('Torque (N m)'); title('Star-delta starting of a fan'); ylim([0 150]); xlim([0 1800]);
legend('Delta', 'Star', 'Fan', 'Star connection stops here', 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '02_starting.png');

%% 4. Variable frequency
f = [60 45 30 15 5];
Vc = voltageForFrequency(m, f, 'constant');  Vb = voltageForFrequency(m, f, 'boosted');
fig = newFigure('Drive', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
laws = {Vc, 'Constant V/f'; Vb, 'V/f with voltage boost'};
for j = 1:2
    nexttile;
    for k = 1:numel(f)
        d = solveMotor(m, linspace(1, 1e-4, 800), laws{j,1}(k), f(k));
        plot(d.rpm, d.T);
    end
    yline(80, ':', '80 N m', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off');
    xlabel('Speed (rpm)'); ylabel('Torque (N m)'); title(laws{j,2}); ylim([0 150]); xlim([0 1800]);
    legend(compose('%d Hz', f), 'Orientation', 'horizontal', 'Location', 'north', 'Box', 'off');
end
exportFigure(fig, root, '03_variable_frequency.png');
fprintf('\n--- 4. Variable-frequency drive ---\n%6s %14s %14s %16s %18s\n', 'f (Hz)', 'V const (V)', ...
    'V boosted (V)', 'Tmax const (N m)', 'Speed at 80 N m');
for k = 1:numel(f)
    u = maximumTorque(m, Vb(k), f(k));
    s80 = fzero(@(s) solveMotor(m, s, Vb(k), f(k)).T - 80, [1e-6 u.s]);
    fprintf('%6d %14.0f %14.0f %16.1f %14.0f rpm\n', f(k), Vc(k), Vb(k), maximumTorque(m, Vc(k), f(k)).T, ...
        solveMotor(m, s80, Vb(k), f(k)).rpm);
end

%% 5. Starting transient
load_ = @(t, w) 80*(t >= 0.6);
d = simulateMotor(m, load_, 0.9);
free = d.t < 0.6;
KE = 0.5*m.J*max(d.w(free))^2;
fprintf('\n--- 5. Direct start without load, 80 N m applied at 0.6 s ---\n');
fprintf('Peak current %.0f A (%.1f x full-load peak), peak torque %.0f N m\n', max(abs(d.ia)), ...
    max(abs(d.ia))/(sqrt(2)*abs(r.I1)), max(d.T));
fprintf('Heat in the rotor during the start %.0f J, kinetic energy %.0f J\n', ...
    trapz(d.t(free), d.lossRotor(free)), KE);
fprintf('Final speed %.2f rpm, equivalent circuit %.2f rpm\n', d.w(end)*30/pi, ...
    solveMotor(m, fzero(@(s) solveMotor(m, s).T - 80, [1e-6 q.s])).rpm);
hasReference = license('test', 'Simulink') && license('test', 'Power_System_Blocks');
if hasReference
    e = runReferenceMotor(m, 0.6, 80, 0.9);
    [x, k] = unique(e.t);  y = simulateMotor(m, load_, x);
    fprintf('Largest difference from the MathWorks machine: %.3f rad/s, %.2f A, %.2f N m\n', ...
        max(abs(e.w(k) - y.w)), max(abs(e.ia(k) - y.ia)), max(abs(e.T(k) - y.T)));
end
fig = newFigure('Transient', [1100 620]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
panels = {'w', 'Speed (rad/s)', 'Speed'; 'ia', 'Current (A)', 'Phase current'; 'T', 'Torque (N m)', 'Torque'};
for j = 1:3
    nexttile; plot(d.t, d.(panels{j,1}), 'LineWidth', 1.4);
    if hasReference, plot(e.t, e.(panels{j,1}), '--', 'LineWidth', 0.9); end
    ylabel(panels{j,2}); xlabel('Time (s)'); title(panels{j,3});
    if j == 1 && hasReference, legend('This project', 'MathWorks machine', 'Location', 'southeast', 'Box', 'off'); end
end
nexttile; plot(d.w(free)*30/pi, d.T(free), 'LineWidth', 1); plot(c.rpm, c.T, 'LineWidth', 2.2);
xlabel('Speed (rpm)'); ylabel('Torque (N m)'); title('Real start and steady-state curve');
legend('Transient', 'Steady state', 'Location', 'northwest', 'Box', 'off'); ylim([-60 170]);
exportFigure(fig, root, '04_transient.png');
clear logCleaner
