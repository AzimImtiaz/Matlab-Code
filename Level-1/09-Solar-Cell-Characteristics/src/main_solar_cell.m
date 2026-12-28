%MAIN_SOLAR_CELL Project 09: I-V and P-V characteristics of a solar cell.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'solar_cell_results.txt');
c = portfolioColours();
cell0 = referenceCell();
fprintf('PROJECT 09: SOLAR CELL I-V AND P-V CHARACTERISTICS\n');
fprintf('Engineering extension of PHY 121. Parameters are illustrative, not measured.\n');
header = @() fprintf('%10s %9s %9s %9s %9s %9s %8s\n', 'Condition', 'Isc (A)', 'Voc (V)', 'Vmp (V)', 'Imp (A)', 'Pmp (W)', 'FF');
line = @(name, m) fprintf('%10s %9.4f %9.4f %9.4f %9.4f %9.4f %8.4f\n', name, m.Isc, m.Voc, m.V, m.I, m.P, m.FF);

%% 1. Reference conditions
p = cellParameters(cell0, 1000, 298.15);
m = maximumPowerPoint(p);
fprintf('\n--- 1. Reference conditions: 1000 W/m^2, 25 degC ---\n');
fprintf('Iph = %.5f A, I0 = %.4e A, n*Vt = %.5f V\n', p.Iph, p.I0, p.a);
header(); line('Reference', m);
V = linspace(0, m.Voc, 400); I = cellCurrent(p, V);
residual = p.Iph - p.I0*(exp((V + I*p.Rs)/p.a) - 1) - (V + I*p.Rs)/p.Rsh - I;
fprintf('Largest model-equation residual on the curve: %.2e A\n', max(abs(residual)));
h = 1e-5; dI = (cellCurrent(p, m.V + h) - cellCurrent(p, m.V - h))/(2*h);
fprintf('At the maximum: dI/dV = %.4f, -I/V = %.4f (equal when dP/dV = 0)\n', dI, -m.I/m.V);
fig = newFigure('Reference', [1000 400]);
subplot(1,2,1); plot(V, I); plot(m.V, m.I, 'ko', 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
text(m.V - 0.02, m.I - 0.6, sprintf('MPP: %.3f V, %.2f A', m.V, m.I), 'HorizontalAlignment', 'right');
xlabel('Voltage (V)'); ylabel('Current (A)'); title('I-V curve'); ylim([0 10]);
subplot(1,2,2); plot(V, V.*I); plot(m.V, m.P, 'ko', 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
text(m.V - 0.02, m.P + 0.15, sprintf('%.2f W', m.P), 'HorizontalAlignment', 'right');
xlabel('Voltage (V)'); ylabel('Power (W)'); title('P-V curve'); ylim([0 5]);
exportFigure(fig, root, '01_reference_curves.png');

%% 2. Irradiance
G = [1000 800 600 400 200];
fprintf('\n--- 2. Irradiance variation at 25 degC ---\n'); header();
fig = newFigure('Irradiance', [1000 420]);
vocG = zeros(size(G));
for k = 1:numel(G)
    pk = cellParameters(cell0, G(k), 298.15); mk = maximumPowerPoint(pk); vocG(k) = mk.Voc;
    line(sprintf('%d W/m2', G(k)), mk);
    V = linspace(0, mk.Voc, 300); I = cellCurrent(pk, V);
    subplot(1,2,1); plot(V, I, 'Color', c(k,:), 'DisplayName', sprintf('%d W/m^2', G(k)));
    plot(mk.V, mk.I, 'k.', 'MarkerSize', 13, 'HandleVisibility', 'off');
    subplot(1,2,2); plot(V, V.*I, 'Color', c(k,:), 'DisplayName', sprintf('%d W/m^2', G(k))); plot(mk.V, mk.P, 'k.', 'MarkerSize', 13, 'HandleVisibility', 'off');
end
fprintf('Voc change from 1000 to 200 W/m^2: %.4f V, n*Vt*ln(5) = %.4f V\n', vocG(1) - vocG(end), p.a*log(5));
subplot(1,2,1); xlabel('Voltage (V)'); ylabel('Current (A)'); title('Irradiance mainly changes current'); ylim([0 10]);
subplot(1,2,2); xlabel('Voltage (V)'); ylabel('Power (W)'); title('Black dots: maximum power points'); ylim([0 5]); legend('Location', 'northwest');
exportFigure(fig, root, '02_irradiance.png');

%% 3. Temperature
Tc = [0 25 50 75];
fprintf('\n--- 3. Temperature variation at 1000 W/m^2 ---\n'); header();
fig = newFigure('Temperature', [1000 420]);
vocT = zeros(size(Tc)); pT = vocT;
for k = 1:numel(Tc)
    pk = cellParameters(cell0, 1000, Tc(k) + 273.15); mk = maximumPowerPoint(pk);
    vocT(k) = mk.Voc; pT(k) = mk.P;
    line(sprintf('%d degC', Tc(k)), mk);
    V = linspace(0, mk.Voc, 300); I = cellCurrent(pk, V);
    subplot(1,2,1); plot(V, I, 'Color', c(k,:), 'DisplayName', sprintf('%d %sC', Tc(k), char(176)));
    plot(mk.V, mk.I, 'k.', 'MarkerSize', 13, 'HandleVisibility', 'off');
    subplot(1,2,2); plot(V, V.*I, 'Color', c(k,:)); plot(mk.V, mk.P, 'k.', 'MarkerSize', 13);
end
fprintf('Average slopes, 25 to 75 degC: Voc %.3f mV/K, Pmp %.3f %%/K\n', 1e3*(vocT(4)-vocT(2))/50, 100*(pT(4)-pT(2))/pT(2)/50);
subplot(1,2,1); xlabel('Voltage (V)'); ylabel('Current (A)'); title('Temperature mainly changes voltage'); ylim([0 10]); legend('Location', 'southwest');
subplot(1,2,2); xlabel('Voltage (V)'); ylabel('Power (W)'); title('Hotter cells give less power'); ylim([0 5]);
exportFigure(fig, root, '03_temperature.png');

%% 4. Parasitic resistances
fig = newFigure('Resistances', [1000 400]);
fprintf('\n--- 4. Effect of series and shunt resistance on fill factor ---\n');
Rs = [0 0.004 0.010]; Rsh = [10 1 0.3];
for k = 1:3
    trial = cell0; trial.Rs = Rs(k); pk = cellParameters(trial, 1000, 298.15); mk = maximumPowerPoint(pk);
    fprintf('Rs = %4.0f mohm, Rsh = 10 ohm: FF = %.4f, Pmp = %.4f W\n', 1e3*Rs(k), mk.FF, mk.P);
    V = linspace(0, mk.Voc, 300);
    subplot(1,2,1); plot(V, cellCurrent(pk, V), 'DisplayName', sprintf('R_s = %.0f m\\Omega', 1e3*Rs(k)));
end
for k = 1:3
    trial = cell0; trial.Rsh = Rsh(k); pk = cellParameters(trial, 1000, 298.15); mk = maximumPowerPoint(pk);
    fprintf('Rs = 4 mohm, Rsh = %4.1f ohm: FF = %.4f, Pmp = %.4f W\n', Rsh(k), mk.FF, mk.P);
    V = linspace(0, mk.Voc, 300);
    subplot(1,2,2); plot(V, cellCurrent(pk, V), 'DisplayName', sprintf('R_{sh} = %.1f \\Omega', Rsh(k)));
end
subplot(1,2,1); xlabel('Voltage (V)'); ylabel('Current (A)'); title('Series resistance flattens the knee'); ylim([0 10]); legend('Location', 'southwest');
subplot(1,2,2); xlabel('Voltage (V)'); ylabel('Current (A)'); title('Low shunt resistance tilts the top'); ylim([0 10]); legend('Location', 'southwest');
exportFigure(fig, root, '04_parasitic_resistances.png');
clear logCleaner
