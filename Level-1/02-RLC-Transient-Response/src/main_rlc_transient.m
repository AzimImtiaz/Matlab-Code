%MAIN_RLC_TRANSIENT Project 02: first- and second-order transient responses.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'rlc_transient_results.txt');
c = portfolioColours();
fprintf('PROJECT 02: RLC CIRCUIT TRANSIENT RESPONSE SIMULATOR\n');

%% 1. RC charging and discharging
R = 1e3; C = 1e-6; Vs = 10; tau = R*C;
t = linspace(0, 5*tau, 501);
[vCh, iCh] = rcResponse(R, C, Vs, 0, t);
[vDis, iDis] = rcResponse(R, C, 0, Vs, t);
fprintf('\n--- 1. RC circuit: R = 1 kohm, C = 1 uF, Vs = 10 V ---\n');
fprintf('Time constant: %.4f ms\n', 1e3*tau);
fprintf('%8s %14s %17s\n', 't/tau', 'Charging (V)', 'Discharging (V)');
for k = 0:5
    fprintf('%8d %14.4f %17.4f\n', k, rcResponse(R,C,Vs,0,k*tau), rcResponse(R,C,0,Vs,k*tau));
end
fig = newFigure('RC', [950 380]);
subplot(1,2,1); plot(1e3*t, vCh, 1e3*t, vDis);
xline(1e3*tau, 'k:', '\tau', 'LabelOrientation', 'horizontal');
xlabel('Time (ms)'); ylabel('Capacitor voltage (V)'); title('RC circuit: voltage');
legend('Charging', 'Discharging', 'Location', 'east');
subplot(1,2,2); plot(1e3*t, 1e3*iCh, 1e3*t, 1e3*iDis);
xlabel('Time (ms)'); ylabel('Current (mA)'); title('RC circuit: current');
legend('Charging', 'Discharging', 'Location', 'northeast');
exportFigure(fig, root, '01_rc_response.png');

%% 2. RL transient
R = 100; L = 0.1; tau = L/R;
t = linspace(0, 5*tau, 501);
[iOn, vOn] = rlResponse(R, L, Vs, 0, t);
[iOff, vOff] = rlResponse(R, L, 0, Vs/R, t);
fprintf('\n--- 2. RL circuit: R = 100 ohm, L = 0.1 H, Vs = 10 V ---\n');
fprintf('Time constant: %.4f ms, final current: %.4f A\n', 1e3*tau, Vs/R);
fprintf('Current after one time constant: %.4f mA\n', 1e3*rlResponse(R, L, Vs, 0, tau));
fig = newFigure('RL', [950 380]);
subplot(1,2,1); plot(1e3*t, 1e3*iOn, 1e3*t, 1e3*iOff);
xline(1e3*tau, 'k:', '\tau', 'LabelOrientation', 'horizontal');
xlabel('Time (ms)'); ylabel('Inductor current (mA)'); title('RL circuit: current');
legend('Energising', 'De-energising', 'Location', 'east');
subplot(1,2,2); plot(1e3*t, vOn, 1e3*t, vOff);
xlabel('Time (ms)'); ylabel('Inductor voltage (V)'); title('RL circuit: voltage');
legend('Energising', 'De-energising', 'Location', 'northeast');
exportFigure(fig, root, '02_rl_response.png');

