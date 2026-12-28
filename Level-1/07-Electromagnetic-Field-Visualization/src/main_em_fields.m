%MAIN_EM_FIELDS Project 07: electric and magnetic field visualisation.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'em_field_results.txt');
c = portfolioColours();
fprintf('PROJECT 07: ELECTROMAGNETIC FIELD VISUALIZATION\n');
nC = 1e-9;

%% 1. Electric field maps with equipotential lines
[X, Y] = meshgrid(linspace(-0.1, 0.1, 201));
s = 1:10:201;                                     % thinner grid for arrows
cases = {'Single +1 nC', 1, [0 0 0]
         'Dipole: +1 nC and -1 nC', [1 -1], [-0.04 0 0; 0.04 0 0]
         'Two equal +1 nC charges', [1 1], [-0.04 0 0; 0.04 0 0]
         'Quadrupole', [1 -1 1 -1], [-0.04 -0.04 0; 0.04 -0.04 0; 0.04 0.04 0; -0.04 0.04 0]};
levels = [20 40 80 160 320 640 1280];
fig = newFigure('Electric fields', [950 900]);
for k = 1:4
    [Ex, Ey, ~, V] = pointChargeField(cases{k,2}*nC, cases{k,3}, X, Y, 0*X);
    E = hypot(Ex, Ey);
    subplot(2,2,k);
    contour(100*X, 100*Y, V, [-fliplr(levels) 0 levels], 'LineColor', [0.6 0.6 0.6]);
    quiver(100*X(s,s), 100*Y(s,s), Ex(s,s)./E(s,s), Ey(s,s)./E(s,s), 0.5, 'Color', c(1,:), 'LineWidth', 1);
    for n = 1:numel(cases{k,2})
        colour = c(2 + (cases{k,2}(n) < 0),:);
        plot(100*cases{k,3}(n,1), 100*cases{k,3}(n,2), 'o', 'MarkerSize', 13, 'MarkerFaceColor', colour, 'MarkerEdgeColor', 'w');
        sign = '+'; if cases{k,2}(n) < 0, sign = char(8722); end
        text(100*cases{k,3}(n,1), 100*cases{k,3}(n,2), sign, 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 12);
    end
    axis equal; xlim([-10 10]); ylim([-10 10]); grid off;
    xlabel('x (cm)'); ylabel('y (cm)'); title(cases{k,1});
end
sgtitle('Field direction (arrows) and equipotential lines (grey)', 'FontSize', 12);
exportFigure(fig, root, '01_electric_field_maps.png');

%% 2. Field strength against distance
r = logspace(-1, 1, 200);
E1 = pointChargeField(nC, [0 0 0], r, 0*r, 0*r);
d = 0.01;
E2 = pointChargeField([1 -1]*nC, [d/2 0 0; -d/2 0 0], r, 0*r, 0*r);
[~, Bw] = longWireField(10, r, 0*r);
slope = @(y) log(y(end)/y(end-20)) / log(r(end)/r(end-20));
fprintf('\n--- 2. How field strength falls with distance ---\n');
fprintf('Point charge 1 nC: E(1 m) = %.4f V/m, log-log slope %.4f (theory -2)\n', pointChargeField(nC,[0 0 0],1,0,0), slope(E1));
fprintf('Dipole, 1 cm apart: log-log slope %.4f (theory -3 far away)\n', slope(E2));
fprintf('Long wire, 10 A:   B(1 m) = %.4f uT, log-log slope %.4f (theory -1)\n', 1e6*2e-7*10, slope(Bw));
fig = newFigure('Distance', [1000 400]);
subplot(1,2,1); loglog(r, E1, r, E2); set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Distance (m)'); ylabel('Electric field (V/m)'); title('Electric field against distance');
legend('Point charge, slope -2', 'Dipole axis, slope -3', 'Location', 'southwest');
subplot(1,2,2); loglog(r, 1e6*Bw); set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Distance (m)'); ylabel('Magnetic field (\muT)'); title('Long wire, 10 A: slope -1');
exportFigure(fig, root, '02_field_vs_distance.png');

%% 3. Gauss's law: flux of E through a sphere
eps0 = 8.8541878128e-12;
flux = sphereFlux([1 -2 3]*nC, [0.01 0 0; -0.02 0.01 0; 0 0 0.03], 0.1);
outside = sphereFlux(nC, [0.3 0 0], 0.1);
fprintf('\n--- 3. Gauss''s law, sphere of radius 0.1 m ---\n');
fprintf('Charges +1, -2, +3 nC inside: flux = %.6f V m, Q/eps0 = %.6f V m\n', flux, 2*nC/eps0);
fprintf('One +1 nC charge outside:      flux = %.2e V m (theory 0)\n', outside);

%% 4. Three-dimensional dipole field
[X3, Y3, Z3] = meshgrid(linspace(-0.08, 0.08, 7));
[Ex, Ey, Ez] = pointChargeField([1 -1]*nC, [0 0 0.03; 0 0 -0.03], X3, Y3, Z3);
E = sqrt(Ex.^2 + Ey.^2 + Ez.^2);
fig = newFigure('3-D dipole', [650 600]);
quiver3(100*X3, 100*Y3, 100*Z3, Ex./E, Ey./E, Ez./E, 0.6, 'Color', c(1,:), 'LineWidth', 1);
plot3(0, 0, 3, 'o', 'MarkerSize', 13, 'MarkerFaceColor', c(2,:), 'MarkerEdgeColor', 'w');
plot3(0, 0, -3, 'o', 'MarkerSize', 13, 'MarkerFaceColor', c(3,:), 'MarkerEdgeColor', 'w');
view(35, 18); axis equal; xlabel('x (cm)'); ylabel('y (cm)'); zlabel('z (cm)');
title('3-D field direction of a dipole (orange +, aqua -)');
exportFigure(fig, root, '03_dipole_3d.png');

