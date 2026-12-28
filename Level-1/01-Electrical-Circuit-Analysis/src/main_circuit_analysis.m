%MAIN_CIRCUIT_ANALYSIS Project 01: run every circuit example.
%   Regenerates all files in figures/ and results/.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'circuit_analysis_results.txt');
c = portfolioColours();
fprintf('PROJECT 01: ELECTRICAL CIRCUIT ANALYSIS SOLVER\n');

%% 1. Ohm's law, series/parallel networks and dividers
fprintf('\n--- 1. Ohm''s law and resistor networks ---\n');
[~, I] = ohmsLaw(12, [], 4);
fprintf('12 V across 4 ohm: I = %.4f A\n', I);
fprintf('Series   10, 20, 30 ohm: Req = %.4f ohm\n', seriesResistance([10 20 30]));
fprintf('Parallel 10, 20, 30 ohm: Req = %.4f ohm (exact 60/11 = %.4f)\n', ...
    parallelResistance([10 20 30]), 60/11);
fprintf('12 V divider over 10, 20, 30 ohm: %s V\n', mat2str(voltageDivider(12, [10 20 30]), 5));
fprintf('11 A divider over 10, 20, 30 ohm: %s A\n', mat2str(currentDivider(11, [10 20 30]), 5));

%% 2. Circuit A: two meshes (from Circuit_Simulation_01.m in this repository)
fprintf('\n--- 2. Circuit A: mesh and nodal analysis ---\n');
circuitA = {'V1', 1, 0, 50
            'R2', 1, 2, 10
            'R3', 2, 0, 20
            'R4', 2, 3, 5
            'R5', 3, 0, 15};
mesh = solveMesh([10 1 0; 20 1 2; 5 2 0; 15 2 0], [50; 0]);
nodal = solveNodal(circuitA);
fprintf('Mesh resistance matrix:\n');  disp(mesh.R);
fprintf('Mesh currents: I1 = %.4f A, I2 = %.4f A\n', mesh.meshCurrent);
fprintf('KVL residuals: %.2e V, %.2e V\n', mesh.kvlResidual);
fprintf('Node voltages: V1 = %.4f V, V2 = %.4f V, V3 = %.4f V\n', nodal.nodeVoltage);
fprintf('KCL residuals: %.2e A, %.2e A, %.2e A\n', kclResidual(circuitA, nodal));
fprintf('Largest mesh/nodal current difference: %.2e A\n', ...
    max(abs(mesh.resistorCurrent - nodal.elementCurrent(2:5))));

%% 3. Circuit B: three sources
fprintf('\n--- 3. Circuit B: nodal analysis with three sources ---\n');
circuitB = {'V1', 1, 0, 12
            'V2', 3, 0, 6
            'I1', 0, 2, 1
            'R1', 1, 2, 4
            'R2', 3, 2, 3
            'RL', 2, 0, 6};
solB = solveNodal(circuitB);
handV2 = (12/4 + 6/3 + 1) / (1/4 + 1/3 + 1/6);
fprintf('System matrix A (3 node equations, then 2 source equations):\n'); disp(solB.A);
fprintf('Node 2: computed %.6f V, hand calculation %.6f V\n', solB.nodeVoltage(2), handV2);
absorbed = solB.elementVoltage .* solB.elementCurrent;
fprintf('%-5s %12s %12s %14s\n', 'Elem', 'Voltage (V)', 'Current (A)', 'Absorbed (W)');
for k = 1:size(circuitB, 1)
    fprintf('%-5s %12.4f %12.4f %14.4f\n', circuitB{k,1}, solB.elementVoltage(k), ...
        solB.elementCurrent(k), absorbed(k));
end
fprintf('Power balance (sum of absorbed power): %.2e W\n', sum(absorbed));
fprintf('Largest KCL residual: %.2e A\n', max(abs(kclResidual(circuitB, solB))));

%% 4. Superposition
fprintf('\n--- 4. Superposition at node 2 of Circuit B ---\n');
[parts, sourceNames, total] = superposition(circuitB);
for k = 1:numel(sourceNames)
    fprintf('%s alone: %.4f V\n', sourceNames{k}, parts(2,k));
end
fprintf('Sum: %.4f V, direct solution: %.4f V\n', total(2), solB.nodeVoltage(2));

%% 5. Thevenin, Norton and maximum power transfer
fprintf('\n--- 5. Thevenin and Norton equivalents seen by RL ---\n');
eq = theveninEquivalent(circuitB(1:5,:), 2, 0);
fprintf('Vth = %.4f V (hand 72/7 = %.4f)\n', eq.Vth, 72/7);
fprintf('Rth = %.4f ohm (hand 4||3 = %.4f)\n', eq.Rth, 12/7);
fprintf('In  = %.4f A (hand 12/4 + 6/3 + 1 = 6)\n', eq.In);
fprintf('Vth - In*Rth = %.2e V\n', eq.checkError);
fprintf('Voltage on 6 ohm load from equivalent: %.4f V\n', eq.Vth*6/(eq.Rth + 6));

