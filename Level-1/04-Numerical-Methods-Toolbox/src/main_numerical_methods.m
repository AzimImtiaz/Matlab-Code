%MAIN_NUMERICAL_METHODS Project 04: numerical methods on EEE problems.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'numerical_methods_results.txt');
c = portfolioColours();
fprintf('PROJECT 04: NUMERICAL METHODS ENGINEERING TOOLBOX\n');

%% 1. Root finding: diode operating point
Vs = 5; R = 1e3; Is = 1e-12; Vt = 0.02585;
f  = @(v) (Vs - v)/R - Is*(exp(v/Vt) - 1);      % KCL at the diode (A)
df = @(v) -1/R - Is/Vt*exp(v/Vt);
a = 0.5; b = 0.65; tol = 1e-12;
reference = fzero(f, [a b], optimset('TolX', 1e-16));
[rB, hB] = bisectionMethod(f, a, b, tol);
[rF, hF] = falsePositionMethod(f, a, b, tol);
[rN, hN] = newtonRaphson(f, df, b, tol);
fprintf('\n--- 1. Diode voltage: 5 V source, 1 kohm, Is = 1 pA, Vt = 25.85 mV ---\n');
fprintf('Newton-Raphson iterations from v = 0.65 V:\n'); disp(hN);
fprintf('Bisection, first five iterations:\n'); disp(hB(1:5,:));
fprintf('False position, first five iterations:\n'); disp(hF(1:5,:));
fprintf('%-16s %6s %18s %14s %14s\n', 'Method', 'Iter', 'Root (V)', 'Abs error (V)', 'Rel error');
report = @(name, h, r) fprintf('%-16s %6d %18.12f %14.2e %14.2e\n', name, height(h), r, ...
    abs(r - reference), abs(r - reference)/abs(reference));
report('Bisection', hB, rB); report('False position', hF, rF); report('Newton-Raphson', hN, rN);
fprintf('Reference (fzero): %.12f V, diode current %.6f mA\n', reference, 1e3*(Vs - reference)/R);

