%MAIN_DATA_ANALYSIS Project 10: regression, interpolation and model accuracy.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'), ...
    fullfile(root, '..', '04-Numerical-Methods-Toolbox', 'src'));
logCleaner = startLog(root, 'data_analysis_results.txt');
c = portfolioColours();
fprintf('PROJECT 10: ENGINEERING DATA ANALYSIS AND CURVE FITTING\n');
fprintf('All data are SYNTHETIC: a known law plus random noise (seed 42).\n');
d = makeDatasets(42);
writetable(table(d.resistor.V, d.resistor.I, 'VariableNames', {'Voltage_V','Current_A'}), fullfile(root, 'results', 'synthetic_resistor_data.csv'));
writetable(table(d.wire.T, d.wire.R, 'VariableNames', {'Temperature_degC','Resistance_ohm'}), fullfile(root, 'results', 'synthetic_wire_data.csv'));

%% 1. Linear regression
V = d.resistor.V; I = d.resistor.I;
line = fitPolynomial(V, I, 1); k = rawCoefficients(line); m = fitMetrics(I, evaluatePolynomial(line, V));
fprintf('\n--- 1. Linear regression: resistor V-I data ---\n');
fprintf('I = %.6e + %.6e*V (A)\n', k);
fprintf('Estimated R = %.3f ohm, true R = 100 ohm, error %.3f %%\n', 1/k(2), 100*abs(1/k(2) - 100)/100);
fprintf('RMSE = %.4f mA, R^2 = %.6f (noise added: 0.8 mA RMS)\n', 1e3*m.rmse, m.R2);
fig = newFigure('Linear', [1000 400]);
subplot(1,2,1); plot(V, 1e3*evaluatePolynomial(line, V)); plot(V, 1e3*I, 'o', 'Color', c(2,:), 'MarkerFaceColor', c(2,:), 'MarkerSize', 5);
xlabel('Voltage (V)'); ylabel('Current (mA)'); title('Resistor: linear regression'); legend('Fitted line', 'Synthetic data', 'Location', 'northwest');
subplot(1,2,2); stem(V, 1e3*(I - evaluatePolynomial(line, V)), 'filled', 'Color', c(1,:), 'MarkerSize', 5);
xlabel('Voltage (V)'); ylabel('Residual (mA)'); title('Residuals scatter without a pattern');
exportFigure(fig, root, '01_linear_regression.png');

