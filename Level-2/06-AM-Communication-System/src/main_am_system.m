%MAIN_AM_SYSTEM Level-2 Project 06: AM, DSB and SSB, detectors and noise.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'am_results.txt');
hue = portfolioColours();  grey = 0.4*[1 1 1];
rng(237);                                       % repeatable noise
fprintf('LEVEL-2 PROJECT 06: AM COMMUNICATION SYSTEM\n');
p = systemParameters();
t = (0:0.1*p.fs-1)/p.fs;
m = testMessage(p, t);
types = {'AM', 'DSB', 'SSB'};

%% 1. Three modulation methods
fprintf('\n--- 1. Carrier %.0f kHz, message band %.1f kHz ---\n', p.fc/1e3, p.W/1e3);
fprintf('%-6s %16s %14s %22s\n', 'Type', 'Bandwidth (kHz)', 'Total power', 'Sideband power (%)');
fig = newFigure('Modulation', [1100 620]);
tiledlayout(fig, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
names = {'AM, \mu = 0.8', 'DSB, no carrier', 'SSB, upper sideband'};
for k = 1:3
    s = modulate(types{k}, m, t, p.fc, p.mu);
    [f, A] = amplitudeSpectrum(s, p.fs);
    side = 1 - (types{k} == "AM")*0.5/mean(s.^2);
    fprintf('%-6s %16.1f %14.3f %22.1f\n', types{k}, p.W/1e3*(2 - (k == 3)), mean(s.^2), 100*side);
    nexttile; plot(1e3*t, s, 'LineWidth', 0.6); xlim([0 5]); ylim([-2 2]); title(names{k});
    if k == 1, plot(1e3*t, 1 + p.mu*m); end
    ylabel('Amplitude'); if k == 3, xlabel('Time (ms)'); end
    nexttile; j = A > 1e-3; stem(f(j)/1e3, A(j), 'Marker', 'none', 'LineWidth', 2.5);
    xlim([16 24]); ylim([0 1.1]); title('Spectrum'); ylabel('Amplitude');
    if k == 3, xlabel('Frequency (kHz)'); end
end
exportFigure(fig, root, '01_modulation.png');

%% 2. Diode envelope detector, at the usual 455 kHz intermediate frequency
fi = 455e3;  fsd = 20*fi;  td = 0:1/fsd:3e-3;  fm = 1000;
env = 1 + p.mu*cos(2*pi*fm*td);
r = env.*cos(2*pi*fi*td);
limit = largestTimeConstant(fm, p.mu);
RC = limit*logspace(-2, 1, 31);
use = td > 1e-3;
err = arrayfun(@(q) rms(diodeDetector(r, 1/fsd, q) - env, use), RC);
[~, best] = min(err);
fprintf('\n--- 2. Diode detector, %d Hz tone ---\n', fm);
fprintf('Clipping limit RC = %.0f us, carrier period %.1f us\n', 1e6*limit, 1e6/fi);
fprintf('Smallest error %.1f %% at RC = %.0f us (%.2f x limit)\n', 100*err(best), 1e6*RC(best), RC(best)/limit);
fprintf('For the full %.1f kHz band the limit is %.0f us\n', p.W/1e3, 1e6*largestTimeConstant(p.W, p.mu));
fig = newFigure('Diode detector', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; plot(1e3*td, env, ':', 'Color', 'k');
for q = [limit/50, limit, 6*limit]
    plot(1e3*td, diodeDetector(r, 1/fsd, q));
end
xlim([1 3]); ylim([0 2.6]); xlabel('Time (ms)'); ylabel('Voltage'); title('Detector output');
legend('Envelope', 'RC too small', 'RC at the limit', 'RC too large', 'NumColumns', 2, 'Box', 'off');
nexttile; plot(1e6*RC, 100*err); set(gca, 'XScale', 'log', 'XTick', [1 3 10 30 100 300 1000]); xlim([1 1300]);
xline(1e6*limit, ':', 'clipping limit', 'Color', grey, 'FontSize', 9, 'LabelOrientation', 'horizontal', 'LabelVerticalAlignment', 'top');
xlabel('RC (\mus)'); ylabel('RMS error (% of carrier)'); title('Choice of the time constant');
exportFigure(fig, root, '02_diode_detector.png');

%% 3. Phase error of the local carrier
phi = 0:15:90;  gain = zeros(2, numel(phi));
for k = 1:numel(phi)
    for q = 1:2
        y = coherentDetector(modulate(types{q+1}, m, t, p.fc, 1), t, p, deg2rad(phi(k)));
        gain(q,k) = mean(y.^2)/mean(m.^2);
    end
end
fprintf('\n--- 3. Output power with a carrier phase error ---\n%-14s', 'Phase (deg)');
fprintf('%8d', phi); fprintf('\n%-14s', 'DSB (%)'); fprintf('%8.1f', 100*gain(1,:));
fprintf('\n%-14s', 'SSB (%)'); fprintf('%8.1f', 100*gain(2,:)); fprintf('\n');

%% 4. Noise
t = (0:p.fs-1)/p.fs;  m = testMessage(p, t);
g = -5:2.5:35;
cases = {'DSB', 'coherent', 'DSB, coherent'; 'SSB', 'coherent', 'SSB, coherent'
         'AM', 'coherent', 'AM, coherent'; 'AM', 'envelope', 'AM, envelope'};
out = zeros(4, numel(g));
for k = 1:4
    out(k,:) = 10*log10(arrayfun(@(q) simulateLink(cases{k,1}, cases{k,2}, p, m, t, q), g));
end
Fam = 10*log10(figureOfMerit('AM', m, p.mu));
fprintf('\n--- 4. Output SNR (dB) at equal received power ---\n%-16s', 'S/(N0 W) (dB)');
show = ismember(g, [0 5 10 20 30]);
fprintf('%8.0f', g(show)); fprintf('\n');
for k = 1:4, fprintf('%-16s', cases{k,3}); fprintf('%8.1f', out(k,show)); fprintf('\n'); end
fprintf('Theory: DSB and SSB equal S/(N0 W); AM is %.1f dB lower\n', -Fam);
loss = out(3,:) - out(4,:);
fprintf('Envelope detector loses more than 1 dB below about %.1f dB\n', max(g(loss > 1)));
fig = newFigure('Noise', [820 480]);
plot(g, g, '-', 'Color', grey); plot(g, g + Fam, '--', 'Color', grey);
marks = {'o', 's', '^', 'd'};
for k = 1:4
    plot(g, out(k,:), marks{k}, 'Color', hue(k,:), 'MarkerFaceColor', hue(k,:), 'MarkerSize', 6);
end
xlabel('Received S/(N_0W) (dB)'); ylabel('Output SNR (dB)'); title('Noise performance'); xlim([-6 36]);
legend(['Theory, DSB and SSB', 'Theory, AM', cases(:,3).'], 'Location', 'northwest', 'Box', 'off');
exportFigure(fig, root, '03_noise.png');
clear logCleaner

function e = rms(x, use)
e = sqrt(mean(x(use).^2));
end
