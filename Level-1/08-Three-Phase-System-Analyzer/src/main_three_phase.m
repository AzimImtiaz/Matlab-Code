%MAIN_THREE_PHASE Project 08: star, delta, balanced and unbalanced systems.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'three_phase_results.txt');
c = portfolioColours();
deg = @(z) rad2deg(angle(z));
VL = 400; f = 50; Z = 10 + 7.5j;
Vph = phaseVoltages(VL);
Vll = lineVoltages(Vph);
fprintf('PROJECT 08: THREE-PHASE AC SYSTEM ANALYZER\n');
fprintf('Supply: 400 V RMS line-to-line, 50 Hz, sequence abc\n');

%% 1. Voltages
fprintf('\n--- 1. Phase and line voltages ---\n');
names = {'Va','Vb','Vc','Vab','Vbc','Vca'}; all6 = [Vph; Vll];
for k = 1:6
    fprintf('%-4s %9.4f V at %8.3f deg\n', names{k}, abs(all6(k)), deg(all6(k)));
end
fprintf('|Vab|/|Va| = %.6f (sqrt(3) = %.6f), Vab leads Va by %.3f deg\n', abs(Vll(1)/Vph(1)), sqrt(3), deg(Vll(1)/Vph(1)));
t = linspace(0, 40e-3, 1001);
wave = @(X) sqrt(2)*abs(X).*cos(2*pi*f*t + angle(X));
fig = newFigure('Waveforms', [900 640]);
subplot(2,1,1); plot(1e3*t, wave(Vph)); plot(1e3*t, sum(wave(Vph), 1), 'k--', 'LineWidth', 1);
ylabel('Voltage (V)'); ylim([-600 600]); title('Phase voltages: 325 V peak, and their sum is always zero');
legend('v_a', 'v_b', 'v_c', 'Sum', 'Orientation', 'horizontal', 'Location', 'south');
subplot(2,1,2); plot(1e3*t, wave(Vll));
xlabel('Time (ms)'); ylabel('Voltage (V)'); ylim([-1000 700]); title('Line voltages: 566 V peak');
legend('v_{ab}', 'v_{bc}', 'v_{ca}', 'Orientation', 'horizontal', 'Location', 'south');
exportFigure(fig, root, '01_waveforms.png');

%% 2. Balanced star and delta with the same impedance
star = solveStar(Vph, Z*[1;1;1]);
delta = solveDelta(Vph, Z*[1;1;1]);
fprintf('\n--- 2. Balanced load, Z = 10 + j7.5 ohm per phase ---\n');
fprintf('%-26s %14s %14s\n', '', 'Star', 'Delta');
row = @(name, a, b) fprintf('%-26s %14.4f %14.4f\n', name, a, b);
row('Load phase voltage (V)', abs(star.phaseVoltage(1)), abs(delta.phaseVoltage(1)));
row('Load phase current (A)', abs(star.phaseCurrent(1)), abs(delta.phaseCurrent(1)));
row('Line current (A)', abs(star.lineCurrent(1)), abs(delta.lineCurrent(1)));
row('Active power P (W)', real(star.S), real(delta.S));
row('Reactive power Q (var)', imag(star.S), imag(delta.S));
row('Apparent power S (VA)', abs(star.S), abs(delta.S));
row('Power factor', real(star.S)/abs(star.S), real(delta.S)/abs(delta.S));
row('sqrt(3)*VL*IL*pf (W)', sqrt(3)*VL*abs(star.lineCurrent(1))*0.8, sqrt(3)*VL*abs(delta.lineCurrent(1))*0.8);
fprintf('Delta/star power ratio: %.6f\n', real(delta.S)/real(star.S));
eqStar = solveStar(Vph, Z/3*[1;1;1]);
fprintf('Star of Z/3 draws the same line current as delta of Z: difference %.2e A\n', max(abs(eqStar.lineCurrent - delta.lineCurrent)));
fig = newFigure('Balanced phasors', [1050 560]);
plotPhasors(subplot(1,2,1), [Vph; Vll], {'V_a','V_b','V_c','V_{ab}','V_{bc}','V_{ca}'}, 'V'); title('Source voltages');
plotPhasors(subplot(1,2,2), [delta.phaseCurrent; delta.lineCurrent], {'I_{ab}','I_{bc}','I_{ca}','I_a','I_b','I_c'}, 'A'); title('Delta load: I_a lags I_{ab} by 30\circ');
exportFigure(fig, root, '02_balanced_phasors.png');
fig = newFigure('Star and delta', [900 380]);
subplot(1,3,1); compareBars([abs(star.phaseVoltage(1)) abs(delta.phaseVoltage(1))], 'Phase voltage (V)', '%.1f', c);
subplot(1,3,2); compareBars([abs(star.lineCurrent(1)) abs(delta.lineCurrent(1))], 'Line current (A)', '%.2f', c);
subplot(1,3,3); compareBars([real(star.S) real(delta.S)]/1e3, 'Active power (kW)', '%.2f', c);
sgtitle('Same impedance: delta takes three times the line current and power', 'FontSize', 12);
exportFigure(fig, root, '03_star_vs_delta.png');

