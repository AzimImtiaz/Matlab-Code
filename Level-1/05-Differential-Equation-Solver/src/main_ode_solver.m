%MAIN_ODE_SOLVER Project 05: Euler, modified Euler and RK4 compared.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'ode_solver_results.txt');
c = portfolioColours();
solvers = {@eulerMethod, @modifiedEulerMethod, @rungeKutta4};
labels = {'Euler', 'Modified Euler', 'RK4'};
styles = {'o--', 's--', 'd--'};
fprintf('PROJECT 05: DIFFERENTIAL EQUATION SOLVER\n');

%% 1. First-order equation: y' + 2y = sin(t), y(0) = 1
f1 = @(t,y) -2*y + sin(t);
y1 = @(t) (2*sin(t) - cos(t))/5 + 6/5*exp(-2*t);
fprintf('\n--- 1. First order: y'' + 2y = sin(t), y(0) = 1, h = 0.4 ---\n');
fig = newFigure('First order', [1000 420]);
tf = linspace(0, 6, 601);
subplot(1,2,1); plot(tf, y1(tf), 'k-', 'DisplayName', 'Exact');
subplot(1,2,2); set(gca, 'YScale', 'log');
results = zeros(16, 4);
for k = 1:3
    [t, Y] = solvers{k}(f1, [0 6], 1, 0.4);
    results(:,1) = t; results(:,k+1) = Y;
    subplot(1,2,1); plot(t, Y, styles{k}, 'Color', c(k,:), 'MarkerSize', 5, 'LineWidth', 1.1, 'DisplayName', labels{k});
    subplot(1,2,2); semilogy(t(2:end), abs(Y(2:end) - y1(t(2:end))), styles{k}, 'Color', c(k,:), 'MarkerSize', 5, 'DisplayName', labels{k});
