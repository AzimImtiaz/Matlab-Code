%MAIN_ANTENNA Level-3 Project 10: dipoles, arrays, polarisation and patch.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'antenna_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];  t = linspace(0, pi, 7201);  full = linspace(0, 2*pi, 1441);
c = 299792458;  dB = @(x) 10*log10(x);
fprintf('LEVEL-3 PROJECT 10: ANTENNA DESIGN SIMULATOR\n');

%% 1. Dipoles
fprintf('\n--- 1. Thin dipoles, wire radius 0.001 wavelengths ---\n');
fprintf('%-8s %10s %18s %10s %8s %8s\n', 'Length', 'Rr (max)', 'Z at the feed', 'D', 'D dBi', 'HPBW');
len = [0.02 0.1 0.25 0.5 0.75 1.25 1.5];
for L = len
    z = dipoleImpedance(L);  D = directivity(@(a, b) dipoleField(a, L).^2);  b = beamProperties(t, dipoleField(t, L).^2);
    fprintf('%5.2f    %8.3f ohm %8.2f %+9.2fj %8.4f %8.2f %7.1f\n', L, z.Rm, real(z.Z), imag(z.Z), D, dB(D), b.hpbw);
end
Lr = fzero(@(L) imag(dipoleImpedance(L).Z), [0.45 0.5]);  zr = dipoleImpedance(Lr).Z;
fprintf('Resonance: L = %.4f wavelengths, R = %.2f ohm\n', Lr, real(zr));
q = dipoleImpedance(0.5).Z/2;  Dm = directivity(@(a, b) dipoleField(a, 0.5).^2, 'half', true);
fprintf('Quarter-wave monopole on a perfect ground plane: Z = %.2f %+.2fj ohm, D = %.4f (%.2f dBi)\n', real(q), imag(q), Dm, dB(Dm));
fig = newFigure('Dipole patterns', [1200 480]);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
P = @(L) dipoleField(full, L).^2;
drawPolar(tl, 1, full, [P(0.02); P(0.5); P(1)], 'labels', {'0.02 \lambda', '0.5 \lambda', '1.0 \lambda'}, 'title', 'Up to one wavelength');
drawPolar(tl, 2, full, [P(1.25); P(1.5)], 'labels', {'1.25 \lambda', '1.5 \lambda'}, 'title', 'Longer: side lobes appear');
m = P(0.5);  m(full > pi/2 & full < 3*pi/2) = 0;
drawPolar(tl, 3, full, m, 'labels', {'\lambda/4 monopole on ground'}, 'title', 'Monopole');
exportFigure(fig, root, '01_dipole_patterns.png');

%% 2. Impedance and directivity against length, compared with the method of moments
fprintf('\n--- 2. Induced EMF method against Antenna Toolbox (method of moments) ---\n');
Ls = linspace(0.05, 0.9, 200);  z = dipoleImpedance(Ls).Z;
fig = newFigure('Dipole length', [1200 420]);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  plot(ax1, Ls, real(z), 'Color', hue(1,:), 'DisplayName', 'R');  plot(ax1, Ls, imag(z), 'Color', hue(2,:), 'DisplayName', 'X');
if license('test', 'Antenna_Toolbox') && exist('dipole', 'file')
    Lm = [0.3 0.4 0.45 0.47 0.5 0.55 0.6 0.7];  f = 100e6;  zm = zeros(size(Lm));  gm = zm;
    fprintf('%-8s %22s %22s %16s\n', 'Length', 'this project (ohm)', 'toolbox (ohm)', 'D dBi (both)');
    for k = 1:numel(Lm)
        a = dipole('Length', Lm(k)*c/f, 'Width', cylinder2strip(1e-3*c/f));  zm(k) = impedance(a, f);  gm(k) = max(pattern(a, f), [], 'all');
        y = dipoleImpedance(Lm(k)).Z;  D = directivity(@(a, b) dipoleField(a, Lm(k)).^2);
        fprintf('%5.2f    %10.2f %+10.2fj %11.2f %+10.2fj %8.3f %7.3f\n', Lm(k), real(y), imag(y), real(zm(k)), imag(zm(k)), dB(D), gm(k));
    end
    plot(ax1, Lm, real(zm), 'o', 'Color', hue(1,:), 'DisplayName', 'R, toolbox');  plot(ax1, Lm, imag(zm), 's', 'Color', hue(2,:), 'DisplayName', 'X, toolbox');