%% 3. Unbalanced star load
Zu = [10; 20; 10+10j];
four = solveStar(Vph, Zu, 0);
three = solveStar(Vph, Zu, Inf);
fprintf('\n--- 3. Unbalanced star: Za = 10, Zb = 20, Zc = 10 + j10 ohm ---\n');
fprintf('%-28s %16s %16s\n', '', 'With neutral', 'No neutral');
rows = {'|Van| at load (V)', 1; '|Vbn| at load (V)', 2; '|Vcn| at load (V)', 3};
for k = 1:3
    fprintf('%-28s %16.4f %16.4f\n', rows{k,1}, abs(four.phaseVoltage(k)), abs(three.phaseVoltage(k)));
end
for k = 1:3
    fprintf('%-28s %16.4f %16.4f\n', ['|I' char('a'+k-1) '| (A)'], abs(four.lineCurrent(k)), abs(three.lineCurrent(k)));
end
fprintf('%-28s %16.4f %16.4f\n', 'Neutral current (A)', abs(four.neutralCurrent), abs(three.neutralCurrent));
fprintf('%-28s %16.4f %16.4f\n', 'Star-point voltage (V)', abs(four.Vn), abs(three.Vn));
fprintf('%-28s %16.4f %16.4f\n', 'Active power (W)', real(four.S), real(three.S));
[Pw, W1, W2] = twoWattmeter(Vph, three.lineCurrent);
fprintf('Two-wattmeter check without neutral: %.4f + %.4f = %.4f W\n', W1, W2, Pw);
fig = newFigure('Unbalanced', [1050 560]);
plotPhasors(subplot(1,2,1), [four.lineCurrent; four.neutralCurrent], {'I_a','I_b','I_c','I_n'}, 'A'); title('With neutral: currents');
plotPhasors(subplot(1,2,2), [three.phaseVoltage; three.Vn], {'V_{an}','V_{bn}','V_{cn}','V_n'}, 'V'); title('No neutral: load voltages');
exportFigure(fig, root, '04_unbalanced_phasors.png');

%% 4. Unbalanced delta load
du = solveDelta(Vph, [10; 20; 10+10j]);
fprintf('\n--- 4. Unbalanced delta with the same three impedances ---\n');
fprintf('Phase currents: %.4f, %.4f, %.4f A\n', abs(du.phaseCurrent));
fprintf('Line currents:  %.4f, %.4f, %.4f A (sum of phasors %.1e A)\n', abs(du.lineCurrent), abs(sum(du.lineCurrent)));
fprintf('P from phases %.4f W, two-wattmeter method %.4f W\n', real(du.S), twoWattmeter(Vph, du.lineCurrent));

%% 5. Instantaneous power
pTotal = @(s) sum(wave(s.phaseVoltage) .* wave(s.phaseCurrent), 1);
pb = pTotal(star); pu = pTotal(four);
fprintf('\n--- 5. Instantaneous total power ---\n');
fprintf('Balanced star:   %.4f to %.4f W (P = %.4f W)\n', min(pb), max(pb), real(star.S));
fprintf('Unbalanced star: %.4f to %.4f W (P = %.4f W)\n', min(pu), max(pu), real(four.S));
fig = newFigure('Instantaneous power', [800 420]);
plot(1e3*t, pb/1e3, 1e3*t, pu/1e3); ylim([0 18]);
xlabel('Time (ms)'); ylabel('Total power (kW)'); title('A balanced load draws constant power');
legend('Balanced star', 'Unbalanced star with neutral', 'Location', 'southeast');
exportFigure(fig, root, '05_instantaneous_power.png');
clear logCleaner

function compareBars(values, label, format, c)
b = bar(values, 0.55, 'FaceColor', 'flat', 'EdgeColor', 'none');
b.CData = c(1:2,:);
text(1:2, values, compose(format, values), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
set(gca, 'XTick', 1:2, 'XTickLabel', {'Star', 'Delta'}, 'XGrid', 'off');
ylabel(label); ylim([0 1.15*max(values)]);
end