end
subplot(1,2,1); xlabel('t'); ylabel('y(t)'); title('First-order equation, h = 0.4'); legend('Location', 'northeast');
subplot(1,2,2); xlabel('t'); ylabel('Absolute error'); title('Error at each step (same colours)');
fprintf('%6s %12s %12s %12s %12s\n', 't', 'Exact', labels{:});
fprintf('%6.1f %12.6f %12.6f %12.6f %12.6f\n', [results(1:6,1), y1(results(1:6,1)), results(1:6,2:4)].');
exportFigure(fig, root, '01_first_order.png');

%% 2. Second-order equation: y'' + 2y' + 5y = 10, y(0) = y'(0) = 0
f2 = @(t,x) [x(2); 10 - 2*x(2) - 5*x(1)];
y2 = @(t) 2 - 2*exp(-t).*(cos(2*t) + 0.5*sin(2*t));
fprintf('\n--- 2. Second order: y'''' + 2y'' + 5y = 10 from rest, h = 0.2 ---\n');
fig = newFigure('Second order', [750 430]);
plot(tf, y2(tf), 'k-', 'DisplayName', 'Exact');
for k = 1:3
    [t, Y] = solvers{k}(f2, [0 6], [0;0], 0.2);
    plot(t, Y(:,1), styles{k}, 'Color', c(k,:), 'MarkerSize', 5, 'LineWidth', 1.1, 'DisplayName', labels{k});
    fprintf('%-15s maximum error = %.4e\n', labels{k}, max(abs(Y(:,1) - y2(t))));
end
xlabel('t'); ylabel('y(t)'); title('Second-order equation as two first-order equations, h = 0.2');
legend('Location', 'southeast');
exportFigure(fig, root, '02_second_order.png');

%% 3. Coupled system: x1' = -2x1 + x2, x2' = x1 - 2x2
A = [-2 1; 1 -2];
f3 = @(t,x) A*x;
exact3 = @(t) [exp(-t) + exp(-3*t), exp(-t) - exp(-3*t)];     % x(0) = [2; 0]
[t, Y] = rungeKutta4(f3, [0 5], [2;0], 0.1);
fprintf('\n--- 3. Coupled system, x(0) = [2 0], RK4 with h = 0.1 ---\n');
fprintf('Maximum error: %.3e\n', max(abs(Y - exact3(t)), [], 'all'));
fig = newFigure('System', [700 400]);
tt = linspace(0, 5, 400).'; e = exact3(tt);
plot(tt, e(:,1), 'Color', c(1,:), 'DisplayName', 'x_1 exact'); plot(tt, e(:,2), 'Color', c(2,:), 'DisplayName', 'x_2 exact');
plot(t(1:2:end), Y(1:2:end,1), 'o', 'Color', c(1,:), 'DisplayName', 'x_1 RK4');
plot(t(1:2:end), Y(1:2:end,2), 's', 'Color', c(2,:), 'DisplayName', 'x_2 RK4');
xlabel('t'); ylabel('State value'); legend;
title('Coupled system: x_1 feeds x_2, then both decay');
exportFigure(fig, root, '03_coupled_system.png');

%% 4. Order of accuracy
h = 0.4 ./ 2.^(0:5);
err = zeros(3, numel(h));
fprintf('\n--- 4. Maximum error for problem 1 against step size ---\n');
fprintf('%9s %14s %16s %14s\n', 'h', labels{:});
for j = 1:numel(h)
    for k = 1:3
        [t, Y] = solvers{k}(f1, [0 6], 1, h(j));
        err(k,j) = max(abs(Y - y1(t)));
    end
    fprintf('%9.5f %14.4e %16.4e %14.4e\n', h(j), err(:,j));
end
fprintf('Observed order: %.3f, %.3f, %.3f (theory 1, 2, 4)\n', log2(err(:,end-1)./err(:,end)));
fig = newFigure('Order', [700 430]);
for k = 1:3
    loglog(h, err(k,:), [styles{k}(1) '-'], 'Color', c(k,:), 'MarkerFaceColor', c(k,:), 'DisplayName', labels{k});
    text(h(end)*0.93, err(k,end), sprintf('order %d', 2^(k-1)), 'HorizontalAlignment', 'right');
end
set(gca, 'XScale', 'log', 'YScale', 'log'); xlim([0.006 0.6]);
xlabel('Step size h'); ylabel('Maximum error'); title('Halving h divides the error by 2, 4 or 16'); legend('Location', 'southeast');
exportFigure(fig, root, '04_order_of_accuracy.png');

%% 5. Stability: y' = -10y, y(0) = 1
f5 = @(t,y) -10*y;
limitRk4 = fzero(@(z) amplificationFactor('rk4', -z) - 1, [2 3]);
fprintf('\n--- 5. Stability of y'' = -10y ---\n');
fprintf('Largest stable step: Euler 0.2000, modified Euler 0.2000, RK4 %.4f\n', limitRk4/10);
fprintf('%8s %14s %16s %14s   (value at t = 3, exact %.1e)\n', 'h', labels{:}, exp(-30));
for hs = [0.05 0.15 0.25 0.3]
    final = zeros(1,3);
    for k = 1:3
        [~, Y] = solvers{k}(f5, [0 3], 1, hs);
        final(k) = Y(end);
    end
    fprintf('%8.2f %14.3e %16.3e %14.3e\n', hs, final);
end
fig = newFigure('Stability', [1050 420]);
subplot(1,2,1); plot(tf(tf<=1.5), exp(-10*tf(tf<=1.5)), 'k-', 'DisplayName', 'Exact');
hs = [0.05 0.15 0.25];
for k = 1:3
    [t, Y] = eulerMethod(f5, [0 1.5], 1, hs(k));
    plot(t, Y, styles{k}, 'Color', c(k,:), 'MarkerSize', 5, 'LineWidth', 1.1, 'DisplayName', sprintf('Euler, h = %.2f', hs(k)));
end
ylim([-8 12]); xlabel('t'); ylabel('y(t)'); title('Euler: smooth, oscillating, then unstable'); legend('Location', 'northwest');
subplot(1,2,2); [X, Yi] = meshgrid(linspace(-3.5, 1.5, 400), linspace(-3.5, 3.5, 400));
methods = {'euler', 'modifiedEuler', 'rk4'};
for k = 1:3
    contour(X, Yi, abs(amplificationFactor(methods{k}, X + 1j*Yi)), [1 1], 'LineColor', c(k,:), 'LineWidth', 1.8, 'DisplayName', labels{k});
end
axis equal; xlim([-3.5 1.5]); xlabel('Re(\lambdah)'); ylabel('Im(\lambdah)');
title('Stable inside each curve'); legend('Location', 'eastoutside');
exportFigure(fig, root, '05_stability.png');
clear logCleaner