else
    fprintf('Antenna Toolbox is not installed: comparison skipped.\n');
end
yline(ax1, 0, ':', 'Color', grey, 'HandleVisibility', 'off');  ylim(ax1, [-600 600]);  xlabel(ax1, 'Length (wavelengths)');  ylabel(ax1, 'Feed impedance (\Omega)');  title(ax1, 'Impedance');  legend(ax1, 'Location', 'northwest');
nexttile;  Ls = linspace(0.05, 2, 120);  D = arrayfun(@(L) directivity(@(a, b) dipoleField(a, L).^2), Ls);
plot(Ls, D, 'Color', hue(1,:));  xlabel('Length (wavelengths)');  ylabel('Directivity');  title('Directivity');
nexttile;  Le = logspace(-2.3, -0.31, 60);  fr = [1e6 30e6 1e9];
fprintf('Efficiency of a copper dipole (radius 0.0001 wavelengths):\n');
for k = 1:3
    e = wireLoss(Le, 1e-4, fr(k)).efficiency;  plot(Le, 100*e, 'Color', hue(k,:), 'DisplayName', sprintf('%g MHz', fr(k)/1e6));
    e = wireLoss([0.01 0.05 0.5], 1e-4, fr(k)).efficiency;  g = dB([1.5 1.5 1.6409].*e);
    fprintf('  %6g MHz: length 0.01: %.1f %%, 0.05: %.1f %%, 0.5: %.2f %%  (gain %.2f, %.2f, %.2f dBi)\n', fr(k)/1e6, 100*e, g);
end
set(gca, 'XScale', 'log');  xlabel('Length (wavelengths)');  ylabel('Radiation efficiency (%)');  title('Copper wire, radius 0.0001 \lambda');  legend('Location', 'southeast');
exportFigure(fig, root, '02_dipole_length.png');

%% 3. Uniform linear arrays
fprintf('\n--- 3. Uniform broadside arrays, half-wave spacing ---\n');
fprintf('%4s %10s %10s %10s %12s\n', 'N', 'D', 'HPBW deg', 'FNBW deg', 'side lobe dB');
for N = [2 4 8 10 16 32]
    b = beamProperties(t, abs(arrayFactor(t, ones(1, N), 0.5)).^2);  fprintf('%4d %10.3f %10.2f %10.2f %12.2f\n', N, arrayDirectivity(ones(1, N), 0.5, 0), b.hpbw, b.fnbw, b.sll);
end
fig = newFigure('Uniform arrays', [1200 480]);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
A = @(N, d, b) abs(arrayFactor(full, ones(1, N), d, b)).^2;
drawPolar(tl, 1, full, [A(4, 0.5, 0); A(10, 0.5, 0)], 'labels', {'4 elements', '10 elements'}, 'title', 'Broadside, d = 0.5 \lambda');
drawPolar(tl, 2, full, A(10, 1, 0), 'labels', {'10 elements'}, 'title', 'd = 1.0 \lambda: grating lobes');
nexttile(tl, 3);  d = 0.05:0.005:1.3;
for k = 1:3, N = [5 10 20];  plot(d, arrayfun(@(d) arrayDirectivity(ones(1, N(k)), d, 0), d), 'Color', hue(k,:), 'DisplayName', sprintf('%d elements', N(k))); end
xlabel('Spacing (wavelengths)');  ylabel('Directivity');  title('Best spacing just below 1 \lambda');  legend('Location', 'northwest');
exportFigure(fig, root, '03_uniform_arrays.png');
D = arrayfun(@(d) arrayDirectivity(ones(1, 10), d, 0), d);  [best, k] = max(D);  fprintf('10 elements: largest D = %.2f at d = %.3f, and %.2f at d = 1.0\n', best, d(k), arrayDirectivity(ones(1, 10), 1, 0));