%% 2. Linear systems: a three-node resistive circuit
G = [1/10+1/20+1/20, -1/20, 0; -1/20, 1/20+1/40+1/10, -1/10; 0, -1/10, 1/10+1/20];
J = [2; 0; 1];
xG = gaussElimination(G, J);
[Lo, Up, Pm] = luDecomposition(G);
xL = luSolve(Lo, Up, Pm, J);
[xS, hS] = gaussSeidel(G, J, [0;0;0], 1e-10);
xRef = G \ J;
fprintf('\n--- 2. Nodal equations G*v = i ---\n'); disp(G);
fprintf('L =\n'); disp(Lo); fprintf('U =\n'); disp(Up);
fprintf('%-20s %12s %12s %12s %14s\n', 'Method', 'V1', 'V2', 'V3', 'Max error (V)');
show = @(name, x) fprintf('%-20s %12.6f %12.6f %12.6f %14.2e\n', name, x, max(abs(x - xRef)));
show('Gaussian elimination', xG); show('LU decomposition', xL);
show(sprintf('Gauss-Seidel (%d it)', size(hS,1)), xS);
fprintf('Largest KCL residual after elimination: %.2e A\n', max(abs(G*xG - J)));
fprintf('Gauss-Seidel, first five iterations [k V1 V2 V3 change]:\n');
fprintf('%4d %11.6f %11.6f %11.6f %11.2e\n', hS(1:5,:).');

fig = newFigure('Convergence', [1050 420]);
subplot(1,2,1);
semilogy(hB.Iteration, max(abs(hB.Estimate - reference), 1e-17), 'o-', 'MarkerSize', 4);
semilogy(hF.Iteration, max(abs(hF.Estimate - reference), 1e-17), 's-', 'MarkerSize', 4);
semilogy(hN.Iteration, max(abs(hN.Estimate - reference), 1e-17), 'd-', 'MarkerSize', 6);
set(gca, 'YScale', 'log'); ylim([1e-17 1]);
xlabel('Iteration'); ylabel('Absolute error (V)'); title('Root finding: diode voltage');
legend('Bisection', 'False position', 'Newton-Raphson', 'Location', 'northeast');
subplot(1,2,2);
semilogy(hS(:,1), max(abs(hS(:,2:4) - xRef.'), [], 2), 'o-', 'MarkerSize', 4);
set(gca, 'YScale', 'log');
xlabel('Iteration'); ylabel('Maximum error (V)'); title('Gauss-Seidel: three-node circuit');
exportFigure(fig, root, '01_convergence.png');

%% 3. Integration: energy lost in a charging RC circuit
Vc = 10; Rc = 1e3; Cc = 1e-6; Tend = 3e-3;
power = @(t) Vc^2/Rc * exp(-2*t/(Rc*Cc));
exact = 0.5*Cc*Vc^2 * (1 - exp(-2*Tend/(Rc*Cc)));
n = [4 8 16 32 64 128 256];
eT = zeros(size(n)); eS = eT;
fprintf('\n--- 3. Resistor energy over 3 ms (exact %.8f uJ) ---\n', 1e6*exact);
fprintf('%6s %16s %12s %16s %12s\n', 'n', 'Trapezoid (uJ)', 'Rel error', 'Simpson (uJ)', 'Rel error');
for k = 1:numel(n)
    T = trapezoidalRule(power, 0, Tend, n(k));
    S = simpsonOneThird(power, 0, Tend, n(k));
    eT(k) = abs(T - exact)/exact; eS(k) = abs(S - exact)/exact;
    fprintf('%6d %16.8f %12.3e %16.8f %12.3e\n', n(k), 1e6*T, eT(k), 1e6*S, eS(k));
end
fprintf('Observed order: trapezoid %.3f (theory 2), Simpson %.3f (theory 4)\n', ...
    log2(eT(end-1)/eT(end)), log2(eS(end-1)/eS(end)));
fig = newFigure('Integration', [700 430]);
loglog(n, eT, 'o-', n, eS, 's-');
loglog(n, eT(end)*(n(end)./n).^2, 'k--', n, eS(end)*(n(end)./n).^4, 'k:');
set(gca, 'XScale', 'log', 'YScale', 'log', 'XTick', n); xlim([3.5 300]);
xlabel('Number of intervals n'); ylabel('Relative error'); title('Integration error against number of intervals');
legend('Trapezoidal', 'Simpson 1/3', 'Slope -2', 'Slope -4', 'Location', 'southwest');
exportFigure(fig, root, '02_integration_error.png');

%% 4. Curve fitting and interpolation
V = [1 2 3 4 5 6]; Im = [2.1 3.9 6.2 7.8 10.1 11.9];     % illustrative readings (mA)
[m, k0, R2] = fitLine(V, Im);
fprintf('\n--- 4. Curve fitting and interpolation ---\n');
fprintf('Line fit: I = %.6f*V + %.6f mA, R^2 = %.6f, so R = %.3f ohm\n', m, k0, R2, 1e3/m);
xk = [0 0.5 1 1.5 2]; g = @(t) 1 - exp(-t);
xq = linspace(0, 2, 401); yq = lagrangeInterpolation(xk, g(xk), xq);
fprintf('Lagrange, 5 points on 1 - exp(-t): value at 0.75 = %.6f (exact %.6f), maximum error %.3e\n', ...
    lagrangeInterpolation(xk, g(xk), 0.75), g(0.75), max(abs(yq - g(xq))));
fig = newFigure('Fit and interpolation', [1000 400]);
subplot(1,2,1); plot([0.5 6.5], m*[0.5 6.5] + k0);
plot(V, Im, 'o', 'Color', c(2,:), 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
xlabel('Voltage (V)'); ylabel('Current (mA)'); title('Least-squares line: misses points, shows trend');
legend('Fitted line', 'Illustrative readings', 'Location', 'northwest');
subplot(1,2,2); plot(xq, yq); plot(xk, g(xk), 'o', 'Color', c(2,:), 'MarkerFaceColor', c(2,:), 'MarkerSize', 8);
xlabel('Time / \tau'); ylabel('Normalised voltage'); title('Interpolation: passes through every point');
legend('Lagrange polynomial', 'Known points', 'Location', 'southeast');
exportFigure(fig, root, '03_fit_and_interpolation.png');
clear logCleaner
