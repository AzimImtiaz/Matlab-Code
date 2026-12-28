%MAIN_AC_ANALYZER Project 03: phasors, power, resonance and power factor.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', 'common'));
logCleaner = startLog(root, 'ac_analyzer_results.txt');
c = portfolioColours();
deg = @(z) rad2deg(angle(z));
fprintf('PROJECT 03: AC CIRCUIT AND POWER FACTOR ANALYZER\n');

%% 1. Series RLC at 50 Hz
V = 230; f = 50; R = 30; L = 0.2; C = 100e-6;
Z = seriesImpedance(R, L, C, f);
I = V / Z;
p = acPower(V, I);
T = 1/f; n = 2000; t = (0:n-1)*T/n;
v = sinusoid(V, f, t); i = sinusoid(I, f, t);
fprintf('\n--- 1. Series RLC: 230 V RMS, 50 Hz, R = 30 ohm, L = 0.2 H, C = 100 uF ---\n');
fprintf('XL = %.4f ohm, XC = %.4f ohm\n', 2*pi*f*L, 1/(2*pi*f*C));
fprintf('Z = %.4f %+.4fj ohm = %.4f ohm at %.3f deg\n', real(Z), imag(Z), abs(Z), deg(Z));
fprintf('I = %.4f A RMS at %.3f deg\n', abs(I), deg(I));
fprintf('Peak voltage %.3f V, RMS from samples %.3f V\n', max(v), waveformRms(v));
fprintf('P = %.3f W, Q = %.3f var, S = %.3f VA, pf = %.4f %s\n', p.P, p.Q, p.apparent, p.pf, p.direction);
fprintf('Check: I^2*R = %.3f W, average of v(t)*i(t) = %.3f W\n', abs(I)^2*R, mean(v.*i));
drops = I * [R, 1j*2*pi*f*L, 1/(1j*2*pi*f*C)];
fprintf('|VR| = %.3f V, |VL| = %.3f V, |VC| = %.3f V, phasor sum = %.3f V\n', abs(drops), abs(sum(drops)));

fig = newFigure('Waveforms', [900 760]);
subplot(3,1,1); plot(1e3*t, v); yline([V -V], 'k:');
text(10, V + 45, 'RMS level (230 V)', 'HorizontalAlignment', 'center'); ylabel('Voltage (V)'); title('Supply voltage'); ylim([-400 400]);
subplot(3,1,2); plot(1e3*t, i, 'Color', c(2,:)); ylabel('Current (A)');
title(sprintf('Current lags the voltage by %.1f%s', -deg(I), char(176)));
subplot(3,1,3); plot(1e3*t, v.*i, 'Color', c(3,:)); yline(p.P, 'k--'); ylim([-600 2400]);
xlabel('Time (ms)'); ylabel('Power (W)'); title(sprintf('Instantaneous power pulses at 100 Hz about its average, P = %.0f W (dashed)', p.P));
exportFigure(fig, root, '01_waveforms_and_power.png');

fig = newFigure('Phasors', [1000 560]);
plotPhasors(subplot(1,2,1), [V drops], {'V_s','V_R','V_L','V_C'}, 'V'); title('Voltage phasors (KVL)');
plotPhasors(subplot(1,2,2), [p.P 1j*p.Q p.S], {'P','jQ','S'}, 'VA'); title('Power triangle');
exportFigure(fig, root, '02_phasor_diagrams.png');

%% 2. Parallel RLC at 50 Hz
R2 = 100; L2 = 0.2; C2 = 20e-6;
Zp = parallelImpedance(R2, L2, C2, f);
branch = V ./ [R2, 1j*2*pi*f*L2, 1/(1j*2*pi*f*C2)];
pp = acPower(V, V/Zp);
fprintf('\n--- 2. Parallel RLC: R = 100 ohm, L = 0.2 H, C = 20 uF ---\n');
fprintf('Z = %.4f ohm at %.3f deg\n', abs(Zp), deg(Zp));
fprintf('|IR| = %.4f A, |IL| = %.4f A, |IC| = %.4f A\n', abs(branch));
fprintf('Total current = %.4f A from Z, %.4f A from KCL\n', abs(V/Zp), abs(sum(branch)));
fprintf('P = %.3f W, Q = %.3f var, pf = %.4f %s\n', pp.P, pp.Q, pp.pf, pp.direction);