%% 4. Phase: scanning and end-fire
fprintf('\n--- 4. Scanning, 10 elements ---\n');
fprintf('%-10s %10s %10s %10s %14s %14s\n', 'Direction', 'phase deg', 'HPBW deg', 'D', 'limit d/lambda', 'found');
for a = [90 75 60 45 30]
    beta = 0 - pi*cosd(a);  b = beamProperties(t, abs(arrayFactor(t, ones(1, 10), 0.5, beta)).^2);
    g = @(d) max(abs(arrayFactor(t(abs(t - deg2rad(a)) > 0.35), ones(1, 10), d, -2*pi*d*cosd(a))).^2) - 0.5;       % a lobe at -3 dB
    dd = 0.4:0.002:1.1;  j = find(arrayfun(g, dd) > 0, 1);
    fprintf('%6d deg %10.1f %10.2f %10.3f %14.3f %14.3f\n', a, rad2deg(beta), b.hpbw, arrayDirectivity(ones(1, 10), 0.5, beta), 1/(1 + abs(cosd(a))), dd(j));
end
d = 0.25;  N = 10;  be = -2*pi*d;  hw = -(2*pi*d + pi/N);
for k = 1:2
    x = [be hw];  b = beamProperties([-fliplr(t(2:end)) t], abs(arrayFactor([-fliplr(t(2:end)) t], ones(1, N), d, x(k))).^2);  lab = {'ordinary end-fire', 'Hansen-Woodyard'};
    fprintf('%-20s D = %.3f, HPBW %.1f deg, side lobe %.2f dB\n', lab{k}, arrayDirectivity(ones(1, N), d, x(k)), b.hpbw, b.sll);
end
fig = newFigure('Scanning', [1200 480]);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
S = @(a, d) abs(arrayFactor(full, ones(1, 10), d, -2*pi*d*cosd(a))).^2;
drawPolar(tl, 1, full, [S(90, 0.5); S(60, 0.5); S(30, 0.5)], 'labels', {'90°', '60°', '30°'}, 'title', 'Scanning by phase, d = 0.5 \lambda');
drawPolar(tl, 2, full, [S(60, 0.5); S(60, 0.8)], 'labels', {'d = 0.5 \lambda', 'd = 0.8 \lambda'}, 'title', 'Scan to 60°: spacing matters');
drawPolar(tl, 3, full, [A(N, d, be); A(N, d, hw)], 'labels', {'ordinary', 'Hansen-Woodyard'}, 'title', 'End-fire, d = 0.25 \lambda');
exportFigure(fig, root, '04_scanning_endfire.png');