fprintf('\n--- 6. Maximum power transfer ---\n');
RL = linspace(0, 10, 100001);
[P, eff] = loadPower(eq.Vth, eq.Rth, RL);
[Pmax, idx] = max(P);
fprintf('Sweep:   Pmax = %.4f W at RL = %.4f ohm\n', Pmax, RL(idx));
fprintf('Theory:  Pmax = %.4f W at RL = Rth = %.4f ohm\n', eq.Vth^2/(4*eq.Rth), eq.Rth);
fprintf('Efficiency at maximum power: %.2f %%\n', 100*eff(idx));

%% Figures
fig = newFigure('Circuit A', [950 380]);
subplot(1,2,1);
bar(nodal.nodeVoltage, 0.5, 'FaceColor', c(1,:), 'EdgeColor', 'none');
text(1:3, nodal.nodeVoltage + 2, compose('%.2f V', nodal.nodeVoltage), 'HorizontalAlignment', 'center');
set(gca, 'XTick', 1:3, 'XTickLabel', {'Node 1','Node 2','Node 3'}); ylim([0 58]);
ylabel('Voltage (V)'); title('Circuit A: node voltages');
subplot(1,2,2);
b = bar([mesh.resistorCurrent nodal.elementCurrent(2:5)], 0.8, 'EdgeColor', 'w');
b(1).FaceColor = c(1,:); b(2).FaceColor = c(2,:);
set(gca, 'XTick', 1:4, 'XTickLabel', {'R2','R3','R4','R5'}); ylim([0 3.2]);
ylabel('Current (A)'); title('Two methods give the same currents');
legend('Mesh analysis', 'Nodal analysis', 'Location', 'northeast');
exportFigure(fig, root, '01_mesh_vs_nodal.png');

fig = newFigure('Superposition', [700 400]);
bar([parts(2,:) total(2)], 0.55, 'FaceColor', c(1,:), 'EdgeColor', 'none');
text(1:4, [parts(2,:) total(2)] + 0.3, compose('%.3f V', [parts(2,:) total(2)]), 'HorizontalAlignment', 'center');
set(gca, 'XTick', 1:4, 'XTickLabel', [strcat(sourceNames, ' alone'), {'Sum'}]);
yline(solB.nodeVoltage(2), 'k--', 'Direct solution', 'LabelHorizontalAlignment', 'left');
ylim([0 9.5]); ylabel('Node 2 voltage (V)'); title('Circuit B: superposition at node 2');
exportFigure(fig, root, '02_superposition.png');

fig = newFigure('Maximum power', [950 400]);
subplot(1,2,1);
plot(RL, P, 'Color', c(1,:));
plot(eq.Rth, eq.Vth^2/(4*eq.Rth), 'ko', 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
text(eq.Rth + 0.4, Pmax, sprintf('%.2f W at R_L = R_{th} = %.3f \\Omega', Pmax, eq.Rth));
xlabel('Load resistance (\Omega)'); ylabel('Load power (W)'); ylim([0 18]);
title('Load power peaks at R_L = R_{th}');
subplot(1,2,2);
plot(RL, 100*eff, 'Color', c(1,:));
plot(eq.Rth, 50, 'ko', 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
text(eq.Rth + 0.4, 48, '50 % at maximum power');
xlabel('Load resistance (\Omega)'); ylabel('Efficiency (%)'); ylim([0 100]);
title('Efficiency keeps rising with R_L');
exportFigure(fig, root, '03_maximum_power_transfer.png');

fig = newFigure('Terminal characteristic', [700 420]);
iLine = linspace(0, eq.In, 50);
plot(iLine, eq.Vth - eq.Rth*iLine, 'Color', c(1,:), 'DisplayName', 'Thevenin line V = V_{th} - I R_{th}');
Rtest = [0.5 1 2 6 20];
pts = zeros(numel(Rtest), 2);
for k = 1:numel(Rtest)
    s = solveNodal([circuitB(1:5,:); {'RL', 2, 0, Rtest(k)}]);
    pts(k,:) = [s.elementCurrent(end), s.nodeVoltage(2)];
end
plot(pts(:,1), pts(:,2), 'o', 'Color', c(2,:), 'MarkerFaceColor', c(2,:), 'MarkerSize', 8, ...
    'DisplayName', 'Full circuit solved with five loads');
xlabel('Load current (A)'); ylabel('Terminal voltage (V)'); legend('Location', 'northeast');
title('The equivalent reproduces the full circuit');
exportFigure(fig, root, '04_thevenin_line.png');
clear logCleaner