%% 3. Resonance
Rs = 10; Lr = 10e-3; Cr = 1e-6; Rp = 1000;
s = resonance(Rs, Lr, Cr, 'series');
q = resonance(Rp, Lr, Cr, 'parallel');
fs = linspace(1000, 2500, 200001);
Is = abs(1 ./ seriesImpedance(Rs, Lr, Cr, fs));
Zq = abs(parallelImpedance(Rp, Lr, Cr, fs));
[s1, s2, sp] = measureBandwidth(fs, Is);
[p1, p2, pk] = measureBandwidth(fs, Zq);
fprintf('\n--- 3. Resonance: L = 10 mH, C = 1 uF ---\n');
fprintf('%-22s %10s %8s %10s %10s %10s\n', 'Case', 'f0 (Hz)', 'Q', 'f1 (Hz)', 'f2 (Hz)', 'BW (Hz)');
fprintf('%-22s %10.3f %8.3f %10.3f %10.3f %10.3f\n', 'Series, formula', s.f0, s.Q, s.f1, s.f2, s.BW);
fprintf('%-22s %10.3f %8.3f %10.3f %10.3f %10.3f\n', 'Series, from curve', sp, sp/(s2-s1), s1, s2, s2-s1);
fprintf('%-22s %10.3f %8.3f %10.3f %10.3f %10.3f\n', 'Parallel, formula', q.f0, q.Q, q.f1, q.f2, q.BW);
fprintf('%-22s %10.3f %8.3f %10.3f %10.3f %10.3f\n', 'Parallel, from curve', pk, pk/(p2-p1), p1, p2, p2-p1);
fig = newFigure('Resonance', [1000 420]);
subplot(1,2,1); hold on;
Rlist = [10 20 50];
for k = 1:3
    plot(fs, 1e3*abs(1 ./ seriesImpedance(Rlist(k), Lr, Cr, fs)), 'Color', c(k,:), ...
        'DisplayName', sprintf('R = %d \\Omega, Q = %.0f', Rlist(k), resonance(Rlist(k), Lr, Cr, 'series').Q));
end
plot([s.f1 s.f2], 1e3*max(Is)/sqrt(2)*[1 1], 'ko', 'MarkerSize', 6, 'DisplayName', 'Half-power points');
xlabel('Frequency (Hz)'); ylabel('Current for 1 V supply (mA)'); title('Series resonance: current peaks');
legend('Location', 'northeast');
subplot(1,2,2); plot(fs, Zq); plot([q.f1 q.f2], max(Zq)/sqrt(2)*[1 1], 'ko', 'MarkerSize', 6);
xlabel('Frequency (Hz)'); ylabel('|Z| (\Omega)'); title('Parallel resonance: impedance peaks');
legend('R = 1 k\Omega, Q = 10', 'Half-power points', 'Location', 'northeast');
exportFigure(fig, root, '03_resonance.png');

%% 4. The repository's existing 64 kHz filter designs
bp = resonance(64, 0.0254, 2.4347e-10, 'series');
bs = resonance(64, 0.01273, 4.8579e-10, 'series');
fprintf('\n--- 4. Existing 64 kHz filters in this repository ---\n');
fprintf('Band-pass: f0 = %.3f kHz, BW = %.2f Hz\n', bp.f0/1e3, bp.BW);
fprintf('Band-stop: f0 = %.3f kHz, BW = %.2f Hz\n', bs.f0/1e3, bs.BW);

%% 5. Power factor variation and correction
Pload = 2000; pfOld = 0.70; pfNew = 0.95;
[Cc, Qc] = correctionCapacitor(Pload, pfOld, pfNew, V, f);
Iold = Pload/(V*pfOld) * exp(-1j*acos(pfOld));
Icap = V * 1j*2*pi*f*Cc;
after = acPower(V, Iold + Icap);
fprintf('\n--- 5. Correcting 2 kW from pf 0.70 to 0.95 lagging ---\n');
fprintf('Qc = %.3f var, C = %.3f uF\n', Qc, 1e6*Cc);
fprintf('Supply current: %.4f A before, %.4f A after (%.2f %% lower)\n', abs(Iold), ...
    abs(Iold + Icap), 100*(1 - abs(Iold + Icap)/abs(Iold)));
fprintf('Recomputed from phasors: P = %.3f W, pf = %.4f %s\n', after.P, after.pf, after.direction);
fprintf('Line loss falls by %.2f %% (loss is proportional to I^2)\n', 100*(1 - (abs(Iold + Icap)/abs(Iold))^2));
Csweep = linspace(0, 250e-6, 501);
pfSweep = arrayfun(@(x) acPower(V, Iold + V*1j*2*pi*f*x).pf, Csweep);
Isweep = abs(Iold + V*1j*2*pi*f*Csweep);
fsweep = linspace(5, 200, 1000);
fig = newFigure('Power factor', [1100 380]);
subplot(1,3,1); plot(fsweep, cos(angle(seriesImpedance(R, L, C, fsweep))));
xline(resonance(R, L, C, 'series').f0, 'k:', 'f_0', 'LabelOrientation', 'horizontal');
xlabel('Frequency (Hz)'); ylabel('Power factor'); ylim([0 1.08]); title('Series RLC of section 1');
subplot(1,3,2); plot(1e6*Csweep, pfSweep); plot(1e6*Cc, pfNew, 'ko', 'MarkerFaceColor', c(2,:));
xlabel('Correction capacitor (\muF)'); ylabel('Power factor'); ylim([0.5 1.05]); title('Too much C lowers pf again');
subplot(1,3,3); plot(1e6*Csweep, Isweep); plot(1e6*Cc, abs(Iold + Icap), 'ko', 'MarkerFaceColor', c(2,:));
xlabel('Correction capacitor (\muF)'); ylabel('Supply current (A)'); title('Current is lowest at unity pf');
exportFigure(fig, root, '04_power_factor.png');
clear logCleaner
