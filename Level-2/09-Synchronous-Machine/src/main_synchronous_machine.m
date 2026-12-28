%MAIN_SYNCHRONOUS_MACHINE Level-2 Project 09: tests, regulation, V-curves, stability.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'synchronous_machine_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 09: SYNCHRONOUS MACHINE\n');

%% 1. Open- and short-circuit tests
g = generatorData();
x = synchronousReactance(g);
fprintf('\n--- 1. 45 kVA generator, reactance from the two tests ---\n');
fprintf('Unsaturated %.3f ohm (%.2f pu), saturated %.3f ohm (%.2f pu), short-circuit ratio %.2f\n', ...
    x.unsaturated, x.unsaturated/x.base, x.saturated, x.saturated/x.base, x.scr);
If = linspace(0.02, 5, 150);  E = voltageForField(g, If);
fig = newFigure('Tests', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(If, E); plot(If, g.airGap*If, '--', 'Color', grey);
plot([2.20 2.84], [202 220], 'ko', 'MarkerFaceColor', 'k');
xlabel('Field current (A)'); ylabel('Line voltage (V)'); title('Open-circuit characteristic'); ylim([0 350]);
legend('Fitted curve', 'Air-gap line', 'Published readings', 'Location', 'southeast', 'Box', 'off');
nexttile; plot(If, E/sqrt(3)./(g.scc*If)); yline(x.unsaturated, '--', 'unsaturated', 'Color', grey, 'FontSize', 9);
plot(g.IfRated, x.saturated, 'ko', 'MarkerFaceColor', 'k'); text(g.IfRated + 0.12, x.saturated + 0.02, 'rated voltage', 'FontSize', 9);
xlabel('Field current (A)'); ylabel('Synchronous reactance (\Omega)'); title('Reactance falls with saturation'); ylim([0 1.2]);
exportFigure(fig, root, '01_machine_tests.png');

%% 2. Voltage regulation
methods = {'emf', 'mmf', 'potier'};  labels = {'EMF method', 'MMF method', 'Potier method'};
pf = [0.8 1 0.8];  phi = [acos(0.8) 0 -acos(0.8)];  words = {'0.8 lagging', 'unity', '0.8 leading'};
fprintf('\n--- 2. Regulation at rated current (%%), field current in brackets (A) ---\n');
fprintf('%-13s %18s %18s %18s\n', 'Power factor', labels{:});
for k = 1:3
    fprintf('%-13s', words{k});
    for j = 1:3
        [r, f] = voltageRegulation(g, g.I, phi(k), methods{j});
        fprintf(' %11.1f (%.2f)', 100*r, f);
    end
    fprintf('\n');
end
a = linspace(-pi/2, pi/2, 91);
fig = newFigure('Regulation', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;
for j = 1:3, plot(rad2deg(a), 100*arrayfun(@(q) voltageRegulation(g, g.I, q, methods{j}), a)); end
yline(0, ':', 'Color', grey, 'HandleVisibility', 'off');
xlabel('Current angle (deg): leading < 0 < lagging'); ylabel('Regulation (%)'); title('Three methods at rated current');
xlim([-90 90]); xticks(-90:30:90); legend(labels, 'Location', 'northwest', 'Box', 'off');
nexttile; I = linspace(0, 1.2*g.I, 40);
for k = 1:3
    f = zeros(size(I));
    for n = 1:numel(I), [~, f(n)] = voltageRegulation(g, I(n), phi(k), 'potier'); end
    plot(I, f);
end
xline(g.I, ':', 'rated', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off');
xlabel('Armature current (A)'); ylabel('Field current (A)'); title('Field current for constant voltage'); xlim([0 145]);
legend(words, 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '02_regulation.png');

%% 3. Motor: V-curves and plant power factor
m = motorData();
Pin = m.Pshaft + m.Pmech;
r = motorPoint(m, Pin, m.E);
c = correctPlant(m, 100e3, 0.70, 0.95);
Qp = 100e3*tan(acos(0.70));
fprintf('\n--- 3. 80 hp motor ---\n');
fprintf('E = %d V: %.2f A per phase, power factor %.3f, load angle %.2f deg\n', m.E, abs(r.I), r.pf, rad2deg(r.delta));
fprintf('Lowest excitation at full load %.0f V\n', Pin*m.Xs/(3*m.V));
fprintf('Plant 100 kW at 0.70 lagging plus motor, target 0.95:\n');
fprintf('  excitation %.0f V, motor supplies %.1f kvar at power factor %.2f leading\n', c.E, -c.Qmotor/1e3, c.pfMotor);
fprintf('  motor current %.1f A per phase (%.0f %% more), plant line current %.0f A -> %.0f A\n', ...
    c.Iphase, 100*(c.Iphase/abs(r.I) - 1), c.before, c.after);
fig = newFigure('Motor', [1100 440]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; Ex = linspace(100, 900, 801);  part = [0 0.5 1];
for k = 1:3, plot(Ex, abs(motorPoint(m, part(k)*Pin, Ex).I)); end
u = linspace(0, Pin, 30);
plot(excitationFor(m, u, 0), u/(3*m.V), ':', 'Color', grey);
xlabel('Excitation voltage (V)'); ylabel('Phase current (A)'); title('V-curves'); ylim([0 110]);
legend('No load', 'Half load', 'Full load', 'Unity power factor', 'Location', 'north', 'Box', 'off');
nexttile; k = 1e-3;
plot(k*[0 100e3], k*[0 Qp]); plot(k*[100e3 c.P], k*[Qp Qp], '--', 'Color', hue(3,:));
plot(k*[100e3 c.P], k*[Qp Qp + c.Qmotor], 'Color', hue(3,:));
plot(k*[0 c.P], k*[0 Qp + c.Qmotor], 'Color', hue(2,:));
xlabel('Active power (kW)'); ylabel('Reactive power (kvar)'); title('Power factor correction'); xlim([0 180]); ylim([0 150]);
legend('Plant', 'Motor at unity power factor', 'Motor over-excited', 'Total, 0.95', 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '03_motor_excitation.png');

%% 4. Salient poles
s = salientPole(1, 0.6, 1, 1, acos(0.8));
d = linspace(0, pi, 1801);
[P, Pe, Pr] = powerAngle(1, 0.6, 1, s.E, d);
[top, k] = max(P);
fprintf('\n--- 4. Salient-pole generator, xd = 1.0, xq = 0.6 per unit ---\n');
fprintf('Rated load at 0.8 lagging: E = %.3f pu, load angle %.2f deg\n', s.E, rad2deg(s.delta));
fprintf('Maximum power %.3f pu at %.1f deg; round rotor %.3f pu at 90 deg\n', top, rad2deg(d(k)), max(Pe));
fprintf('Without any excitation it can still deliver %.3f pu\n', max(Pr));
fig = newFigure('Power angle', [760 440]);
plot(rad2deg(d), P); plot(rad2deg(d), Pe, '--'); plot(rad2deg(d), Pr, '--');
plot(rad2deg(s.delta), 0.8, 'ko', 'MarkerFaceColor', 'k'); yline(0, ':', 'Color', grey, 'HandleVisibility', 'off');
xlabel('Load angle (deg)'); ylabel('Power (per unit)'); title('Power of a salient-pole machine'); xlim([0 180]); xticks(0:30:180);
legend('Total', 'Excitation part', 'Reluctance part', 'Rated load', 'Box', 'off');
exportFigure(fig, root, '04_salient_pole.png');

%% 5. Sudden load
ws = 2*pi*m.f/m.p;
Tmax = 3*m.V*m.E/(m.Xs*ws);
T0 = 150;  T1 = 500;
lim = stepLimit(T0, Tmax);
fprintf('\n--- 5. Sudden load, starting from %d N m ---\n', T0);
fprintf('Pull-out torque with slow loading %.0f N m, with a sudden step %.0f N m (equal areas)\n', Tmax, lim);
step_ = @(T) @(t) T0 + (T - T0)*(t >= 0.05);
damp = 30;                                      % assumed damper winding [N m s/rad]
y = simulateSwing(m, m.E, step_(T1), 0, 0.6);
z = simulateSwing(m, m.E, step_(T1), damp, 1);
fprintf('Step to %d N m: load angle swings to %.1f deg and would settle at %.1f deg\n', ...
    T1, rad2deg(max(y.delta)), rad2deg(asin(T1/Tmax)));
hasReference = license('test', 'Simulink') && license('test', 'Power_System_Blocks');
if hasReference
    b = runReferenceSwing(m, m.E, T0, T1, 0.05, 0.6);
    [tb, k] = unique(b.t);
    y2 = simulateSwing(m, m.E, step_(T1), 0, tb);
    fprintf('Largest difference from the MathWorks machine: %.2f deg\n', max(abs(rad2deg(b.delta(k) - y2.delta))));
end
fig = newFigure('Swing', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(y.t, rad2deg(y.delta));
if hasReference, plot(b.t, rad2deg(b.delta), '--'); end
plot(z.t, rad2deg(z.delta), 'Color', hue(3,:));
xlabel('Time (s)'); ylabel('Load angle (deg)'); title('Step from 150 to 500 N m'); xlim([0 0.6]); ylim([0 55]);
names = {'No damping', 'MathWorks machine', 'With damper winding'};
legend(names([true hasReference true]), 'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');
nexttile;
for q = [0.98 1.02]
    w = simulateSwing(m, m.E, step_(q*lim), 0, 0.6);
    plot(w.t, rad2deg(w.delta));
end
yline(180 - rad2deg(asin(lim/Tmax)), ':', 'point of no return', 'Color', grey, 'FontSize', 9, 'HandleVisibility', 'off');
xlabel('Time (s)'); ylabel('Load angle (deg)'); title('Just below and above the limit'); xlim([0 0.6]); ylim([0 360]);
legend(compose('%.0f N m', [0.98 1.02]*lim), 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '05_sudden_load.png');
clear logCleaner
