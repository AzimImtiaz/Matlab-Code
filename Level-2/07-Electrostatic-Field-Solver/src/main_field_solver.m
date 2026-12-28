%MAIN_FIELD_SOLVER Level-2 Project 07: Laplace and Poisson problems in 2-D.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'field_solver_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
blues = interp1([0 1], [0.96 0.98 1; hue(1,:)*0.55], linspace(0, 1, 256));
fprintf('LEVEL-2 PROJECT 07: ELECTROSTATIC FIELD SOLVER\n');

%% 1. Grounded trough with a lid at 100 V
fprintf('\n--- 1. Square trough, lid at 100 V ---\n');
fprintf('%8s %14s %16s\n', 'Grid', 'V(0.5, 0.25)', 'Error (V)');
exact = troughSeries(0.5, 0.25, 1, 1, 100, 60);
n = [8 16 32 64 128 256];  e = zeros(size(n));
for k = 1:numel(n)
    g = trough(n(k));
    s = solvePotential(g);
    v = s.V(n(k)/4 + 1, n(k)/2 + 1);  e(k) = abs(v - exact);
    fprintf('%4d^2 %15.5f %16.2e\n', n(k), v, e(k));
end
fprintf('Series solution %.5f V; error falls %.2f times when h is halved\n', exact, e(end-1)/e(end));
g = trough(64);  s = solvePotential(g);
fig = newFigure('Trough', [1100 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile; contourf(g.X, g.Y, s.V, 0:10:100, 'LineColor', 'w'); colormap(ax, blues);
c = colorbar; c.Label.String = 'Potential (V)'; axis equal tight; grid off;
j = 4:8:60; quiver(g.Xc(j,j), g.Yc(j,j), s.Ex(j,j)./s.E(j,j), s.Ey(j,j)./s.E(j,j), 0.5, 'Color', hue(2,:));
xlabel('x (m)'); ylabel('y (m)'); title('Potential and field direction');
nexttile; plot(1./n, e, '-o', 'MarkerFaceColor', hue(1,:));
plot(1./n, e(1)*(n(1)./n).^2, '--', 'Color', grey); set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Grid step h (m)'); ylabel('Error at (0.5, 0.25) (V)'); title('Grid convergence');
legend('Solver', 'Slope h^2', 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '01_trough.png');

%% 2. Speed of iterative methods
N = 64;  g = trough(N);  tol = 1e-6;
best = 2/(1 + sin(pi/N));
om = [1 1.3 1.6 1.8 1.85 best 1.93 1.96];  sweeps = zeros(size(om));
for k = 1:numel(om)
    [~, change] = relaxPotential(g, om(k), tol, 20000);  sweeps(k) = numel(change);
end
fprintf('\n--- 2. Relaxation on a %d^2 grid, tolerance %.0e V ---\n', N, tol);
fprintf('Gauss-Seidel: %d sweeps. SOR with the optimum factor %.3f: %d sweeps\n', ...
    sweeps(1), best, sweeps(om == best));

%% 3. Coaxial cable
a = 1e-3;  b = 4e-3;  er = 2.3;  V0 = 1000;     % polyethylene, 1 kV
g = coaxialGrid(a, b, b/320, V0, er);  s = solvePotential(g);
Cnum = 4*sum(s.q(g.V == V0))/V0;  Cth = 2*pi*g.e0*er/log(b/a);
r = hypot(g.X, g.Y);  rc = hypot(g.Xc, g.Yc);
fprintf('\n--- 3. Coaxial cable, a = 1 mm, b = 4 mm, er = %.1f, %d V ---\n', er, V0);
fprintf('Capacitance %.2f pF/m, theory %.2f pF/m (%.2f %%)\n', 1e12*Cnum, 1e12*Cth, 100*(Cnum/Cth - 1));
Emax = V0/(a*log(b/a));
fprintf('Field at the inner conductor %.0f kV/m, %.1f times the field at the shield\n', Emax/1e3, b/a);
fprintf('For fixed b and V the field there is lowest at a = b/e = %.2f mm: %.0f kV/m\n', ...
    1e3*b/exp(1), V0*exp(1)/b/1e3);
fig = newFigure('Coaxial', [1100 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile; V = s.V; V(r > b*1.001) = NaN; contourf(1e3*g.X, 1e3*g.Y, V, 0:100:1000, 'LineColor', 'w');
colormap(ax, blues); c = colorbar; c.Label.String = 'Potential (V)'; axis equal tight; grid off;
xlabel('x (mm)'); ylabel('y (mm)'); title('Potential in one quarter of the cable');
nexttile; q = linspace(a, b, 200); plot(1e3*q, V0./(q*log(b/a))/1e3, 'LineWidth', 3);
j = 1; use = rc(j,:) > 1.03*a & rc(j,:) < 0.99*b; k = find(use); k = k(1:10:end);
plot(1e3*rc(j,k), s.E(j,k)/1e3, 'o', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:), 'MarkerSize', 5);
xlabel('Radius (mm)'); ylabel('Field (kV/m)'); title('Field along the x axis'); ylim([0 800]);
legend('V/(r ln(b/a))', 'Solver', 'Box', 'off');
exportFigure(fig, root, '02_coaxial_cable.png');

%% 4. Fringing field of a plate capacitor
w = 10e-3;  ratio = [10 5 2.5 1.25 0.625];
fprintf('\n--- 4. Plate capacitor, 10 mm wide, air ---\n');
fprintf('%8s %12s %16s %12s %10s\n', 'w/d', 'Grid (pF/m)', 'Moments (pF/m)', 'e0*w/d', 'Extra (%)');
C = zeros(size(ratio));  id = C;  M = C;
for k = 1:numel(ratio)
    d = w/ratio(k);
    g = plateCapacitorGrid(w, d, 1, 40e-3, min(d/8, 0.25e-3));
    C(k) = 4*solvePotential(g).W;  id(k) = g.e0*ratio(k);
    M(k) = stripCapacitance(w, d, 200);
    fprintf('%8.3g %12.2f %16.2f %12.2f %10.0f\n', ratio(k), 1e12*[C(k) M(k) id(k)], 100*(M(k)/id(k) - 1));
end
g = plateCapacitorGrid(w, 4e-3, 1, 8e-3, 0.125e-3);  s = solvePotential(g);
fig = newFigure('Plates', [1100 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile; contour([-fliplr(g.x(2:end)) g.x]*1e3, g.y*1e3, [fliplr(s.V(:,2:end)) s.V], ...
    -0.45:0.05:0.45, 'LineWidth', 1); colormap(ax, interp1([0 0.5 1], [hue(1,:); 0.75 0.75 0.75; hue(2,:)], linspace(0,1,256)));
clim([-0.5 0.5]); plot([-5 5], [2 2], 'k', [-5 5], [-2 -2], 'k', 'LineWidth', 3); axis equal tight; grid off;
c = colorbar; c.Label.String = 'Potential (V)'; xlabel('x (mm)'); ylabel('y (mm)'); title('Equipotentials, w/d = 2.5');
nexttile; q = logspace(log10(0.6), log10(12), 40);
plot(q, arrayfun(@(k) stripCapacitance(w, w/k, 200)/(8.854e-12*k), q));
plot(ratio, C./id, 'o', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:)); yline(1, ':', 'Color', grey); legend('Method of moments', 'Grid solver', 'Ideal formula', 'Box', 'off');
set(gca, 'XScale', 'log', 'XTick', fliplr(ratio)); xlabel('Plate width / gap'); ylabel('C / ideal C'); title('Effect of the fringing field'); ylim([0.8 4]); xlim([0.55 13]);
exportFigure(fig, root, '03_plate_capacitor.png');

%% 5. Space charge between two plates (Poisson's equation)
d = 1e-2;  V0 = 100;  rho = 2*8.854e-12*[0 1 4]*V0/d^2;
fprintf('\n--- 5. Uniform space charge between plates 10 mm apart, 100 V ---\n');
fig = newFigure('Space charge', [760 420]);
for k = 1:3
    g = makeGrid([0 1e-3], [0 d], 1e-4);
    g.fixed([1 end], :) = true;  g.V(end, :) = V0;  g.rho(:) = rho(k);
    s = solvePotential(g);
    y = g.y/d;  th = V0*y + rho(k)*d^2/(2*g.e0)*y.*(1 - y);
    plot(1e3*g.y, s.V(:, 1), 'Color', hue(k,:));  plot(1e3*g.y(1:10:end), th(1:10:end), 'ko', 'MarkerSize', 5, 'HandleVisibility', 'off');
    fprintf('rho = %5.1f uC/m^3: highest potential %.1f V, largest error %.1e V\n', ...
        1e6*rho(k), max(s.V(:)), max(abs(s.V(:,1).' - th)));
end
xlabel('Position (mm)'); ylabel('Potential (V)'); title('Space charge bends the potential');
legend([compose('%.1f \\muC/m^3', 1e6*rho(1:3))], 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '04_space_charge.png');
clear logCleaner

function g = trough(n)
g = makeGrid([0 1], [0 1], 1/n);
g.fixed([1 end], :) = true;  g.fixed(:, [1 end]) = true;
g.V(end, 2:end-1) = 100;
end