%% 5. Amplitude tapers
fprintf('\n--- 5. Amplitude distributions, 10 elements, d = 0.5 ---\n');
fprintf('%-20s %10s %10s %14s   %s\n', 'Distribution', 'D', 'HPBW deg', 'side lobe dB', 'amplitudes (half of the array)');
W = {'uniform', arrayWeights('uniform', 10); 'Chebyshev 20 dB', arrayWeights('chebyshev', 10, 20); 'Chebyshev 30 dB', arrayWeights('chebyshev', 10, 30); 'binomial', arrayWeights('binomial', 10)};
fig = newFigure('Tapers', [1200 440]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  ax1 = nexttile;  ax2 = nexttile;
for k = 1:4
    w = W{k,2};  U = abs(arrayFactor(t, w, 0.5)).^2;  b = beamProperties(t, U);  fprintf('%-20s %10.3f %10.2f %14.2f   %s\n', W{k,1}, arrayDirectivity(w, 0.5, 0), b.hpbw, b.sll, num2str(w(6:10), '%.3f '));
    plot(ax1, rad2deg(t), max(dB(U), -60), 'Color', hue(k,:), 'DisplayName', W{k,1});  plot(ax2, 1:10, w, 'o-', 'Color', hue(k,:), 'DisplayName', W{k,1});
end
ylim(ax1, [-60 0]);  xlim(ax1, [0 180]);  xlabel(ax1, 'Angle from the array axis (°)');  ylabel(ax1, 'Relative intensity (dB)');  title(ax1, 'Low side lobes cost beamwidth');  legend(ax1, 'Location', 'south');
xlabel(ax2, 'Element');  ylabel(ax2, 'Relative current');  title(ax2, 'Excitation');  ylim(ax2, [0 1.05]);
exportFigure(fig, root, '05_tapers.png');

%% 6. Three-dimensional patterns
fig = newFigure('Patterns 3D', [1200 760]);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
draw3d(nexttile(tl), @(a, b) dipoleField(a, 0.5).^2, 'title', 'Half-wave dipole');
draw3d(nexttile(tl), @(a, b) dipoleField(a, 1.5).^2, 'title', 'Dipole of 1.5 \lambda');
G = @(st) @(a, b) planarField(a, b, [8 8], 0.5, st).^2;
draw3d(nexttile(tl), G([0 0]), 'top', pi/2, 'title', '8 x 8 array, broadside');
draw3d(nexttile(tl), G(deg2rad([35 45])), 'top', pi/2, 'title', '8 x 8 array, steered to 35°');
exportFigure(fig, root, '06_patterns_3d.png');
fprintf('\n--- 6. Planar array of 8 x 8 elements, d = 0.5 ---\n');
fprintf('D = %.2f dBi broadside, %.2f dBi at 35 deg\n', dB(directivity(G([0 0]), 'half', true)), dB(directivity(G(deg2rad([35 45])), 'half', true)));

%% 7. Mutual coupling
fprintf('\n--- 7. Two parallel half-wave dipoles ---\n');
Z11 = dipoleImpedance(0.5).Z;
for d = [0.1 0.25 0.5 1], z = mutualImpedance(d);  fprintf('d = %.2f: Z12 = %7.2f %+7.2fj ohm, driving impedance in phase %.1f %+.1fj ohm\n', d, real(z), imag(z), real(Z11 + z), imag(Z11 + z)); end
Zm = zeros(5);  for i = 1:5, for j = 1:5, if i == j, Zm(i,j) = Z11; else, Zm(i,j) = mutualImpedance(0.5*abs(i-j)); end, end, end %#ok<ALIGN>
drive = Zm*ones(5, 1);  fprintf('Five dipoles, d = 0.5, equal currents, resistance of each: %s ohm\n', num2str(real(drive.'), '%.1f  '));
V = ones(5, 1);  I = (Zm + 73*eye(5))\V;  I = I/I(3);  fprintf('Equal sources of 73 ohm instead: currents %s\n', num2str(abs(I.'), '%.3f  '));
fig = newFigure('Coupling and polarisation', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  d = linspace(0.02, 2, 300);  z = mutualImpedance(d);  plot(d, real(z), 'Color', hue(1,:), 'DisplayName', 'R_{12}');  plot(d, imag(z), 'Color', hue(2,:), 'DisplayName', 'X_{12}');
xlabel('Distance (wavelengths)');  ylabel('Mutual impedance (\Omega)');  title('Parallel half-wave dipoles');  legend;

%% 8. Polarisation and link
fprintf('\n--- 8. Polarisation ---\n');
E = {'horizontal', [1; 0]; 'slant 45 deg', [1; 1]; 'right circular', [1; -1i]; 'left circular', [1; 1i]; 'elliptical', [1; 0.5*exp(-1i*pi/3)]};
fprintf('%-16s %12s %10s %8s | loss with a receiving antenna: %s\n', 'Wave', 'axial ratio', 'tilt', 'sense', strjoin(E(1:4,1), ', '));
nexttile;  ph = linspace(0, 2*pi, 200);
for k = 1:5
    p = polarisation(E{k,2});  L = cellfun(@(a) polarisationLoss(E{k,2}, a), E(1:4,2));
    fprintf('%-16s %12.3f %10.1f %8s | %s\n', E{k,1}, p.axialRatio, p.tilt, p.sense, num2str(L.', '%8.3f'));
    e = real(E{k,2}*exp(1i*ph))/norm(E{k,2});  plot(e(1,:), e(2,:), 'Color', hue(k,:), 'DisplayName', E{k,1});
end
axis equal;  xlim([-1.1 1.1]);  ylim([-1.1 1.1]);  xlabel('E_x (relative)');  ylabel('E_y (relative)');  title('Polarisation ellipses');  legend('Location', 'southoutside', 'NumColumns', 2);
nexttile;  R = logspace(1, 5, 100);  f = [100e6 2.4e9 10e9];
for k = 1:3, plot(R, dB(friis(1, 1.64, 1.64, f(k), R)*1e3), 'Color', hue(k,:), 'DisplayName', sprintf('%g GHz', f(k)/1e9)); end
set(gca, 'XScale', 'log');  xlabel('Distance (m)');  ylabel('Received power (dBm)');  title('Two half-wave dipoles, 1 W');  legend;
exportFigure(fig, root, '07_coupling_polarisation_link.png');
fprintf('Link 2.4 GHz, 1 km, 0.1 W, gains 2.15 and 8 dBi: %.2f dBm; receiving antenna circular: %.2f dBm\n', dB(1e3*friis(0.1, 1.64, 10^0.8, 2.4e9, 1e3)), dB(1e3*friis(0.1, 1.64, 10^0.8, 2.4e9, 1e3, 0.5)));

%% 9. Microstrip patch
fprintf('\n--- 9. Rectangular patch, transmission-line and cavity model ---\n');
fprintf('%-26s %8s %8s %8s %8s %9s %8s %8s %8s\n', 'Design', 'W mm', 'L mm', 'eff', 'dL mm', 'edge ohm', 'y0 mm', 'D dBi', 'BW %');
des = {'10 GHz, 2.2, 1.588 mm', 10e9, 2.2, 1.588e-3; '2.45 GHz, 2.2, 1.588 mm', 2.45e9, 2.2, 1.588e-3; '2.45 GHz, FR4 4.4, 1.6 mm', 2.45e9, 4.4, 1.6e-3; '5.8 GHz, 2.2, 0.787 mm', 5.8e9, 2.2, 0.787e-3};
for k = 1:4
    p = patchDesign(des{k,2}, des{k,3}, des{k,4});  fprintf('%-26s %8.2f %8.2f %8.3f %8.3f %9.1f %8.2f %8.2f %8.2f\n', des{k,1}, 1e3*p.W, 1e3*p.L, p.eff, 1e3*p.dL, p.edge, 1e3*p.y0, dB(p.D), 100*p.bandwidth);
end
p = patchDesign(2.45e9, 2.2, 1.588e-3);
file = fullfile(root, 'results', 'patch_moment_reference.csv');              % stored output of patchReference.m
if isfile(file)
    r = readtable(file);  f0 = interp1(r.X_ohm, r.f_GHz, 0);  R0 = interp1(r.f_GHz, r.R_ohm, f0);
    fprintf('Stored method-of-moments run, 2.45 GHz design, feed at L/4: resonance %.3f GHz (%.1f %%), R = %.1f ohm (model %.1f), D = %.2f dBi (model %.2f)\n', ...
        f0, 100*(f0/2.45 - 1), R0, p.edge*cos(pi/4)^2, r.D_normal_dBi(1), dB(p.D));
end
fig = newFigure('Patch', [1200 460]);
tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(tl, 1);  y = 1e3*[p.L p.W p.y0];  g = 1.5;  w = 4.9;                  % strip width drawn only
rectangle(ax, 'Position', [-15 -15 y(1)+30 y(2)+30], 'FaceColor', [0.93 0.95 0.9]);  rectangle(ax, 'Position', [0 0 y(1) y(2)], 'FaceColor', hue(1,:), 'EdgeColor', 'none');
rectangle(ax, 'Position', [0 y(2)/2-w/2-g y(3) w+2*g], 'FaceColor', [0.93 0.95 0.9], 'EdgeColor', 'none');  rectangle(ax, 'Position', [-15 y(2)/2-w/2 y(3)+15 w], 'FaceColor', hue(2,:), 'EdgeColor', 'none');
text(ax, y(1)/2, -6, sprintf('L = %.1f mm', y(1)), 'HorizontalAlignment', 'center');  text(ax, y(1)+3, y(2)/2, sprintf('W = %.1f mm', y(2)), 'Rotation', 90, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, y(3)+1.5, y(2)/2, sprintf('inset %.1f mm', y(3)), 'Color', 'w');  axis(ax, 'equal');  axis(ax, 'off');  title(ax, '2.45 GHz, \epsilon_r = 2.2, h = 1.588 mm');
cut = @(g) (abs(full) < pi/2 | full > 3*pi/2).*g(full).^2;
drawPolar(tl, 2, full, [cut(p.E); cut(p.H)], 'labels', {'E-plane', 'H-plane'}, 'title', 'Patch pattern (infinite ground)');
draw3d(nexttile(tl, 3), p.U, 'top', pi/2, 'title', 'Patch in 3D');
exportFigure(fig, root, '08_patch.png');
clear logCleaner
