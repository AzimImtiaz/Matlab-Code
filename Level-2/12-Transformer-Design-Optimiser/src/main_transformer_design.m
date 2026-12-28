%MAIN_TRANSFORMER_DESIGN Level-2 Project 12: cheapest transformer to buy or to own.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'), ...
    fullfile(root, '..', '07-Electrostatic-Field-Solver', 'src'));
logCleaner = startLog(root, 'transformer_design_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
fprintf('LEVEL-2 PROJECT 12: TRANSFORMER DESIGN OPTIMISER\n');
s = designSpec();
[A, B] = lossValues(s);
fprintf('\n%g kVA, %g / %g V, %d Hz. Value of losses: A = %.2f USD/W, B = %.2f USD/W\n', ...
    s.S/1e3, s.V1, s.V2, s.f, A, B);

%% 1. Two goals
goals = {'price', 'lifetime'};  names = {'Lowest price', 'Lowest lifetime cost'};
[x1, r1, all] = optimiseDesign(s, 'price');
[x2, r2] = optimiseDesign(s, 'lifetime');
fprintf('\n--- 1. Best designs out of %.1f million, %.0f thousand within all limits ---\n', numel(all.ok)/1e6, nnz(all.ok)/1e3);
fprintf('%-34s %14s %14s\n', '', 'Lowest price', 'Lowest cost');
row = @(name, a, b, k) fprintf('%-34s %14.*f %14.*f\n', name, k, a, k, b);
row('Core circle (mm)', 1e3*x1.d, 1e3*x2.d, 0);
row('Window height (mm)', 1e3*x1.Hw, 1e3*x2.Hw, 0);
row('Window width (mm)', 1e3*r1.Ww, 1e3*r2.Ww, 0);
row('Turns, low voltage', x1.N2, x2.N2, 0);
row('Turns, high voltage', r1.N1, r2.N1, 0);
row('Conductor, low voltage (mm^2)', 1e6*r1.a2, 1e6*r2.a2, 1);
row('Conductor, high voltage (mm^2)', 1e6*r1.a1, 1e6*r2.a1, 2);
row('Current density, low (A/mm^2)', x1.J2/1e6, x2.J2/1e6, 2);
row('Current density, high (A/mm^2)', x1.J1/1e6, x2.J1/1e6, 2);
row('Flux density (T)', r1.B, r2.B, 2);
row('Copper (kg)', r1.mCu, r2.mCu, 1);
row('Core steel (kg)', r1.mFe, r2.mFe, 1);
row('No-load loss (W)', r1.P0, r2.P0, 0);
row('Load loss (W)', r1.Pk, r2.Pk, 0);
row('Impedance (%)', 100*r1.Z, 100*r2.Z, 2);
p1 = performance(s, r1, 0.5, 1);  p2 = performance(s, r2, 0.5, 1);
row('Efficiency at half load (%)', 100*p1.eff, 100*p2.eff, 2);
q1 = performance(s, r1, 1, 0.8);  q2 = performance(s, r2, 1, 0.8);
row('Regulation, full load 0.8 lag (%)', 100*q1.regulation, 100*q2.regulation, 2);
row('Rise of a plain tank (K)', r1.risePlain, r2.risePlain, 0);
row('Extra cooling tubes (m^2)', r1.tubes, r2.tubes, 2);
row('Price (USD)', r1.price, r2.price, 0);
row('Price + losses, 20 years (USD)', r1.lifetime, r2.lifetime, 0);

fig = newFigure('Drawing', [1100 520]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
a = nexttile; b = nexttile;
drawDesign(a, b, s, x2, r2, hue);
title(a, 'Section through both limbs'); title(b, 'Section of one limb');
exportFigure(fig, root, '01_design_drawing.png');

fig = newFigure('Search', [760 480]);
k = find(all.ok);  k = k(1:7:end);
scatter(all.price(k), all.lifetime(k), 3, 0.75*[1 1 1], 'filled');
plot(r1.price, r1.lifetime, 'o', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:), 'MarkerSize', 9);
plot(r2.price, r2.lifetime, 'o', 'Color', hue(1,:), 'MarkerFaceColor', hue(1,:), 'MarkerSize', 9);
xlabel('Price (USD)'); ylabel('Price and losses over 20 years (USD)'); title('Designs within the limits');
xlim([500 1600]); ylim([2200 3400]);
legend(['Designs within limits', names], 'Location', 'northeast', 'Box', 'off');
exportFigure(fig, root, '02_search.png');

%% 2. Leakage field
h = 0.5e-3;
f = leakageField(s, round([r2.bL r2.bH]/h)*h, x2.Hw, r2.Hc, h);
fprintf('\n--- 2. Leakage inductance from the field solver of Project 07 ---\n');
fprintf('Field solver %.1f nH/m, simple formula %.1f (%+.1f %%), with Rogowski factor %.1f (%+.1f %%)\n', ...
    1e9*f.L, 1e9*f.simple, 100*(f.simple/f.L - 1), 1e9*f.rogowski, 100*(f.rogowski/f.L - 1));
NI = r2.N1/2*s.S/s.V1*sqrt(2);                  % peak ampere-turns per limb
fig = newFigure('Leakage', [1100 480]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; contour(1e3*f.x, 1e3*f.y, f.A, 24, 'LineWidth', 1); colormap(gca, grey);
for k = [1 3], rectangle('Position', 1e3*[f.edges(k), s.cEnd, diff(f.edges(k:k+1)), r2.Hc], 'EdgeColor', hue(2 - (k > 1),:), 'LineWidth', 1.6); end
axis equal; xlim(1e3*f.x([1 end])); ylim(1e3*f.y([1 end])); xlabel('mm'); ylabel('mm'); title('Leakage field in half a window');
nexttile; m = round(numel(f.y)/2);
By = -diff(f.A(m,:))/h*NI*1e3;
ideal = 4e-7*pi*NI/r2.Hc*1e3*[0 0 1 1 0 0];
plot(1e3*(f.x(1:end-1) + h/2), By*sign(sum(By)));
plot(1e3*[0 f.edges], ideal, '--', 'Color', grey);
xlabel('Distance from core (mm)'); ylabel('Flux density (mT, peak)'); title('Field at half height, rated current');
legend('Field solver', 'Simple theory', 'Box', 'off'); ylim([0 1.35*max(ideal)]);
exportFigure(fig, root, '03_leakage_field.png');

%% 3. Price of energy
cost = [0.02 0.05 0.10 0.20 0.40];
fprintf('\n--- 3. Influence of the energy price ---\n%12s %12s %14s %14s %14s %12s\n', 'USD/kWh', 'Price', ...
    'No-load loss', 'Load loss', 'Flux density', 'Efficiency');
e = zeros(size(cost));
for k = 1:numel(cost)
    q = s;  q.energy = cost(k);
    [~, r] = optimiseDesign(q, 'lifetime');
    e(k) = 100*performance(q, r, 0.5, 1).eff;
    fprintf('%12.2f %8.0f USD %12.0f W %12.0f W %12.2f T %10.2f %%\n', cost(k), r.price, r.P0, r.Pk, r.B, e(k));
end
fig = newFigure('Performance', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; L = linspace(0.02, 1.2, 300);
plot(L, 100*performance(s, r2, L, 1).eff); plot(L, 100*performance(s, r1, L, 1).eff);
xlabel('Load / rating'); ylabel('Efficiency (%)'); title('Efficiency at unity power factor'); ylim([94 99.2]);
legend(fliplr(names), 'Location', 'southeast', 'Box', 'off');
nexttile; plot(cost, e, '-o', 'MarkerFaceColor', hue(1,:));
yline(98.95, '--', 'US minimum for 25 kVA (60 Hz)', 'Color', grey, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
xlabel('Energy price (USD/kWh)'); ylabel('Efficiency at half load (%)'); title('Best design for each energy price'); ylim([97.4 99.3]);
exportFigure(fig, root, '04_performance.png');

%% 4. Wrong assumptions
fprintf('\n--- 4. Extra lifetime cost if an assumption was wrong ---\n');
cases = {'energy', 0.15; 'cCu', 18; 'cFe', 6; 'lossFactor', 0.5};
for k = 1:4
    q = s;  q.(cases{k,1}) = cases{k,2};
    [~, best] = optimiseDesign(q, 'lifetime');
    kept = evaluateDesign(q, x2);
    fprintf('%-12s %5.2f instead of %5.2f: our design costs %.1f %% more than the best one\n', ...
        cases{k,1}, cases{k,2}, s.(cases{k,1}), 100*(kept.lifetime/best.lifetime - 1));
end
clear logCleaner