%% 5. Magnetic field around a wire
I = 10;
[Xw, Yw] = meshgrid(linspace(-0.05, 0.05, 16));
[Bx, By] = longWireField(I, Xw, Yw); Bm = hypot(Bx, By);
fig = newFigure('Wire', [560 540]);
[Xf, Yf] = meshgrid(linspace(-0.05, 0.05, 301));
[bx, by] = longWireField(I, Xf, Yf);
[h, hc] = contour(100*Xf, 100*Yf, 1e6*hypot(bx, by), [50 75 100 200 400], 'LineColor', [0.6 0.6 0.6]);
clabel(h, hc, 'FontSize', 8);
quiver(100*Xw, 100*Yw, Bx./Bm, By./Bm, 0.5, 'Color', c(1,:), 'LineWidth', 1.1);
plot(0, 0, 'o', 'MarkerSize', 13, 'MarkerFaceColor', c(2,:), 'MarkerEdgeColor', 'w'); plot(0, 0, 'k.', 'MarkerSize', 9);
axis equal; xlim([-5 5]); ylim([-5 5]); grid off; xlabel('x (cm)'); ylabel('y (cm)');
title({'10 A wire, current out of the page', 'Grey: lines of equal |B| in \muT'});
exportFigure(fig, root, '04_wire_magnetic_field.png');
a = 0.05; Lw = 2;
wire = [zeros(4001,2), linspace(-Lw/2, Lw/2, 4001).'];
Bn = biotSavart(wire, I, [a 0 0]);
finite = 4e-7*pi*I/(2*pi*a) * (Lw/2)/hypot(Lw/2, a);
fprintf('\n--- 4. Straight wire, 10 A, 5 cm away ---\n');
fprintf('Infinite wire: %.6f uT\n', 1e6*4e-7*pi*I/(2*pi*a));
fprintf('2 m wire: Biot-Savart %.6f uT, exact finite-wire formula %.6f uT\n', 1e6*Bn(2), 1e6*finite);

%% 6. Solenoid
radius = 0.02; len = 0.2; turns = 100; Is = 2;
coil = solenoidPath(radius, len, turns);
z = linspace(-0.2, 0.2, 81).';
Bax = biotSavart(coil, Is, [0*z 0*z z]);
Bth = solenoidAxisField(Is, radius, len, turns, z);
fprintf('\n--- 5. Solenoid: 100 turns, 20 cm long, 2 cm radius, 2 A ---\n');
fprintf('Ideal long solenoid mu0*n*I: %.6f mT\n', 1e3*4e-7*pi*turns/len*Is);
fprintf('Centre: Biot-Savart %.6f mT, finite-coil formula %.6f mT\n', 1e3*Bax(41,3), 1e3*solenoidAxisField(Is, radius, len, turns, 0));
fprintf('End:    Biot-Savart %.6f mT, finite-coil formula %.6f mT\n', 1e3*interp1(z, Bax(:,3), len/2), 1e3*solenoidAxisField(Is, radius, len, turns, len/2));
fprintf('Largest axis difference: %.3f %% of the centre field\n', 100*max(abs(Bax(:,3) - Bth))/max(Bth));
[Xs, Zs] = meshgrid(linspace(-0.06, 0.06, 18), linspace(-0.16, 0.16, 33));
Bs = biotSavart(coil, Is, [Xs(:), 0*Xs(:), Zs(:)]);
Bxs = reshape(Bs(:,1), size(Xs)); Bzs = reshape(Bs(:,3), size(Xs)); Bm = hypot(Bxs, Bzs);
fig = newFigure('Solenoid', [1200 560]);
subplot(2,2,1); plot3(100*coil(:,3), 100*coil(:,1), 100*coil(:,2), 'Color', c(2,:), 'LineWidth', 0.8);
view(-20, 20); axis equal; xlabel('z (cm)'); ylabel('x (cm)'); zlabel('y (cm)'); title('Coil geometry');
subplot(2,2,3); quiver(100*Zs, 100*Xs, Bzs./Bm, Bxs./Bm, 0.5, 'Color', c(1,:), 'LineWidth', 0.9);
plot([-10 10; -10 10].', [2 2; -2 -2].', 'Color', c(2,:), 'LineWidth', 2.5);
axis equal; grid off; xlim([-16 16]); ylim([-6.5 6.5]); xlabel('z (cm)'); ylabel('x (cm)'); title('Field direction (orange: windings)');
subplot(1,2,2); plot(100*z, 1e3*Bth); plot(100*z(1:4:end), 1e3*Bax(1:4:end,3), 'o', 'MarkerSize', 5);
yline(1e3*4e-7*pi*turns/len*Is, 'k--', '\mu_0nI', 'HandleVisibility', 'off'); ylim([0 1.45]);
xlabel('Axis position z (cm)'); ylabel('B_z (mT)'); title('Field on the axis'); legend('Formula', 'Biot-Savart', 'Location', 'south');
exportFigure(fig, root, '05_solenoid.png');
clear logCleaner