%% 2. Polynomial regression and choice of degree
T = d.wire.T; R = d.wire.R;
isTest = mod((1:numel(T)).', 3) == 0;                  % every third point is held out
fprintf('\n--- 2. Polynomial regression: wire resistance against temperature ---\n');
fprintf('%7s %14s %14s %12s %16s\n', 'Degree', 'Train RMSE', 'Test RMSE', 'Train R^2', 'RMSE to truth');
trainE = zeros(1,8); testE = trainE;
for degree = 1:8
    model = fitPolynomial(T(~isTest), R(~isTest), degree);
    a = fitMetrics(R(~isTest), evaluatePolynomial(model, T(~isTest)));
    b = fitMetrics(R(isTest), evaluatePolynomial(model, T(isTest)));
    e = fitMetrics(d.wire.truth(T), evaluatePolynomial(model, T));
    trainE(degree) = a.rmse; testE(degree) = b.rmse;
    fprintf('%7d %14.5f %14.5f %12.6f %16.5f\n', degree, a.rmse, b.rmse, a.R2, e.rmse);
end
quad = fitPolynomial(T, R, 2); k = rawCoefficients(quad); m = fitMetrics(R, evaluatePolynomial(quad, T));
fprintf('Quadratic, all data: R = %.5f + %.5e*T + %.5e*T^2 ohm\n', k);
fprintf('True law:            R = 10.00000 + 4.00000e-02*T + 6.00000e-05*T^2 ohm\n');
fprintf('RMSE = %.5f ohm, R^2 = %.6f\n', m.rmse, m.R2);
raw = T.^(0:2); z = ((T - quad.centre)/quad.scale).^(0:2);
fprintf('Condition number of X''X: %.2e raw, %.2e after scaling\n', cond(raw.'*raw), cond(z.'*z));
one = fitPolynomial(T, R, 1);
fig = newFigure('Polynomial', [1100 400]);
subplot(1,3,1); plot(T, evaluatePolynomial(one, T), T, evaluatePolynomial(quad, T)); plot(T, R, 'o', 'Color', c(3,:), 'MarkerSize', 5);
xlabel('Temperature (\circC)'); ylabel('Resistance (\Omega)'); title('Wire resistance'); legend('Degree 1', 'Degree 2', 'Synthetic data', 'Location', 'northwest');
subplot(1,3,2); plot(T, R - evaluatePolynomial(one, T), 'o-', T, R - evaluatePolynomial(quad, T), 's-', 'LineWidth', 1, 'MarkerSize', 4);
xlabel('Temperature (\circC)'); ylabel('Residual (\Omega)'); title('Curved residuals: poor model'); legend('Degree 1', 'Degree 2', 'Location', 'north');
subplot(1,3,3); semilogy(1:8, trainE, 'o-', 1:8, testE, 's-'); set(gca, 'YScale', 'log', 'XTick', 1:8, 'YTick', [0.05 0.1 0.2 0.4]); ylim([0.03 0.6]);
xlabel('Polynomial degree'); ylabel('RMSE (\Omega)'); title('Little gain after degree 2'); legend('Training points', 'Held-out points');
exportFigure(fig, root, '02_polynomial_regression.png');

%% 3. Interpolation: Lagrange and Newton
xk = [0 1 2 3 4]; g = @(x) 5*(1 - exp(-x/2));
xq = linspace(0, 4, 401);
yL = lagrangeInterpolation(xk, g(xk), xq); [yN, dd] = newtonInterpolation(xk, g(xk), xq);
fprintf('\n--- 3. Interpolating v(t) = 5(1 - exp(-t/2)) from 5 points ---\n');
fprintf('Divided differences: %s\n', mat2str(dd, 6));
fprintf('v(2.5): Lagrange %.8f, Newton %.8f, exact %.8f\n', lagrangeInterpolation(xk, g(xk), 2.5), newtonInterpolation(xk, g(xk), 2.5), g(2.5));
fprintf('Largest Lagrange-Newton difference: %.2e\n', max(abs(yL - yN)));
fprintf('Largest interpolation error on 0..4: %.4e V\n', max(abs(yN - g(xq))));
fprintf('Extrapolated v(8) = %.4f V, exact %.4f V\n', newtonInterpolation(xk, g(xk), 8), g(8));

%% 4. When interpolation fails: Runge's example
runge = @(x) 1./(1 + 25*x.^2); xf = linspace(-1, 1, 1001);
fprintf('\n--- 4. Runge''s function 1/(1 + 25x^2), equally spaced points ---\n');
fig = newFigure('Interpolation', [1000 420]);
subplot(1,2,1); xe = linspace(0, 8, 401); plot(xe, g(xe), 'Color', c(1,:)); plot(xe, newtonInterpolation(xk, g(xk), xe), 'Color', c(2,:));
plot(xk, g(xk), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5); xline(4, 'k:'); ylim([0 8]);
xlabel('Time (s)'); ylabel('Voltage (V)'); title('Good inside the data, poor outside'); legend('True curve', 'Interpolating polynomial', 'Known points', 'Location', 'southeast');
subplot(1,2,2); plot(xf, runge(xf), 'k-', 'DisplayName', 'True function');
j = 0;
for n = [5 9 13]
    j = j + 1; xn = linspace(-1, 1, n); y = newtonInterpolation(xn, runge(xn), xf);
    fprintf('%2d points: largest error %.4f\n', n, max(abs(y - runge(xf))));
    plot(xf, y, 'Color', c(j,:), 'DisplayName', sprintf('%d points', n));
end
ylim([-1.5 1.5]); xlabel('x'); ylabel('y'); title('More points can make it worse'); legend('Location', 'south');
exportFigure(fig, root, '03_interpolation.png');
clear logCleaner
