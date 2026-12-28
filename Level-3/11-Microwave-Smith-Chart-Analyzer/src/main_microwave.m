%MAIN_MICROWAVE Level-3 Project 11: transmission lines, Smith chart, matching.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'microwave_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];  j2 = 2i*pi;  Z0 = 50;
fprintf('LEVEL-3 PROJECT 11: MICROWAVE AND SMITH CHART ANALYZER\n');

%% 1. Line constants
fprintf('\n--- 1. Line constants of two real lines ---\n');
coax = struct('a', 0.46e-3, 'b', 1.49e-3, 'er', 2.08, 'tand', 0.0004, 'sigma', 5.8e7);
h = 0.508e-3;  strip = struct('w', microstripWidth(50, 3.66, h), 'h', h, 'er', 3.66, 'tand', 0.004, 'sigma', 5.8e7);
fprintf('Microstrip for 50 ohm on er = 3.66, h = 0.508 mm: width %.3f mm\n', 1e3*strip.w);
fprintf('%-12s %8s %10s %10s %10s %10s %18s %9s %10s\n', 'Line', 'f GHz', 'R ohm/m', 'L nH/m', 'G mS/m', 'C pF/m', 'Z0 ohm', 'dB/m', 'lambda mm');
kind = {'coax', 'microstrip'};  data = {coax, strip};  f = logspace(6, 10.3, 200);
fig = newFigure('Line constants', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');  ax = [nexttile nexttile nexttile];
for k = 1:2
    for f0 = [0.1e9 1e9 10e9]
        r = lineConstants(kind{k}, data{k}, f0);
        fprintf('%-12s %8.1f %10.3f %10.1f %10.3f %10.1f %9.3f %+7.3fj %9.3f %10.2f\n', kind{k}, f0/1e9, r.R, 1e9*r.L, 1e3*r.G, 1e12*r.C, real(r.Z0), imag(r.Z0), r.loss, 1e3*r.wavelength);
    end
    r = lineConstants(kind{k}, data{k}, f);
    plot(ax(1), f/1e9, real(r.Z0), 'Color', hue(k,:), 'DisplayName', [kind{k} ', real part']);  plot(ax(1), f/1e9, imag(r.Z0), '--', 'Color', hue(k,:), 'DisplayName', [kind{k} ', imaginary part']);
    plot(ax(2), f/1e9, r.loss, 'Color', hue(k,:), 'DisplayName', kind{k});
end
r = lineConstants('coax', coax, f);
plot(ax(3), f/1e9, 100*(r.R/2./real(r.Z0)*8.686)./r.loss, 'Color', hue(1,:), 'DisplayName', 'conductor');  plot(ax(3), f/1e9, 100*(r.G.*real(r.Z0)/2*8.686)./r.loss, 'Color', hue(3,:), 'DisplayName', 'dielectric');
set(ax, 'XScale', 'log');  set(ax(2), 'YScale', 'log');  xlabel(ax, 'Frequency (GHz)');  ylabel(ax(1), 'Z_0 (\Omega)');  ylabel(ax(2), 'Attenuation (dB/m)');  ylabel(ax(3), 'Share of the loss (%)');
title(ax(1), 'Characteristic impedance');  title(ax(2), 'Attenuation');  title(ax(3), 'Coax: origin of the loss');  legend(ax(1), 'Location', 'east');  legend(ax(2), 'Location', 'northwest');  legend(ax(3), 'Location', 'east');
exportFigure(fig, root, '01_line_constants.png');

%% 2. Reflection for different loads
fprintf('\n--- 2. Loads on a 50 ohm line ---\n');
loads = {'matched', 50; '100 ohm', 100; '25 ohm', 25; '100 + 50j', 100+50i; '30 - 40j', 30-40i; 'short', 0; 'open', Inf};
fprintf('%-10s %18s %8s %12s %12s %10s %10s\n', 'Load', 'Gamma', 'VSWR', 'return dB', 'absorbed', 'V max at', 'V min at');
for k = 1:7
    r = reflection(loads{k,2}, Z0);  g = r.gamma;
    fprintf('%-10s %8.3f at %4.0f deg %8.3f %12.2f %10.1f %% %8.3f l %8.3f l\n', loads{k,1}, abs(g), rad2deg(angle(g)), r.vswr, r.returnLoss, 100*r.absorbed, r.zmax, r.zmin);
end
fig = newFigure('Standing waves', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
z = linspace(0, 1.25, 1000);  ax1 = nexttile;  ax2 = nexttile;  pick = [1 2 4 6];
for k = 1:4, [V, ~] = standingWave(z, loads{pick(k),2}, Z0, j2);  plot(ax1, z, abs(V), 'Color', hue(k,:), 'DisplayName', loads{pick(k),1}); end
z = linspace(0, 5, 3000);  [V, I] = standingWave(z, 0, Z0, 0.12 + j2);  plot(ax2, z, abs(V), 'Color', hue(1,:), 'DisplayName', '|V|');  plot(ax2, z, abs(I)*Z0, 'Color', hue(2,:), 'DisplayName', '|I| Z_0');
set([ax1 ax2], 'XDir', 'reverse');  xlabel([ax1 ax2], 'Distance from the load (wavelengths)');  ylabel(ax1, '|V| / |V^+|');  ylabel(ax2, 'Relative amplitude');
title(ax1, 'Lossless line, load at the right');  title(ax2, 'Lossy line with a short circuit');  legend(ax1, 'Location', 'southwest');  legend(ax2, 'Location', 'northeast');
exportFigure(fig, root, '02_standing_waves.png');

%% 3. Smith chart
fprintf('\n--- 3. Impedance along a line, load 100 + 50j ohm ---\n');
d = [0 0.0625 0.125 0.1875 0.25 0.375 0.5];  Zi = inputImpedance(100+50i, Z0, j2*d);
fprintf('  d = %.4f lambda: Z = %7.2f %+7.2fj ohm\n', [d; real(Zi); imag(Zi)]);
fig = newFigure('Smith chart', [1200 640]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = drawSmith(nexttile(tl));  gl = @(Z) reflection(Z, Z0).gamma;
for k = 2:5
    g = gl(loads{k,2});  plot(ax, real(g), imag(g), 'o', 'MarkerFaceColor', hue(k,:), 'Color', hue(k,:), 'DisplayName', loads{k,1});
    c = abs(g)*exp(1i*linspace(0, 2*pi, 200));  if k ~= 3, plot(ax, real(c), imag(c), '--', 'Color', hue(k,:), 'LineWidth', 0.9, 'DisplayName', sprintf('VSWR = %.2f', reflection(loads{k,2}, Z0).vswr)); end
end
g = gl(inputImpedance(100+50i, Z0, j2*linspace(0, 0.125, 50)));  plot(ax, real(g), imag(g), 'Color', hue(4,:), 'LineWidth', 2.5, 'DisplayName', '\lambda/8 towards the generator');
title(ax, 'Loads, VSWR circles and movement');  legend(ax, 'Location', 'southoutside', 'NumColumns', 3);
ax = drawSmith(nexttile(tl));  fr = linspace(0.5e9, 5e9, 400);  w = 2*pi*fr;
sweeps = {'R-L-C series: 25 \Omega, 2 nH, 2 pF', 25 + 1i*w*2e-9 + 1./(1i*w*2e-12); 'the same behind 20 mm of coax', []; '50 \Omega with 1 pF in parallel', 1./(1/50 + 1i*w*1e-12)};
r = lineConstants('coax', coax, fr);  sweeps{2,2} = inputImpedance(sweeps{1,2}, r.Z0, r.gamma*0.02);
for k = 1:3, g = gl(sweeps{k,2});  plot(ax, real(g), imag(g), 'Color', hue(k,:), 'LineWidth', 1.8, 'DisplayName', sweeps{k,1});  plot(ax, real(g(1)), imag(g(1)), 'o', 'Color', hue(k,:), 'MarkerFaceColor', 'w', 'HandleVisibility', 'off'); end
title(ax, 'Frequency sweep 0.5-5 GHz (circle = 0.5 GHz)');  legend(ax, 'Location', 'southoutside');
exportFigure(fig, root, '03_smith_chart.png');

%% 4. Quarter-wave transformers
fprintf('\n--- 4. Quarter-wave transformers, 100 ohm load on 50 ohm, limit |Gamma| = 0.05 ---\n');
fig = newFigure('Quarter-wave', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  x = linspace(0, 2, 2001);
sets = {'1 section', quarterWave(100, 50); '2 sections, binomial', quarterWave(100, 50, 2); '3 sections, binomial', quarterWave(100, 50, 3); '3 sections, Chebyshev', quarterWave(100, 50, 3, 0.05)};
nexttile;  plot(x, ones(size(x))/3, ':', 'Color', grey, 'DisplayName', 'no transformer');
for k = 1:4
    q = sets{k,2};  g = abs(q.gamma(x));  plot(x, g, 'Color', hue(k,:), 'DisplayName', sets{k,1});
    in = g <= 0.05*1.0001;  low = find(~in & x < 1, 1, 'last');  B = 2*(1 - x(low+1));
    fprintf('%-24s Z = %-24s bandwidth: theory %5.1f %%, found %5.1f %%\n', sets{k,1}, num2str(q.Z, '%.2f  '), 100*q.bandwidth(0.05), 100*B);
end
yline(0.05, '--', 'Color', grey, 'HandleVisibility', 'off');  xlabel('Relative frequency f / f_0');  ylabel('|\Gamma|');  title('100 \Omega to 50 \Omega');  legend('Location', 'southeast');  ylim([0 0.4]);
nexttile;  ratio = [2 4 10];
for k = 1:3, plot(x, abs(quarterWave(50*ratio(k), 50).gamma(x)), 'Color', hue(k,:), 'DisplayName', sprintf('Z_L / Z_0 = %d', ratio(k))); end
xlabel('Relative frequency f / f_0');  ylabel('|\Gamma|');  title('One section: large ratio, small bandwidth');  legend('Location', 'southeast');
exportFigure(fig, root, '04_quarter_wave.png');

%% 5. Single stub (Pozar, Example 5.2)
fprintf('\n--- 5. Single-stub matching of 60 - 80j ohm to 50 ohm ---\n');
ZL = 60 - 80i;  f0 = 2e9;  C = -1/(2*pi*f0*imag(ZL));  load_ = @(x) 60 + 1./(1i*2*pi*f0*x*C);          % series R-C at 2 GHz
kinds = {'shunt', 'series'};
for m = 1:2, s = singleStub(ZL, Z0, kinds{m});  for k = 1:2, fprintf('%-7s stub, solution %d: d = %.4f, open stub %.4f, shorted stub %.4f wavelengths\n', kinds{m}, k, s.d(k), s.open(k), s.short(k)); end, end
s = singleStub(ZL, Z0);  x = linspace(0.5, 1.5, 1001);
fig = newFigure('Single stub', [1200 600]);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = drawSmith(nexttile(tl), 'admittance', true);  y = @(d) Z0./inputImpedance(ZL, Z0, j2*d);  gy = @(y) (1 - y)./(1 + y);
for k = 1:2
    g = gy(y(linspace(0, s.d(k), 100)));  plot(ax, real(g), imag(g), 'Color', hue(k,:), 'LineWidth', 2, 'DisplayName', sprintf('solution %d: line, then stub', k));
    yd = y(s.d(k));  g = gy(real(yd) + 1i*linspace(imag(yd), 0, 60));  plot(ax, real(g), imag(g), '--', 'Color', hue(k,:), 'LineWidth', 2, 'HandleVisibility', 'off');
end
g = gy(y(0));  plot(ax, real(g), imag(g), 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'load');  plot(ax, 0, 0, 'k+', 'MarkerSize', 12, 'LineWidth', 1.5, 'DisplayName', 'matched');
title(ax, 'Admittance chart: solid = line, dashed = stub');  legend(ax, 'Location', 'southoutside', 'NumColumns', 2);
nexttile;  ends = {'open', 'short'};  n = 0;
for k = 1:2, for m = 1:2 %#ok<ALIGN>
    n = n + 1;  g = abs(stubReflection(s, k, ends{m}, x, load_));  B = nnz(g < 0.2)/numel(x);
    plot(f0*x/1e9, 20*log10(max(g, 1e-3)), 'Color', hue(n,:), 'DisplayName', sprintf('solution %d, %s stub', k, ends{m}));  fprintf('Solution %d, %-5s stub: bandwidth for |Gamma| < 0.2 is %.1f %%\n', k, ends{m}, 100*B);
end, end
plot(f0*x/1e9, 20*log10(abs(gl(load_(x)))), ':', 'Color', grey, 'DisplayName', 'unmatched');
ylim([-50 0]);  xlabel('Frequency (GHz)');  ylabel('|\Gamma| (dB)');  title('Short lengths give the larger bandwidth');  legend('Location', 'southeast');
exportFigure(fig, root, '05_single_stub.png');

%% 6. Other matching networks
fprintf('\n--- 6. Double stub and L-section for the same load ---\n');
t = doubleStub(ZL, Z0, 0.125);  for k = 1:2, fprintf('Double stub, spacing lambda/8, solution %d: b1 = %+.3f, b2 = %+.3f, open stubs %.4f and %.4f wavelengths\n', k, t.B1(k), t.B2(k), t.open1(k), t.open2(k)); end
try doubleStub(10, Z0, 0.125); catch e, fprintf('Load 10 ohm: %s\n', e.message); end
l = lMatch(200 - 100i, 100);  w = 2*pi*500e6;
fprintf('L-section for 200 - 100j on 100 ohm at 500 MHz (%s):\n', l.order);
for k = 1:2, fprintf('  solution %d: B = %+.5f S (%s), X = %+.2f ohm (%s)\n', k, l.B(k), part(l.B(k), w, true), l.X(k), part(l.X(k), w, false)); end

%% 7. Mismatch and loss
fprintf('\n--- 7. Loss hides a bad load ---\n');
fprintf('%-12s %14s %14s %16s %16s\n', 'Line loss', 'VSWR at load', 'VSWR at input', 'matched loss dB', 'total loss dB');
g = 0.5;  A = [0 1 3 10];
for a = A
    gi = g*10^(-a/10);  total = a + 10*log10((1 - gi^2)/(1 - g^2));  fprintf('%6.0f dB    %14.2f %14.2f %16.2f %16.2f\n', a, (1+g)/(1-g), (1+gi)/(1-gi), a, total);
end
fig = newFigure('Loss and transients', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  a = linspace(0, 15, 100);  G = [1/3 0.5 0.8];
for k = 1:3, gi = G(k)*10.^(-a/10);  plot(a, (1 + gi)./(1 - gi), 'Color', hue(k,:), 'DisplayName', sprintf('VSWR %.0f at the load', (1+G(k))/(1-G(k)))); end
xlabel('One-way line loss (dB)');  ylabel('VSWR at the input');  title('A long cable looks well matched');  legend;

%% 8. Step on a line
fprintf('\n--- 8. Step of 5 V, source 25 ohm, line 50 ohm, delay 2 ns ---\n');
T = 2e-9;  t = linspace(0, 24e-9, 2401);  RL = [50 200 Inf];  ax = nexttile;
for k = 1:3
    b = bounce(5, 25, 50, RL(k), T, t, 1);  final = 5*RL(k)/(RL(k) + 25);  if isinf(RL(k)), final = 5; end
    fprintf('RL = %5g ohm: first arrival %.3f V, after 24 ns %.3f V, DC value %.3f V, largest %.3f V\n', RL(k), b.V(1, find(t >= 1.001*T, 1)), b.V(1,end), final, max(b.V));
    plot(ax, 1e9*t, b.V, 'Color', hue(k,:), 'DisplayName', sprintf('R_L = %g \\Omega', RL(k)));
end
xlabel(ax, 'Time (ns)');  ylabel(ax, 'Load voltage (V)');  title(ax, 'Ringing at the load, source 25 \Omega');  legend(ax, 'Location', 'southeast');
ax = nexttile;  b = bounce(5, 25, 50, 200, T, t, 0);
for k = 1:6, r = b.waves(k,:);  e = [0 1];  if r(3) < 0, e = [1 0]; end, plot(ax, e, 1e9*(r(1) + [0 T]), 'Color', hue(1 + (r(3) < 0),:), 'HandleVisibility', 'off');  text(ax, 0.5, 1e9*(r(1) + T/2) - 0.35, sprintf('%+.3f V', r(2)), 'HorizontalAlignment', 'center', 'FontSize', 8); end
set(ax, 'YDir', 'reverse');  xlabel(ax, 'Position (0 = source, 1 = load)');  ylabel(ax, 'Time (ns)');  title(ax, 'Bounce diagram, R_L = 200 \Omega');
exportFigure(fig, root, '06_loss_and_transients.png');
clear logCleaner

function s = part(v, w, shunt)
%PART  Lumped element for a susceptance (shunt) or reactance.
if shunt == (v > 0), if shunt, c = v/w; else, c = -1/(v*w); end, s = sprintf('C = %.2f pF', 1e12*c);
else, if shunt, l = -1/(v*w); else, l = v/w; end, s = sprintf('L = %.2f nH', 1e9*l); end
end