%% 3. Series RLC: step and natural response, analytical against RK4
L = 10e-3; C = 1e-6; Vs = 10;
Rset = [40 200 500];
t = linspace(0, 2e-3, 2001);
fprintf('\n--- 3. Series RLC: L = 10 mH, C = 1 uF, critical R = 2*sqrt(L/C) = %.1f ohm ---\n', 2*sqrt(L/C));
fprintf('%6s %10s %10s %8s %-19s %14s %14s\n', 'R', 'omega0', 'alpha', 'zeta', 'Type', 'Overshoot (%)', 'RK4 error (V)');
vStep = zeros(3, numel(t)); iStep = vStep; vNat = vStep; names = cell(1,3);
for k = 1:3
    R = Rset(k);
    [vStep(k,:), iStep(k,:), p] = seriesRlcResponse(R, L, C, Vs, 0, 0, t);
    vNat(k,:) = seriesRlcResponse(R, L, C, 0, Vs, 0, t);
    x = rk4Solve(@(~,x) [x(2)/C; (Vs - R*x(2) - x(1))/L], t, [0; 0]);
    overshoot = 100*max(0, max(vStep(k,:)) - Vs)/Vs;
    fprintf('%6.0f %10.1f %10.1f %8.3f %-19s %14.3f %14.2e\n', R, p.omega0, p.alpha, ...
        p.zeta, p.type, overshoot, max(abs(x(:,1).' - vStep(k,:))));
    names{k} = sprintf('R = %d \\Omega, \\zeta = %.1f (%s)', R, p.zeta, p.type);
end
fprintf('Theoretical overshoot for zeta = 0.2: %.3f %%\n', 100*exp(-pi*0.2/sqrt(1-0.2^2)));
fig = newFigure('Series RLC step', [1000 420]);
subplot(1,2,1); plot(1e3*t, vStep); yline(Vs, 'k:', 'HandleVisibility', 'off');
xlabel('Time (ms)'); ylabel('Capacitor voltage (V)'); title('Series RLC step response: voltage');
legend(names, 'Location', 'southeast');
subplot(1,2,2); plot(1e3*t, 1e3*iStep);
xlabel('Time (ms)'); ylabel('Current (mA)'); title('Series RLC step response: current');
exportFigure(fig, root, '03_series_rlc_step.png');
fig = newFigure('Series RLC natural', [750 420]);
plot(1e3*t, vNat); yline(0, 'k:', 'HandleVisibility', 'off');
xlabel('Time (ms)'); ylabel('Capacitor voltage (V)');
title('Series RLC natural response from v_C(0) = 10 V'); legend(names, 'Location', 'northeast');
exportFigure(fig, root, '04_series_rlc_natural.png');

%% 4. Parallel RLC
Is = 0.1; Rset = [250 50 20];
fprintf('\n--- 4. Parallel RLC: L = 10 mH, C = 1 uF, critical R = sqrt(L/C)/2 = %.1f ohm ---\n', sqrt(L/C)/2);
iPar = zeros(3, numel(t)); vPar = iPar;
for k = 1:3
    R = Rset(k);
    [iPar(k,:), vPar(k,:), p] = parallelRlcResponse(R, L, C, Is, 0, 0, t);
    x = rk4Solve(@(~,x) [x(2)/L; (Is - x(2)/R - x(1))/C], t, [0; 0]);
    fprintf('R = %3.0f ohm: zeta = %.3f (%s), RK4 error %.2e A\n', R, p.zeta, p.type, ...
        max(abs(x(:,1).' - iPar(k,:))));
    names{k} = sprintf('R = %d \\Omega, \\zeta = %.1f', R, p.zeta);
end
fig = newFigure('Parallel RLC', [1000 400]);
subplot(1,2,1); plot(1e3*t, 1e3*iPar); yline(1e3*Is, 'k:', 'HandleVisibility', 'off');
xlabel('Time (ms)'); ylabel('Inductor current (mA)'); title('Parallel RLC step response: current');
legend(names, 'Location', 'southeast');
subplot(1,2,2); plot(1e3*t, vPar);
xlabel('Time (ms)'); ylabel('Node voltage (V)'); title('Parallel RLC step response: voltage');
exportFigure(fig, root, '05_parallel_rlc_step.png');

%% 5. RK4 error against step size
fprintf('\n--- 5. RK4 convergence, R = 40 ohm, final time 1 ms ---\n');
R = 40; steps = [50 100 200 400 800]; err = zeros(size(steps));
for k = 1:numel(steps)
    tk = linspace(0, 1e-3, steps(k) + 1);
    x = rk4Solve(@(~,x) [x(2)/C; (Vs - R*x(2) - x(1))/L], tk, [0; 0]);
    err(k) = max(abs(x(:,1).' - seriesRlcResponse(R, L, C, Vs, 0, 0, tk)));
    fprintf('h = %7.3f us: maximum error = %.3e V\n', 1e3/steps(k), err(k));
end
h = 1e-3 ./ steps;
fprintf('Observed order between the two smallest steps: %.3f (theory 4)\n', log2(err(end-1)/err(end)));

%% 6. Simulink cross-check
hasSimulink = license('test', 'Simulink') && ~isempty(ver('simulink'));
fprintf('\n--- 6. Simulink cross-check, R = 40 ohm ---\n');
fig = newFigure('Checks', [1000 400]);
subplot(1,2,1); loglog(1e6*h, err, 'o-', 'MarkerFaceColor', c(1,:));
loglog(1e6*h, err(end)*(h/h(end)).^4, 'k--');
set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Step size (\mus)'); ylabel('Maximum error (V)'); title('RK4 error falls as h^4');
legend('Measured', 'Slope 4', 'Location', 'northwest');
subplot(1,2,2);
if hasSimulink
    ts = linspace(0, 2e-3, 401);
    vSim = simulateRlcModel(R, L, C, Vs, 0, 0, ts);
    vExact = seriesRlcResponse(R, L, C, Vs, 0, 0, ts);
    fprintf('Maximum difference between Simulink and exact solution: %.2e V\n', max(abs(vSim - vExact)));
    plot(1e3*ts, vExact); plot(1e3*ts(1:10:end), vSim(1:10:end), 'o', 'MarkerSize', 5);
    xlabel('Time (ms)'); ylabel('Capacitor voltage (V)'); title('Simulink model against exact solution');
    legend('Exact', 'Simulink (every 10th point)', 'Location', 'southeast');
else
    fprintf('Simulink is not available, so this check was skipped.\n');
    axis off; text(0.1, 0.5, 'Simulink not available');
end
exportFigure(fig, root, '06_numerical_checks.png');
if hasSimulink
    load_system(fullfile(root, 'src', 'rlc_series_model.slx'));
    print('-srlc_series_model', '-dpng', '-r130', fullfile(root, 'figures', '07_simulink_model.png'));
    close_system('rlc_series_model', 0);
    fprintf('Saved figure: figures/07_simulink_model.png\n');
end
clear logCleaner
