%MAIN_TRANSMISSION_DISTRIBUTION Level-3 Project 09: lines, networks, mechanics.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'transmission_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];
fprintf('LEVEL-3 PROJECT 09: TRANSMISSION AND DISTRIBUTION ANALYZER\n');

%% 1. Line parameters
fprintf('\n--- 1. Parameters of a 230 kV, 50 Hz line, %s, 8 m horizontal spacing, 50 degC ---\n', conductorData().name);
c = conductorData();  xy = [0 15; 8 15; 16 15];
fprintf('%-9s %10s %10s %10s %10s %10s %10s\n', 'Bundle', 'R ohm/km', 'L mH/km', 'C nF/km', 'X ohm/km', 'Zc ohm', 'SIL MW');
for n = 1:4
    q = lineParameters(c, xy, 50, 'bundle', n);  Z0 = sqrt(q.L/q.C);
    fprintf('%-9d %10.4f %10.4f %10.3f %10.4f %10.1f %10.1f\n', n, 1e3*q.R, 1e6*q.L, 1e12*q.C, 2*pi*50*q.L*1e3, Z0, 230^2/Z0);
end
p = lineParameters(c, xy, 50);  e = lineParameters(c, xy, 50, 'earth', true);
fprintf('Skin effect raises R by %.2f %%. The earth raises C by %.2f %%.\n', 100*(p.skin - 1), 100*(e.C/p.C - 1));
fprintf('Corona starts at %.0f kV (fair weather, surface factor 0.85)\n', coronaVoltage(c, p)/1e3);
fig = newFigure('Line parameters', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  d = 3:0.25:15;  par = zeros(3, numel(d), 2);
for b = 1:2, for k = 1:numel(d) %#ok<ALIGN>
    q = lineParameters(c, [0 15; d(k) 15; 2*d(k) 15], 50, 'bundle', b);  par(:,k,b) = [1e6*q.L; 1e12*q.C; sqrt(q.L/q.C)];
end, end
names = {'Inductance (mH/km)', 'Capacitance (nF/km)', 'Surge impedance (\Omega)'};
for m = 1:3
    nexttile;  plot(d, par(m,:,1), 'Color', hue(1,:), 'DisplayName', 'single conductor');  plot(d, par(m,:,2), 'Color', hue(2,:), 'DisplayName', 'bundle of 2');
    xlabel('Phase spacing (m)');  ylabel(names{m});  title(extractBefore(names{m}, ' ('));
    if m == 2, legend('Location', 'northeast'); end
end
  exportFigure(fig, root, '01_line_parameters.png');

%% 2. Short, medium and long line models
fprintf('\n--- 2. Line models: sending voltage for 230 kV, 120 MW, pf 0.9 lagging ---\n');
fprintf('%8s %12s %12s %12s %12s\n', 'km', 'short kV', 'pi kV', 'T kV', 'long kV');
km = 10:10:600;  models = {'short', 'pi', 't', 'long'};  Vs = zeros(4, numel(km));
for k = 1:numel(km), for m = 1:4, Vs(m,k) = sendingEnd(lineMatrix(p.z, p.y, 1e3*km(k), models{m}), 230e3, 120e6, 0.9).Vs/1e3; end, end
for x = [50 100 250 400 600], fprintf('%8d %12.2f %12.2f %12.2f %12.2f\n', x, Vs(:, km == x)); end
dev = 100*abs(Vs(1:3,:)./Vs(4,:) - 1);
fprintf('Error above 1 %%: short model from %d km', km(find(dev(1,:) > 1, 1)));  z = find(dev(2,:) > 1, 1);
if isempty(z), fprintf(', pi model never up to 600 km\n'); else, fprintf(', pi model from %d km\n', km(z)); end
len = 250e3;  M = lineMatrix(p.z, p.y, len);
fprintf('250 km: A = %.4f at %.2f deg, B = %.2f ohm at %.2f deg, AD - BC = %.10f\n', abs(M(1,1)), rad2deg(angle(M(1,1))), abs(M(1,2)), rad2deg(angle(M(1,2))), real(det(M)));
fprintf('%-18s %10s %12s %12s %10s\n', '120 MW at', 'Vs kV', 'regulation', 'efficiency', 'loss MW');
for pf = [0.8 0.9 1 -0.9]
    r = sendingEnd(M, 230e3, 120e6, pf);  word = {'leading', 'lagging'};
    fprintf('pf %.1f %-11s %10.2f %10.2f %% %10.2f %% %10.2f\n', abs(pf), word{1 + (pf > 0)}, r.Vs/1e3, r.regulation, r.efficiency, r.loss/1e6);
end
Popt = (10:5:400)*1e6;  eta = arrayfun(@(P) sendingEnd(M, 230e3, P, 0.9).efficiency, Popt);  [best, k] = max(eta);
fprintf('Best efficiency %.2f %% at %.0f MW\n', best, Popt(k)/1e6);
fig = newFigure('Line models', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  for m = 1:3, plot(km, max(dev(m,:), 1e-4), 'Color', hue(m,:), 'DisplayName', ['model: ' models{m}]); end
yline(1, ':', 'Color', grey, 'HandleVisibility', 'off');  set(gca, 'YScale', 'log');  ylim([1e-4 100]);
xlabel('Line length (km)');  ylabel('Error of V_s (%)');  title('Models against the long line');  legend('Location', 'southeast');
nexttile;  pfs = [0.8 0.9 1 -0.9];  lab = {'0.8 lagging', '0.9 lagging', 'unity', '0.9 leading'};  P = (0:5:250)*1e6;
for m = 1:4, plot(P/1e6, arrayfun(@(P) sendingEnd(M, 230e3, P, pfs(m)).regulation, P), 'Color', hue(m,:), 'DisplayName', lab{m}); end
xlabel('Load (MW)');  ylabel('Regulation (%)');  title('Voltage regulation, 250 km');  legend('Location', 'northwest');
nexttile;  plot(Popt/1e6, eta, 'Color', hue(1,:));  xlabel('Load (MW)');  ylabel('Efficiency (%)');  title('Efficiency, pf 0.9 lagging');
exportFigure(fig, root, '02_line_models.png');

%% 3. Ferranti effect, voltage profile and transfer limit
fprintf('\n--- 3. Ferranti effect ---\n');
Z0 = sqrt(p.L/p.C);  sil = 230e3^2/Z0;
fprintf('Natural load (SIL) %.1f MW, wavelength %.0f km\n', sil/1e6, 2*pi/imag(p.gamma)/1e3);
for x = [100 250 400 600]
    A = lineMatrix(p.z, p.y, 1e3*x);  fprintf('%4d km open line: receiving voltage %.2f %% above the sending voltage, charging %.1f Mvar\n', x, 100*(1/abs(A(1,1)) - 1), 230e3^2*imag(A(2,1)/A(1,1))/1e6);
end
fig = newFigure('Profiles', [1200 440]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  nexttile;
x = linspace(0, 4e5, 200);  M4 = lineMatrix(p.z, p.y, 4e5);  load_ = [0 0.25 0.5 1];
for k = 1:4                                       % |Vs| fixed at 230 kV, unity power factor
    Vr = receivingVoltage(M4, 230e3, load_(k)*sil, 0);  plot(400 - x/1e3, lineProfile(p.z, p.y, x, Vr, load_(k)*sil/(sqrt(3)*Vr))/230e3, 'Color', hue(k,:), 'DisplayName', sprintf('%.2f SIL', load_(k)));
end
xlabel('Distance from the sending end (km)');  ylabel('Voltage (p.u.)');  title('Voltage along a 400 km line');  legend('Location', 'southwest');
nexttile;  P = (0:0.5:500)*1e6;  tanphi = [tan(acos(0.9)) 0 -tan(acos(0.95))];  lab = {'pf 0.9 lagging', 'unity', 'pf 0.95 leading'};
for k = 1:3
    v = receivingVoltage(M, 230e3, P, P*tanphi(k));  plot(P/1e6, v/230e3, 'Color', hue(k,:), 'DisplayName', lab{k});
    fprintf('250 km, %s: largest load %.0f MW\n', lab{k}, P(find(~isnan(v), 1, 'last'))/1e6);
end
xlabel('Load (MW)');  ylabel('Receiving voltage (p.u.)');  title('Upper branch of the PV curve, 250 km');  legend('Location', 'southwest');
exportFigure(fig, root, '03_profiles_and_limits.png');

%% 4. Compensation
fprintf('\n--- 4. Compensation of the 250 km line, 120 MW, pf 0.9 lagging, Vs = 230 kV ---\n');
P = 120e6;  Q = P*tan(acos(0.9));  Xs = imag(p.z)*len;  h = lineMatrix(p.z, p.y, len/2);
capacitor = element('series', -0.4i*Xs);  bank = element('shunt', 1i*50e6/230e3^2);
cases = {'none', M; 'shunt capacitor 50 Mvar', M*bank; 'series capacitor 40 %', h*capacitor*h; 'both', h*capacitor*h*bank};
fprintf('%-26s %10s %10s %14s\n', 'Compensation', 'Vr kV', 'loss MW', 'P max MW');  P0 = (0:1:1500)*1e6;  curves = zeros(4, numel(P0));
for k = 1:4
    curves(k,:) = receivingVoltage(cases{k,2}, 230e3, P0, P0*Q/P);  Vr = receivingVoltage(cases{k,2}, 230e3, P, Q);
    r = sendingEnd(cases{k,2}, Vr, P, 0.9);  fprintf('%-26s %10.2f %10.2f %14.0f\n', cases{k,1}, Vr/1e3, r.loss/1e6, P0(find(~isnan(curves(k,:)), 1, 'last'))/1e6);
end
b = fzero(@(b) receivingVoltage(M*element('shunt', 1i*b), 230e3, P, Q) - 230e3, [0 5e-3]);
fprintf('Shunt compensation needed for Vr = 230 kV at 120 MW: %.1f Mvar capacitive\n', b*230e3^2/1e6);
b = fzero(@(b) receivingVoltage(M*element('shunt', 1i*b), 230e3, 0, 0) - 230e3, [-5e-3 0]);
fprintf('Reactor needed at no load: %.1f Mvar\n', -b*230e3^2/1e6);
E = 0.75:0.005:1.25;  X = 0.25;  dev_ = {'none', 'svc', 'statcom'};
fig = newFigure('Compensation', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  for k = 1:4, plot(P0/1e6, curves(k,:)/230e3, 'Color', hue(k,:), 'DisplayName', cases{k,1}); end
xlim([0 250]);  xlabel('Load (MW)');  ylabel('Receiving voltage (p.u.)');  title('Fixed compensation');  legend('Location', 'southwest');
ax1 = nexttile;  ax2 = nexttile;
for k = 1:3
    r = compensatorResponse(dev_{k}, E, X);  plot(ax1, E, r.V, 'Color', hue(k,:), 'DisplayName', upper(dev_{k}));
    s = compensatorResponse(dev_{k}, [0.8 1.2], X);  fprintf('%-8s system 0.80 / 1.20 p.u.: bus voltage %.3f / %.3f p.u., Q %+.3f / %+.3f p.u.\n', dev_{k}, s.V, s.Q);
    if k > 1, plot(ax2, r.I, r.V, 'Color', hue(k,:), 'DisplayName', upper(dev_{k})); end
end
xlabel(ax1, 'System voltage without device (p.u.)');  ylabel(ax1, 'Bus voltage (p.u.)');  title(ax1, 'Voltage support, X = 0.25 p.u.');  legend(ax1, 'Location', 'northwest');
xlabel(ax2, 'Current (p.u., inductive positive)');  ylabel(ax2, 'Bus voltage (p.u.)');  title(ax2, 'Operating characteristics');  legend(ax2, 'Location', 'northwest');
exportFigure(fig, root, '04_compensation.png');

%% 5. On-load tap changer
fprintf('\n--- 5. Tap changer over one day ---\n');
tm = 0:1439;  day = 0.55 + 0.25*exp(-((tm/60 - 12)/3.5).^2) + 0.45*exp(-((tm/60 - 20)/1.8).^2) + 0.02*randn(RandStream('mt19937ar', 'Seed', 2), 1, 1440);
free = 1.03 - 0.09*day;                           % transformer and line drop
fprintf('%-32s %12s %10s %10s\n', 'Setting', 'operations', 'min V', 'max V');  fprintf('%-32s %12d %10.4f %10.4f\n', 'fixed tap', 0, min(free), max(free));
fig = newFigure('Tap changer', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  ax1 = nexttile;  ax2 = nexttile;
plot(ax1, tm/60, free, 'Color', [0.7 0.7 0.7], 'LineWidth', 1, 'DisplayName', 'fixed tap');
set_ = {'band 1.25 %, delay 2 min', 0.0125, 2; 'band 0.8 %, delay 2 min', 0.008, 2; 'band 1.25 %, delay 1 min', 0.0125, 1};
for k = 1:3
    r = simulateTap(free, 'band', set_{k,2}, 'delay', set_{k,3});  fprintf('%-32s %12d %10.4f %10.4f\n', set_{k,1}, r.operations, min(r.V), max(r.V));
    if k < 3, plot(ax1, tm/60, r.V, 'Color', hue(k,:), 'LineWidth', 1, 'DisplayName', set_{k,1});  stairs(ax2, tm/60, r.tap, 'Color', hue(k,:), 'DisplayName', set_{k,1}); end
end
xlabel(ax1, 'Time (h)');  ylabel(ax1, 'Voltage (p.u.)');  title(ax1, 'Secondary voltage');  legend(ax1, 'Location', 'southwest');  xlim([ax1 ax2], [0 24]);
xlabel(ax2, 'Time (h)');  ylabel(ax2, 'Tap position (steps of 1.25 %)');  title(ax2, 'Tap position');  legend(ax2, 'Location', 'northwest');
exportFigure(fig, root, '05_tap_changer.png');

%% 6. Distributors
fprintf('\n--- 6. DC distributor, 400 m, 0.5 mohm/m, taps 60 A, 80 A, 50 A and 0.2 A/m, 230 V ---\n');
taps = [100 60; 220 80; 350 50];  x = linspace(0, 400, 1000);
D = {'fed at one end', distributor(400, 5e-4, taps, 0.2, 230); 'fed at both ends, 230 V', distributor(400, 5e-4, taps, 0.2, 230, 230); 'both ends, 230 V and 226 V', distributor(400, 5e-4, taps, 0.2, 230, 226)};
fig = newFigure('Distributors', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  ax1 = nexttile;  ax2 = nexttile;
for k = 1:3
    d = D{k,2};  fprintf('%-28s Ia = %6.1f A, Ib = %6.1f A, lowest %.2f V at %.0f m, loss %.0f W\n', D{k,1}, d.Ia, d.Ib, d.minimum, d.position, d.loss);
    plot(ax1, x, d.voltage(x), 'Color', hue(k,:), 'DisplayName', D{k,1});  plot(ax2, x, d.current(x), 'Color', hue(k,:), 'DisplayName', D{k,1});
end
xlabel(ax1, 'Position (m)');  ylabel(ax1, 'Voltage (V)');  title(ax1, 'Voltage along the distributor');  legend(ax1, 'Location', 'southwest');
xlabel(ax2, 'Position (m)');  ylabel(ax2, 'Current (A)');  title(ax2, 'Current along the distributor');  legend(ax2, 'Location', 'northeast');
exportFigure(fig, root, '06_distributors.png');

%% 7. 33-bus feeder
fprintf('\n--- 7. 33-bus radial feeder, 12.66 kV ---\n');
f = feeder33();  best_ = [7 9 14 32 37];
caps = zeros(33, 1);  caps([14 24 30]) = [350 500 1000]*1e3;                  % chosen near the reactive loads
N = {'radial, as published', radialFlow(f); 'capacitors at 14, 24, 30', radialFlow(f, f.open, 1, caps); 'reconfigured', radialFlow(f, best_); 'reconfigured + capacitors', radialFlow(f, best_, 1, caps); 'all switches closed (ring)', meshedFlow(f, [])};
fprintf('%-30s %10s %12s %8s\n', 'Case', 'loss kW', 'lowest V', 'at bus');
for k = 1:5, [v, b] = min(abs(N{k,2}.V));  fprintf('%-30s %10.2f %9.4f pu %8d\n', N{k,1}, N{k,2}.loss/1e3, v, b); end
fprintf('Published: 202.7 kW and 0.9131 p.u. at bus 18 (radial), 139.55 kW (reconfigured)\n');
fprintf('%-12s %12s %12s\n', 'Load', 'loss kW', 'lowest V');
for s = [0.5 1 1.6], r = radialFlow(f, f.open, s);  fprintf('%8.0f %%   %12.2f %9.4f pu\n', 100*s, r.loss/1e3, min(abs(r.V))); end
fig = newFigure('Feeder', [1200 820]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = [1 3]
    ax = nexttile;  drawFeeder(ax, f, N{k,2}, hue);  title(ax, sprintf('%s: %.1f kW loss', N{k,1}, N{k,2}.loss/1e3));
end
nexttile;  for k = 1:5, plot(1:33, abs(N{k,2}.V), '.-', 'Color', hue(k,:), 'MarkerSize', 11, 'DisplayName', N{k,1}); end
xlim([1 33]);  xlabel('Bus');  ylabel('Voltage (p.u.)');  title('Voltage profiles');  legend('Location', 'southoutside', 'NumColumns', 3);
nexttile;  s = 0:0.1:2;  L = zeros(2, numel(s));  for k = 1:numel(s), L(:,k) = [radialFlow(f, f.open, s(k)).loss; radialFlow(f, best_, s(k)).loss]/1e3; end
plot(100*s, L(1,:), 'Color', hue(1,:), 'DisplayName', 'radial, as published');  plot(100*s, L(2,:), 'Color', hue(3,:), 'DisplayName', 'reconfigured');
xlabel('Load (% of nominal)');  ylabel('Loss (kW)');  title('Losses against load');  legend('Location', 'northwest');
exportFigure(fig, root, '07_feeder.png');

%% 8. Conductor material and HVDC
fprintf('\n--- 8. Conductor volume relative to two-wire DC, pf 0.8 ---\n');
v = copperVolume(0.8);  for k = 1:height(v), fprintf('%-38s %8.4f\n', v.system{k}, v.volume(k)); end
km = 100:10:2000;  h = hvdcComparison(km, 1000e6);
even = interp1(h.costAC - h.costDC, km, 0);  fprintf('HVDC against AC, 1000 MW, assumed costs: equal cost at %.0f km, equal loss at %.0f km\n', even, interp1(h.lossAC - h.lossDC, km, 0));
fig = newFigure('Economy', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  barh(ax, v.volume, 'FaceColor', hue(1,:));  yticks(ax, 1:7);  yticklabels(ax, v.system);  set(ax, 'YDir', 'reverse');  xlabel(ax, 'Relative volume of conductor');  title(ax, 'Equal peak voltage to earth, pf 0.8');
nexttile;  plot(km, h.costAC, 'Color', hue(1,:), 'DisplayName', '400 kV AC');  plot(km, h.costDC, 'Color', hue(2,:), 'DisplayName', '\pm400 kV DC');
xline(even, ':', 'Color', grey, 'HandleVisibility', 'off');  xlabel('Distance (km)');  ylabel('Cost (million USD, assumed prices)');  title('Break-even distance, 1000 MW');  legend('Location', 'northwest');
exportFigure(fig, root, '08_economy.png');

%% 9. Sag and tension
fprintf('\n--- 9. Mechanics: span 350 m, 20 %% of strength at 15 degC in still air ---\n');
span = 350;  w0 = conductorLoad(c, 0, 0).total;  H0 = 0.2*c.strength;
s = sagTension(span, w0, H0);  fprintf('Sag: catenary %.4f m, parabola %.4f m, conductor length %.3f m\n', s.sag, s.parabola, s.length);
fprintf('%-34s %10s %10s %12s\n', 'State', 'H kN', 'sag m', '% strength');
state = {'5 degC, still air', 0, 0, 5; '15 degC, still air', 0, 0, 15; '75 degC, still air', 0, 0, 75; '15 degC, wind 800 Pa', 0, 800, 15; '-5 degC, 12 mm ice, wind 200 Pa', 0.012, 200, -5};
for k = 1:5
    w = conductorLoad(c, state{k,2}, state{k,3});  H = changeOfState(c, span, H0, w0, 15, w.total, state{k,4});  s = sagTension(span, w.total, H);
    fprintf('%-34s %10.2f %10.2f %12.1f   swing %.0f deg\n', state{k,1}, H/1e3, s.sag, 100*s.tension/c.strength, w.angle);
end
u = sagTension(span, w0, H0, 40);  fprintf('Supports differ by 40 m: lowest point of the curve %.0f m outside the span (uplift at the lower tower), higher tension %.2f kN\n', -u.lowest, u.tension/1e3);
fig = newFigure('Mechanics', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  x = linspace(0, span, 300);  temp = [5 15 75];
for k = 1:3, H = changeOfState(c, span, H0, w0, 15, w0, temp(k));  s = sagTension(span, w0, H);  plot(x, 25 + s.y(x), 'Color', hue(k,:), 'DisplayName', sprintf('%d °C', temp(k))); end
yline(7.5, '--', 'Color', grey, 'DisplayName', 'assumed clearance 7.5 m');  ylim([0 27]);  xlabel('Position (m)');  ylabel('Height (m)');  title('Span between 25 m supports');  legend('Location', 'southeast');
ax1 = nexttile;  ax2 = nexttile;  Tn = -10:2:80;  spans = [250 350 450];
for m = 1:3
    H = arrayfun(@(T) changeOfState(c, spans(m), H0, w0, 15, w0, T), Tn);  plot(ax1, Tn, H/1e3, 'Color', hue(m,:), 'DisplayName', sprintf('%d m', spans(m)));
    plot(ax2, Tn, w0*spans(m)^2./(8*H), 'Color', hue(m,:), 'DisplayName', sprintf('%d m', spans(m)));
end
xlabel(ax1, 'Conductor temperature (°C)');  ylabel(ax1, 'Horizontal tension (kN)');  title(ax1, 'Tension');  legend(ax1, 'Location', 'northeast');
xlabel(ax2, 'Conductor temperature (°C)');  ylabel(ax2, 'Sag (m)');  title(ax2, 'Sag');  legend(ax2, 'Location', 'northwest');
exportFigure(fig, root, '09_sag_tension.png');

%% 10. Insulator strings
fprintf('\n--- 10. Insulator strings, earth capacitance 0.1 C ---\n');
for n = [3 5 8 14]
    a = insulatorString(n);  g = insulatorString(n, 0.1, 0.05);
    fprintf('%2d discs: line-side disc %.1f %% of the voltage, efficiency %.1f %%; with guard ring (0.05 C): %.1f %%\n', n, 100*max(a.share), a.efficiency, g.efficiency);
end
fig = newFigure('Insulators', [1200 400]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  set_ = [insulatorString(14).share; insulatorString(14, 0.1, 0.05).share]*230/sqrt(3);
b = bar(ax, 1:14, set_.');  b(1).FaceColor = hue(2,:);  b(2).FaceColor = hue(1,:);  b(1).DisplayName = 'no guard ring';  b(2).DisplayName = 'with guard ring';
yline(ax, 230/sqrt(3)/14, '--', 'Color', grey, 'DisplayName', 'equal sharing');  xlabel(ax, 'Disc (1 = tower side)');  ylabel(ax, 'Voltage (kV)');  title(ax, '14 discs at 230 kV');  legend(ax, 'Location', 'northwest');
nexttile;  n = 1:14;  ratio = [0.05 0.1 0.2];
for m = 1:3, plot(n, arrayfun(@(n) insulatorString(n, ratio(m)).efficiency, n), '.-', 'Color', hue(m,:), 'MarkerSize', 12, 'DisplayName', sprintf('C_{earth} = %.2f C', ratio(m))); end
xlabel('Number of discs');  ylabel('String efficiency (%)');  title('Longer strings are used less well');  legend('Location', 'southwest');
exportFigure(fig, root, '10_insulators.png');
clear logCleaner

function drawFeeder(ax, f, r, hue)
%DRAWFEEDER  One-line diagram: colour shows the voltage, width the current.
hold(ax, 'on');  axis(ax, 'off');
for k = 1:numel(f.z)
    a = f.xy(f.from(k),:);  b = f.xy(f.to(k),:);
    if r.I(k) == 0, plot(ax, [a(1) b(1)], [a(2) b(2)], ':', 'Color', [0.65 0.65 0.65], 'LineWidth', 1);
    else, plot(ax, [a(1) b(1)], [a(2) b(2)], 'Color', hue(1,:), 'LineWidth', 0.8 + abs(r.I(k))/40); end
end
scatter(ax, f.xy(:,1), f.xy(:,2), 45, abs(r.V), 'filled', 'MarkerEdgeColor', 'k');
text(ax, f.xy(:,1), f.xy(:,2) + 0.28, string(1:33), 'FontSize', 7, 'HorizontalAlignment', 'center');
colormap(ax, parula);  clim(ax, [0.91 1]);  cb = colorbar(ax);  cb.Label.String = 'Voltage (p.u.)';  xlim(ax, [0.5 18.5]);  ylim(ax, [-2.5 1.6]);
end
