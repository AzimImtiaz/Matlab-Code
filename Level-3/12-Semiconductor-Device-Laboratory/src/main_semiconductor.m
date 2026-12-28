%MAIN_SEMICONDUCTOR Level-3 Project 12: from band structure to devices.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'semiconductor_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];  c = constants();  kT = @(T) c.k*T/c.q;  s = material('Si');
fprintf('LEVEL-3 PROJECT 12: SEMICONDUCTOR DEVICE LABORATORY\n');

%% 1. Intrinsic material and Fermi level
fprintf('\n--- 1. Material data at 300 K ---\n');
fprintf('%-8s %8s %14s %10s\n', 'Material', 'Eg eV', 'ni cm^-3', 'gap um');
for m = {'Ge', 'Si', 'GaAs', 'AlGaAs'}, x = material(m{1});  fprintf('%-8s %8.3f %14.3e %10.3f\n', m{1}, x.Eg(300), x.ni(300)*1e-6, 1.239842/x.Eg(300)); end
fig = newFigure('Carriers', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  T = 250:5:600;  mm = {'Ge', 'Si', 'GaAs'};
for k = 1:3, plot(1000./T, material(mm{k}).ni(T)*1e-6, 'Color', hue(k,:), 'DisplayName', mm{k}); end
set(gca, 'YScale', 'log');  xlabel('1000 / T (1/K)');  ylabel('n_i (cm^{-3})');  title('Intrinsic carrier density');  legend;
nexttile;  T = [25:5:120 130:15:900];  r = fermiLevel(s, T, 1e21);
plot(1000./T, r.n*1e-6, 'Color', hue(1,:), 'DisplayName', 'electrons');  plot(1000./T, s.ni(T)*1e-6, '--', 'Color', grey, 'DisplayName', 'n_i');
set(gca, 'YScale', 'log');  ylim([1e12 1e17]);  xlim([0 40]);  xlabel('1000 / T (1/K)');  ylabel('Density (cm^{-3})');  title('Si with 10^{15} cm^{-3} phosphorus');  legend('Location', 'southwest');
for x = [30 100 300 600 800], z = fermiLevel(s, x, 1e21);  fprintf('  Nd = 1e15, T = %3d K: n = %.3e cm^-3, Ec - EF = %.3f eV\n', x, z.n*1e-6, s.Eg(x) - z.EF); end
nexttile;  T = 100:20:700;  N = [1e20 1e22 1e24];
plot(T, s.Eg(T)/2, 'k', 'DisplayName', 'E_c, E_v');  plot(T, -s.Eg(T)/2, 'k', 'HandleVisibility', 'off');
for k = 1:3
    a = fermiLevel(s, T, N(k));  b = fermiLevel(s, T, 0, N(k));
    plot(T, a.EF - s.Eg(T)/2, 'Color', hue(k,:), 'DisplayName', sprintf('10^{%d} cm^{-3}', round(log10(N(k)*1e-6))));  plot(T, b.EF - s.Eg(T)/2, '--', 'Color', hue(k,:), 'HandleVisibility', 'off');
end
xlabel('Temperature (K)');  ylabel('Energy from midgap (eV)');  title('Fermi level: solid n-type, dashed p-type');  legend('Location', 'southoutside', 'NumColumns', 2);
exportFigure(fig, root, '01_carriers.png');

%% 2. Transport
fprintf('\n--- 2. Drift and diffusion in silicon at 300 K ---\n');
fprintf('%12s %14s %14s %16s\n', 'N cm^-3', 'mu_n cm2/Vs', 'mu_p cm2/Vs', 'n-type ohm cm');
for N = [1e14 1e16 1e18 1e20], a = [mobility('n', N*1e6) mobility('p', N*1e6)];  fprintf('%12.0e %14.0f %14.0f %16.4g\n', N, 1e4*a, 100/(c.q*N*1e6*a(1))); end
fig = newFigure('Transport', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  N = logspace(14, 20, 100);  plot(N, 1e4*mobility('n', N*1e6), 'Color', hue(1,:), 'DisplayName', 'electrons');  plot(N, 1e4*mobility('p', N*1e6), 'Color', hue(2,:), 'DisplayName', 'holes');
set(gca, 'XScale', 'log');  xlabel('Doping (cm^{-3})');  ylabel('Mobility (cm^2/Vs)');  title('Mobility at 300 K');  legend;
nexttile;  T = 220:5:480;  N = [1e14 1e17 1e19];
for k = 1:3, plot(T, 1e4*mobility('n', N(k)*1e6, T), 'Color', hue(k,:), 'DisplayName', sprintf('10^{%d} cm^{-3}', log10(N(k)))); end
xlabel('Temperature (K)');  ylabel('Electron mobility (cm^2/Vs)');  title('Lattice and impurity scattering');  legend;
nexttile;  x = linspace(0, 200e-6, 300);  D = mobility('n', 1e22)*kT(300);  L = sqrt(D*1e-6);  G = [0 200 1000];    % injected electrons in p-type material
for k = 1:3, u = mobility('n', 1e22)*G(k);  lam = (u + sqrt(u^2 + 4*D/1e-6))/(2*D) - u/D;  plot(1e6*x, exp(-lam*x), 'Color', hue(k,:), 'DisplayName', sprintf('drift field %g V/cm', G(k)/100)); end
xlabel('Distance (µm)');  ylabel('Excess density (relative)');  title('Injected electrons, \tau = 1 µs');  legend;
fprintf('Diffusion length of electrons, N = 1e16, tau = 1 us: %.1f um\n', 1e6*L);
exportFigure(fig, root, '02_transport.png');

%% 3. pn junction in equilibrium: approximation and numerical solution
fprintf('\n--- 3. Junction Na = 1e17, Nd = 1e16 cm^-3 ---\n');
j = pnJunction(1e23, 1e22);  fig = newFigure('Junction', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  ax = [nexttile nexttile nexttile];
fprintf('Vbi = %.4f V, Is = %.3e A (1 mm^2), breakdown %.0f V\n', j.Vbi, j.Is, j.BV);
fprintf('%8s %10s %12s %16s %16s\n', 'Bias', 'W um', 'C pF/mm^2', 'Emax kV/cm', 'Poisson kV/cm');
for V = [0 -5]
    r = pnPoisson(1e23, 1e22, 300, -V);  fprintf('%6.0f V %10.4f %12.1f %16.2f %16.2f\n', V, 1e6*j.W(V), 1e12*j.C(V), j.Emax(V)/1e5, max(abs(r.E))/1e5);
    k = 1 + (V < 0);  plot(ax(2), 1e6*r.x, abs(r.E)/1e5, 'Color', hue(k,:), 'DisplayName', sprintf('%g V, numerical', V));
    plot(ax(2), 1e6*[-j.xp(V) 0 j.xn(V)], [0 j.Emax(V)/1e5 0], '--', 'Color', hue(k,:), 'DisplayName', sprintf('%g V, depletion approx.', V));
end
r = pnPoisson(1e23, 1e22);  Eg = s.Eg(300);
plot(ax(1), 1e6*r.x, -r.phi + Eg/2, 'Color', hue(1,:), 'DisplayName', 'E_c');  plot(ax(1), 1e6*r.x, -r.phi - Eg/2, 'Color', hue(2,:), 'DisplayName', 'E_v');  yline(ax(1), 0, 'k--', 'DisplayName', 'E_F');
plot(ax(3), 1e6*r.x, r.n*1e-6, 'Color', hue(1,:), 'DisplayName', 'electrons');  plot(ax(3), 1e6*r.x, r.p*1e-6, 'Color', hue(2,:), 'DisplayName', 'holes');  set(ax(3), 'YScale', 'log');
xlabel(ax, 'Position (µm), p side at the left');  ylabel(ax(1), 'Energy (eV)');  ylabel(ax(2), 'Electric field (kV/cm)');  ylabel(ax(3), 'Density (cm^{-3})');
title(ax(1), 'Band diagram, 0 V');  title(ax(2), 'Field');  title(ax(3), 'Carriers, 0 V');  legend(ax(1), 'Location', 'southwest');  legend(ax(2), 'Location', 'northeast');  legend(ax(3), 'Location', 'south');
xlim(ax([1 3]), [-0.25 0.65]);  ylim(ax(2), [0 210]);  exportFigure(fig, root, '03_pn_junction.png');

%% 4. Diode characteristics
fprintf('\n--- 4. Diode current and temperature ---\n');
fig = newFigure('Diode', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  V = linspace(0.05, 0.75, 300);  Vf = zeros(1, 3);  T = [275 300 350];
for k = 1:3
    d = pnJunction(1e23, 1e22, T(k));  plot(V, d.I(V), 'Color', hue(k,:), 'DisplayName', sprintf('%d K', T(k)));  Vf(k) = fzero(@(v) d.I(v) - 1e-3, 0.6);
    fprintf('T = %d K: Is = %.3e A, voltage at 1 mA %.4f V, current at -5 V %.3e A\n', T(k), d.Is, Vf(k), d.I(-5));
end
fprintf('Temperature coefficient at 1 mA: %.2f mV/K\n', 1e3*(Vf(3) - Vf(1))/75);
plot(V, j.Irec(V), ':', 'Color', grey, 'DisplayName', 'recombination, 300 K');  set(gca, 'YScale', 'log');  ylim([1e-13 1]);
xlabel('Junction voltage (V)');  ylabel('Current (A)');  title('Forward, 1 mm^2');  legend('Location', 'northwest');
nexttile;  N = logspace(20, 23.3, 50);  bv = arrayfun(@(n) pnJunction(1e25, n).BV, N);  plot(N*1e-6, bv, 'Color', hue(1,:));  set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Doping of the weak side (cm^{-3})');  ylabel('Breakdown voltage (V)');  title('Avalanche breakdown (empirical)');
nexttile;  q = [0.5 1 3];
fprintf('%-10s %22s %22s %18s\n', 'IR / IF', 'storage (numerical)', 'theory erfinv^2', 'charge control');
for k = 1:3
    r = reverseRecovery(q(k));  t = [-0.2 0 r.t];  plot(t, [1 1 r.i], 'Color', hue(k,:), 'DisplayName', sprintf('I_R / I_F = %g', q(k)));
    fprintf('%-10g %18.4f tau %18.4f tau %14.4f tau   fall time %.3f tau\n', q(k), r.storage, erfinv(1/(1 + q(k)))^2, log(1 + 1/q(k)), r.fall);
end
xlim([-0.2 1.5]);  xlabel('Time (minority-carrier lifetimes)');  ylabel('Current / I_F');  title('Reverse recovery');  legend('Location', 'southeast');
exportFigure(fig, root, '04_diode.png');

%% 5. Bipolar transistor
fprintf('\n--- 5. npn transistor ---\n');
npn = struct('NE', 1e25, 'NB', 1e23, 'NC', 1e22, 'WE', 0.5e-6, 'WB', 0.8e-6, 'area', 1e-9, 'tau', 1e-6, 'dEg', 0);  b = bjtGummel(npn);
fprintf('Emitter efficiency %.5f, transport factor %.5f, betaF = %.1f, betaR = %.2f, Early voltage %.1f V, Is = %.2e A\n', b.efficiency, b.transport, b.betaF, b.betaR, b.VA, b.Is);
name = {'cut-off', 'active', 'saturation', 'reverse active'};
for v = [0 0.65 0.7 -5; -5 -5 0.55 0.6], r = ebersMoll(b, v(1), v(2));  fprintf('  VBE = %5.2f V, VBC = %5.2f V: IC = %+.3e A, IB = %+.3e A, %s\n', v, r.IC, r.IB, name{r.region}); end
fig = newFigure('BJT', [1200 720]);
tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  V = linspace(0, 10, 600);
nexttile;  for k = 1:5, plot(V, 1e3*bjtOutput(b, 'CE', k*1e-6, V, true).out, 'Color', hue(k,:), 'DisplayName', sprintf('I_B = %d µA', k)); end
xlabel('V_{CE} (V)');  ylim([0 6.5]);  ylabel('I_C (mA)');  title('Common emitter, Early effect');  legend('Location', 'northeast');
nexttile;  v = linspace(-0.8, 5, 600);  for k = 1:5, plot(v, 1e3*bjtOutput(b, 'CB', k*2e-4, v).out, 'Color', hue(k,:), 'DisplayName', sprintf('I_E = %.1f mA', 0.2*k)); end
ylim([0 1.4]);  xlabel('V_{CB} (V)');  ylabel('I_C (mA)');  title('Common base');  legend('Location', 'northeast', 'NumColumns', 2);
nexttile;  for k = 1:5, plot(V, 1e3*bjtOutput(b, 'CC', k*1e-6, V, true).out, 'Color', hue(k,:), 'DisplayName', sprintf('I_B = %d µA', k)); end
xlabel('V_{CE} (V)');  ylim([0 6.5]);  ylabel('I_E (mA)');  title('Common collector');  legend('Location', 'northeast');
nexttile;  v = linspace(0.3, 0.8, 200);  r = ebersMoll(b, v, -2);  plot(v, r.IC, 'Color', hue(1,:), 'DisplayName', 'I_C');  plot(v, r.IB, 'Color', hue(2,:), 'DisplayName', 'I_B');
set(gca, 'YScale', 'log');  xlabel('V_{BE} (V)');  ylabel('Current (A)');  title('Gummel plot');  legend('Location', 'northwest');
nexttile;  wb = linspace(0.2, 5, 60)*1e-6;  g = zeros(3, 60);  NB = [3e22 1e23 1e24];
for m = 1:3, for k = 1:60, x = npn;  x.WB = wb(k);  x.NB = NB(m);  g(m,k) = bjtGummel(x).betaF; end, plot(1e6*wb, g(m,:), 'Color', hue(m,:), 'DisplayName', sprintf('N_B = %.0e cm^{-3}', NB(m)*1e-6)); end
set(gca, 'YScale', 'log');  xlabel('Base width (µm)');  ylabel('\beta_F');  title('Thin, light base: high gain');  legend('Location', 'northeast');
nexttile;  [X, Y] = meshgrid(linspace(-1, 0.8, 200));  imagesc([-1 0.8], [-1 0.8], ebersMoll(b, X, Y).region);  axis xy tight;  colormap(gca, [0.85 0.85 0.85; hue(1,:); hue(2,:); hue(3,:)]);  clim([0.5 4.5]);
text([-0.9 0.12 0.12 -0.9], [-0.5 -0.5 0.4 0.4], name, 'FontWeight', 'bold');  xlabel('V_{BE} (V)');  ylabel('V_{BC} (V)');  title('Operating regions');
exportFigure(fig, root, '05_bjt.png');

%% 6. MOSFET
fprintf('\n--- 6. n-channel MOSFET, Na = 1e17 cm^-3, tox = 10 nm, W/L = 10 ---\n');
m = mosParameters(1e23, 10e-9, 10e-6, 1e-6);
fprintf('phiF = %.4f V, VFB = %.4f V, gamma = %.4f V^0.5, Vth = %.4f V, with VSB = 2 V: %.4f V\n', m.phiF, m.VFB, m.gamma, m.Vth(0), m.Vth(2));
fprintf('K = %.4e A/V^2, slope factor %.3f, swing %.1f mV/decade\n', m.K, m.n, 1e3*m.swing);  reg = {'cut-off', 'linear', 'saturation'};
for v = [0.3 2 2 3; 1 0.5 3 3], [I, k] = mosCurrent(m, v(1), v(2));  fprintf('  VGS = %.1f V, VDS = %.1f V: ID = %.4e A, %s\n', v, I, reg{k}); end
fig = newFigure('MOSFET', [1200 720]);
tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  V = linspace(0, 4, 300);
nexttile;  for k = 1:4, vg = 0.5 + k*0.75;  plot(V, 1e3*mosCurrent(m, vg, V), 'Color', hue(k,:), 'DisplayName', sprintf('V_{GS} = %.2f V', vg)); end
v = linspace(0, 2.8, 50);  plot(v, 1e3*m.K/2*v.^2.*(1 + m.lambda*v), ':', 'Color', grey, 'DisplayName', 'saturation limit');  xlabel('V_{DS} (V)');  ylabel('I_D (mA)');  title('Output curves');  legend('Location', 'northwest');
nexttile;  v = linspace(0, 3, 300);  sb = [0 1 3];  for k = 1:3, plot(v, 1e3*mosCurrent(m, v, 3, sb(k)), 'Color', hue(k,:), 'DisplayName', sprintf('V_{SB} = %d V', sb(k))); end
xlabel('V_{GS} (V)');  ylabel('I_D (mA)');  title('Transfer curves, body effect');  legend('Location', 'northwest');
nexttile;  plot(v, max(mosCurrent(m, v, 1), 1e-15), 'Color', hue(1,:), 'DisplayName', 'square law');  plot(v, mosCurrent(m, v, 1, 0, 'ekv'), 'Color', hue(2,:), 'DisplayName', 'EKV model');
set(gca, 'YScale', 'log');  ylim([1e-14 1e-1]);  xlabel('V_{GS} (V)');  ylabel('I_D (A)');  title('Weak inversion');  legend('Location', 'southeast');
nexttile;  N = logspace(21, 24, 60);  tx = [5 10 20]*1e-9;  for k = 1:3, plot(N*1e-6, arrayfun(@(n) mosParameters(n, tx(k), 1e-5, 1e-6).Vth(0), N), 'Color', hue(k,:), 'DisplayName', sprintf('t_{ox} = %d nm', round(1e9*tx(k)))); end
set(gca, 'XScale', 'log');  xlabel('Substrate doping (cm^{-3})');  ylabel('V_{th} (V)');  title('Threshold voltage');  legend('Location', 'northwest');
nexttile;  T = 250:10:400;  I = zeros(2, numel(T));  for k = 1:numel(T), x = mosParameters(1e23, 10e-9, 1e-5, 1e-6, 'T', T(k));  I(:,k) = mosCurrent(x, [0.35; 3], 3, 0, 'ekv'); end
plot(T, I(1,:)/I(1,6), 'Color', hue(1,:), 'DisplayName', 'V_{GS} = 0.35 V');  plot(T, I(2,:)/I(2,6), 'Color', hue(2,:), 'DisplayName', 'V_{GS} = 3 V');  xlabel('Temperature (K)');  ylabel('I_D relative to 300 K');  title('Opposite temperature behaviour');  legend('Location', 'northwest');
fprintf('Drain current from 300 K to 400 K: factor %.2f at VGS = 0.35 V, factor %.2f at 3 V\n', I(:,end)./I(:,6));
nexttile;  z = linspace(0, 0.25e-6, 200);  psi = [0.3 1 2]*m.phiF;  lab = {'depletion', '\psi_s = \phi_F', 'threshold'};
for k = 1:3, w = sqrt(2*s.er*c.e0*psi(k)/(c.q*1e23));  y = psi(k)*max(1 - z/w, 0).^2;  plot(1e9*z, Eg/2 - y, 'Color', hue(k,:), 'DisplayName', lab{k});  plot(1e9*z, -Eg/2 - y, 'Color', hue(k,:), 'HandleVisibility', 'off'); end
yline(-m.phiF, 'k--', 'DisplayName', 'E_F');  xlabel('Depth below the oxide (nm)');  ylabel('Energy from bulk midgap (eV)');  title('Band bending in the substrate');  legend('Location', 'east');
exportFigure(fig, root, '06_mosfet.png');

%% 7. Heterostructures: HBT and RTD
fprintf('\n--- 7. HBT and resonant tunnelling diode ---\n');
h = heteroJunction(material('AlGaAs'), 5e23, material('GaAs'), 1e25, 300);
fprintf('Al0.3Ga0.7As/GaAs: dEc = %.3f eV, dEv = %.3f eV (Anderson), Vbi = %.3f V\n', h.dEc, h.dEv, h.Vbi);
fprintf('%-34s %14s %12s\n', 'Transistor (silicon mobilities)', '1/gamma - 1', 'beta');  x = npn;  sets = {'homojunction, NB = 1e17', 1e23, 0; 'homojunction, NB = 1e19', 1e25, 0; 'dEg = 0.1 eV, NB = 1e19', 1e25, 0.1; 'dEg = 0.2 eV, NB = 1e19', 1e25, 0.2};
for k = 1:4, x.NB = sets{k,2};  x.dEg = sets{k,3};  x.WB = 0.1e-6;  g = bjtGummel(x);  fprintf('%-34s %14.3e %12.1f\n', sets{k,1}, 1/g.efficiency - 1, g.betaF); end
rtd = struct('barrier', 0.3, 'db', 3e-9, 'dw', 5e-9, 'EF', 0.05, 'mass', 0.067, 'T', 77);
E = linspace(1e-3, 0.5, 30000);  T0 = transmission(E, [3e-9 5e-9 3e-9], [0 0.3 0 0.3 0], 0.067);  k = E < 0.2;  [top, i] = max(T0.*k);
hw = E(T0 > top/2 & k);  fprintf('RTD resonance at %.2f meV, width %.2f meV, transmission %.4f; one barrier alone %.2e\n', 1e3*E(i), 1e3*(hw(end) - hw(1)), top, transmission(E(i), 3e-9, [0 0.3 0], 0.067));
V = linspace(0, 0.5, 126);  fig = newFigure('Heterostructures', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(1e9*h.x, h.Ec, 'Color', hue(1,:), 'DisplayName', 'E_c');  plot(1e9*h.x, h.Ev, 'Color', hue(2,:), 'DisplayName', 'E_v');  yline(0, 'k--', 'DisplayName', 'E_F');
xlabel('Position (nm)');  ylabel('Energy (eV)');  title('n-AlGaAs emitter / p-GaAs base');  legend('Location', 'east');
nexttile;  plot(1e3*E, max(T0, 1e-8), 'Color', hue(1,:), 'DisplayName', 'two barriers');  plot(1e3*E, transmission(E, 3e-9, [0 0.3 0], 0.067), 'Color', hue(2,:), 'DisplayName', 'one barrier');
set(gca, 'YScale', 'log');  ylim([1e-6 2]);  xlabel('Electron energy (meV)');  ylabel('Transmission');  title('Barriers 3 nm, well 5 nm');  legend('Location', 'southeast');
nexttile;  T = [77 300];
for k = 1:2
    rtd.T = T(k);  J = rtdCurrent(V, rtd).J;  n = find(diff(J) < 0, 1);  [v, o] = min(J(n:end));  o = o + n - 1;
    fprintf('T = %3d K: peak %.3e A/cm^2 at %.3f V, valley %.3e A/cm^2 at %.3f V, ratio %.2f\n', T(k), 1e-4*J(n), V(n), 1e-4*v, V(o), J(n)/v);
    plot(V, 1e-7*J, 'Color', hue(k,:), 'DisplayName', sprintf('%d K', T(k)));
end
xlabel('Voltage (V)');  ylabel('Current density (kA/cm^2)');  title('RTD: negative resistance');  legend('Location', 'northwest');
exportFigure(fig, root, '07_heterostructures.png');

%% 8. Light emission and detection
fprintf('\n--- 8. LED and photodiode ---\n');
led = {'GaAs, infrared', 1.424; 'AlInGaP, red', 1.95; 'InGaN, green', 2.35; 'InGaN, blue', 2.70};
fig = newFigure('Optoelectronics', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  nexttile;  colour = [0.45 0.3 0.3; 0.85 0.1 0.1; 0.1 0.65 0.2; 0.1 0.3 0.9];
for k = 1:4, r = ledSpectrum(led{k,2}, 300);  plot(1e9*r.wavelength, r.S, 'Color', colour(k,:), 'DisplayName', led{k,1});  fprintf('%-16s Eg = %.3f eV: peak %.1f nm, width %.1f nm (%.1f meV)\n', led{k,1}, led{k,2}, 1e9*r.peak, 1e9*r.widthWavelength, 1e3*r.width); end
xlim([400 950]);  xlabel('Wavelength (nm)');  ylabel('Intensity per energy (relative)');  title('Ideal LED spectra at 300 K');  legend('Location', 'north');
nexttile;  l = (400:5:1100)*1e-9;  W = [5 20 100]*1e-6;
for k = 1:3, r = photodiode(l, W(k));  plot(1e9*l, r.responsivity, 'Color', hue(k,:), 'DisplayName', sprintf('W = %d µm', round(1e6*W(k))));  q = photodiode([500 850]*1e-9, W(k));  fprintf('Photodiode W = %3d um: responsivity %.3f A/W at 500 nm, %.3f A/W at 850 nm\n', round(1e6*W(k)), q.responsivity); end
plot(1e9*l, l*c.q/(c.h*c.c), '--', 'Color', grey, 'DisplayName', '100 % efficiency');  xlabel('Wavelength (nm)');  ylabel('Responsivity (A/W)');  title('Silicon photodiode');  legend('Location', 'northwest');
nexttile;  d = pnJunction(1e24, 1e19);  V = linspace(-1, 0.6, 400);  R = photodiode(850e-9).responsivity;  P = [0 0.5 1]*1e-3;
for k = 1:3, plot(V, 1e3*(d.I(V) - R*P(k)), 'Color', hue(k,:), 'DisplayName', sprintf('%.1f mW', 1e3*P(k))); end
ylim([-0.8 0.6]);  yline(0, ':', 'Color', grey, 'HandleVisibility', 'off');  xlabel('Voltage (V)');  ylabel('Current (mA)');  title('Diode under 850 nm light');  legend('Location', 'northwest');
exportFigure(fig, root, '08_optoelectronics.png');

%% 9. Solar cell
fprintf('\n--- 9. Solar cell, 156 mm silicon ---\n');
cell_ = struct('Isc', 9.2, 'I0', 2.0e-10, 'n', 1, 'Rs', 0.004, 'Rsh', 20, 'area', 0.02433, 'alpha', 5e-4);
fprintf('%-20s %8s %8s %8s %8s %10s\n', 'Condition', 'Isc A', 'Voc V', 'FF', 'Pmax W', 'efficiency');  con = [1000 298.15; 500 298.15; 200 298.15; 1000 323.15; 1000 348.15];
fig = newFigure('Solar cell', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  ax = [nexttile nexttile nexttile];
for k = 1:5
    r = solarCell(cell_, con(k,1), con(k,2));  fprintf('%4d W/m^2, %2.0f degC   %8.3f %8.4f %8.4f %8.3f %8.2f %%\n', con(k,1), con(k,2) - 273.15, r.Isc, r.Voc, r.FF, r.Pmax, 100*r.efficiency);
    if k <= 3, plot(ax(1), r.V, r.I, 'Color', hue(k,:), 'DisplayName', sprintf('%d W/m^2', con(k,1)));  plot(ax(1), r.Vmp, r.Imp, 'o', 'Color', hue(k,:), 'HandleVisibility', 'off'); end
    if k ~= 2 && k ~= 3, plot(ax(2), r.V, r.V.*r.I, 'Color', hue(k,:), 'DisplayName', sprintf('%.0f °C', con(k,2) - 273.15)); end
end
a = solarCell(cell_);  z = solarCell(cell_, 1000, 323.15);  fprintf('Temperature coefficients: Voc %.2f mV/K, power %.2f %%/K\n', 1e3*(z.Voc - a.Voc)/25, 100*(z.Pmax/a.Pmax - 1)/25);
E = 0.6:0.02:2.4;  q = detailedBalance(E);  [top, k] = max(q.efficiency);  si = detailedBalance(1.12);
fprintf('Shockley-Queisser limit (6000 K black body): %.1f %% at %.2f eV; silicon %.1f %%, Voc %.3f V\n', 100*top, E(k), 100*si.efficiency, si.Voc);
plot(ax(3), E, 100*q.efficiency, 'Color', hue(1,:), 'DisplayName', 'detailed balance');  plot(ax(3), 1.12, 100*a.efficiency, 's', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:), 'DisplayName', 'modelled cell');
xlabel(ax(1), 'Voltage (V)');  ylabel(ax(1), 'Current (A)');  title(ax(1), 'Irradiance');  legend(ax(1), 'Location', 'southwest');  ylim(ax(1), [0 11]);
xlabel(ax(2), 'Voltage (V)');  ylabel(ax(2), 'Power (W)');  title(ax(2), 'Temperature, 1000 W/m^2');  legend(ax(2), 'Location', 'northwest');
xlabel(ax(3), 'Band gap (eV)');  ylabel(ax(3), 'Efficiency (%)');  title(ax(3), 'Limit of a single junction');  legend(ax(3), 'Location', 'south');
exportFigure(fig, root, '09_solar_cell.png');
clear logCleaner
