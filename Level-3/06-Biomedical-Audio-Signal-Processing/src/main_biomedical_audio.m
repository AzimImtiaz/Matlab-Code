%MAIN_BIOMEDICAL_AUDIO Level-3 Project 06: ECG and audio noise reduction.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'biomedical_audio_results.txt');
hue = portfolioColours();  grey = 0.55*[1 1 1];
fprintf('LEVEL-3 PROJECT 06: BIOMEDICAL AND AUDIO SIGNAL PROCESSING\n');
fprintf('Educational software. Not a medical device and not for diagnosis.\n');

%% 1. Synthetic ECG with interference
fprintf('\n--- 1. Synthetic ECG (not patient data) ---\n');
fs = 360;  e = syntheticEcg(60, fs, 70, 0, 3);  t = e.t;  clean = e.x;
wander = ecgNoise('baseline', t);  mains = ecgNoise('mains', t);  muscle = ecgNoise('muscle', t, 4);
noisy = clean + wander + mains + muscle;
fprintf('%d beats, input SNR %.2f dB (baseline only %.2f, mains only %.2f, muscle only %.2f dB)\n', numel(e.r), ...
    snrDb(clean, noisy), snrDb(clean, clean + wander), snrDb(clean, clean + mains), snrDb(clean, clean + muscle));
isR = zeros(size(t));  isR(e.r) = 1;  k10 = t < 10;
writetable(table(t(k10).', round(clean(k10).', 5), round(noisy(k10).', 5), isR(k10).', 'VariableNames', ...
    {'time_s', 'clean_mV', 'noisy_mV', 'is_R_wave'}), fullfile(root, 'datasets', 'synthetic_ecg.csv'));
fig = newFigure('ECG and noise', [1200 700]);
tiledlayout(fig, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
parts = {clean, 'clean synthetic ECG'; clean + wander, 'with baseline wander'; clean + mains, 'with 50 Hz mains'; noisy, 'all interference'};
for k = 1:4
    nexttile;  plot(t, parts{k,1}, 'Color', hue(1,:), 'LineWidth', 1);  xlim([4 9]);  ylim([-1 2]);
    xlabel('Time (s)');  ylabel('Voltage (mV)');  title(['Synthetic: ' parts{k,2}]);
end
ax = nexttile([1 2]);
[f, P] = powerSpectrum(noisy, fs);  plot(ax, f, 10*log10(P), 'Color', hue(2,:), 'LineWidth', 1, 'DisplayName', 'all interference');
[f, P] = powerSpectrum(clean, fs);  plot(ax, f, 10*log10(P), 'Color', hue(1,:), 'DisplayName', 'clean');
ylim(ax, [-90 5]);  xlim(ax, [0 180]);  xlabel(ax, 'Frequency (Hz)');  ylabel(ax, 'Power density (dB mV^2/Hz)');
title(ax, 'Averaged spectrum');  legend(ax, 'Location', 'northeast');
exportFigure(fig, root, '01_synthetic_ecg.png');

%% 2. Baseline wander
fprintf('\n--- 2. Baseline wander: comparison of methods ---\n');
x = clean + wander;  hp = @(fc) butterworthSections(2, fc, fs, 'high');
fir = 1200;
list = {'none', x; 'Butterworth 0.5 Hz, causal', applySections(hp(0.5), x - x(1)); ...
    'Butterworth 0.5 Hz, zero phase', zeroPhase(hp(0.5), x); ...
    sprintf('FIR 0.5 Hz, order %d', fir), firZeroDelay(x, 0.5, fs, fir, 'high'); ...
    'two moving medians', x - medianBaseline(x, fs)};
ref = ecgFeatures(clean, e.r, fs);
fprintf('%-32s %9s %16s %16s\n', 'Method', 'SNR (dB)', 'ST error (mV)', 'R error (mV)');
inner = t > 5 & t < 55;
for k = 1:size(list, 1)
    y = list{k,2};  y = y - median(y(inner)) + median(clean(inner));           % the DC level carries no information
    list{k,2} = y;  g = ecgFeatures(y, e.r, fs);
    fprintf('%-32s %9.1f %16.4f %16.4f\n', list{k,1}, snrDb(clean(inner), y(inner)), mean(abs(g.ST - ref.ST)), mean(abs(g.R - ref.R)));
end
fig = newFigure('Baseline', [1200 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(t, x, 'Color', grey, 'LineWidth', 1, 'DisplayName', 'input');
plot(t, wander, '--', 'Color', 'k', 'LineWidth', 1, 'DisplayName', 'true baseline');
plot(t, list{3,2} - 2.2, 'Color', hue(1,:), 'LineWidth', 1, 'DisplayName', 'zero-phase Butterworth (shifted)');
xlim([10 25]);  xlabel('Time (s)');  ylabel('Voltage (mV)');  title('Synthetic ECG with baseline wander');  legend('Location', 'southoutside', 'Orientation', 'horizontal');
nexttile;
[tb, b] = averageBeat(clean, e.r(5:end-5), fs);  plot(1e3*tb, b, 'Color', grey, 'LineWidth', 4, 'DisplayName', 'clean');
for k = 2:5, [tb, b] = averageBeat(list{k,2}, e.r(5:end-5), fs);  plot(1e3*tb, b, 'Color', hue(k-1,:), 'DisplayName', list{k,1}); end
ylim([-0.4 0.5]);  xlabel('Time after the R wave (ms)');  ylabel('Voltage (mV)');  title('Average beat: effect on the ST segment');  legend('Location', 'southoutside', 'NumColumns', 2);
exportFigure(fig, root, '02_baseline.png');

%% 3. Power-line interference
fprintf('\n--- 3. Power-line interference: comparison of methods ---\n');
notch = @(Q) [notchSection(50, Q, fs); notchSection(150, 3*Q, fs)];
narrow = {'notch Q = 25, causal', @(x) applySections(notch(25), x); ...
    'notch Q = 25, zero phase', @(x) zeroPhase(notch(25), x); ...
    'notch Q = 5, zero phase', @(x) zeroPhase(notch(5), x); ...
    'FIR 47-53 Hz, order 400', @(x) firZeroDelay(x, [47 53], fs, 400, 'stop'); ...
    'low-pass 35 Hz, zero phase', @(x) zeroPhase(butterworthSections(4, 35, fs, 'low'), x); ...
    'adaptive canceller', @(x) lmsCanceller(lmsCanceller(x, 50, fs, 0.004), 150, fs, 0.004)};
fprintf('%-28s %14s %16s %22s\n', 'Method', 'SNR (dB)', 'R error (mV)', 'SNR without mains (dB)');
x = clean + mains;
fprintf('%-28s %14.1f %16.4f %22s\n', 'none', snrDb(clean(inner), x(inner)), mean(abs(ecgFeatures(x, e.r, fs).R - ref.R)), 'Inf');
real_ = 49:0.05:51;  sweep = zeros(size(narrow, 1), numel(real_));
for k = 1:size(narrow, 1)
    y = narrow{k,2}(x);  z = narrow{k,2}(clean);  g = ecgFeatures(y, e.r, fs);
    fprintf('%-28s %14.1f %16.4f %22.1f\n', narrow{k,1}, snrDb(clean(inner), y(inner)), mean(abs(g.R - ref.R)), snrDb(clean(inner), z(inner)));
    part = t < 20;  mid = t > 5 & t < 15;
    for m = 1:numel(real_)
        y = narrow{k,2}(clean(part) + ecgNoise('mains', t(part), 1, real_(m)));
        sweep(k,m) = snrDb(clean(mid), y(mid(part)));
    end
end
fig = newFigure('Mains', [1200 460]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  F = linspace(30, 70, 2000);
for Q = [5 25], plot(F, 20*log10(abs(sectionResponse(notchSection(50, Q, fs), F, fs))), 'Color', hue(1 + (Q == 25),:), 'DisplayName', sprintf('Q = %d, width %.0f Hz', Q, 50/Q)); end
ylim([-50 3]);  xlabel('Frequency (Hz)');  ylabel('Magnitude (dB)');  title('Notch filters');  legend('Location', 'southeast');
nexttile;  plot(1e3*(t - t(e.r(9))), x, 'Color', grey, 'LineWidth', 1, 'DisplayName', 'input');
for k = [1 5], plot(1e3*(t - t(e.r(9))), narrow{k,2}(x), 'Color', hue(1 + (k == 5),:), 'DisplayName', narrow{k,1}); end
xlim([-150 400]);  xlabel('Time after the R wave (ms)');  ylabel('Voltage (mV)');  title('One synthetic beat');  legend('Location', 'northeast');
nexttile;  order = [2 3 4 5 6];
for k = 1:5, plot(real_, sweep(order(k),:), 'Color', hue(k,:), 'DisplayName', narrow{order(k),1}); end
xlabel('True mains frequency (Hz)');  ylabel('Output SNR (dB)');  title('Sensitivity to the mains frequency');  legend('Location', 'southoutside');
exportFigure(fig, root, '03_mains.png');

%% 4. Complete chain
fprintf('\n--- 4. Complete ECG chain ---\n');
chain = @(x) zeroPhase([hp(0.5); notch(15); butterworthSections(4, 90, fs, 'low')], x);
wide = @(x) zeroPhase([hp(0.5); notch(15); butterworthSections(4, 40, fs, 'low')], x);
for c = {{'monitoring 0.5-40 Hz', wide}, {'wide band 0.5-90 Hz', chain}}
    y = c{1}{2}(noisy);  y = y - median(y(inner)) + median(clean(inner));  g = ecgFeatures(y, e.r, fs);
    fprintf('%-22s SNR %.1f -> %.1f dB, R error %.3f mV, ST error %.3f mV\n', c{1}{1}, ...
        snrDb(clean(inner), noisy(inner)), snrDb(clean(inner), y(inner)), mean(abs(g.R - ref.R)), mean(abs(g.ST - ref.ST)));
end
fig = newFigure('Chain', [1200 560]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(t, noisy, 'Color', hue(2,:), 'LineWidth', 1);  xlim([20 26]);  ylabel('Voltage (mV)');  title('Synthetic ECG before processing');
nexttile;  plot(t, clean, 'Color', grey, 'LineWidth', 4, 'DisplayName', 'clean reference');  plot(t, y, 'Color', hue(1,:), 'LineWidth', 1, 'DisplayName', 'processed');
xlim([20 26]);  ylim([-0.5 1.4]);  xlabel('Time (s)');  ylabel('Voltage (mV)');  title('After high-pass 0.5 Hz, notches and low-pass 90 Hz');  legend('Location', 'northeast');
exportFigure(fig, root, '04_complete_chain.png');

%% 5. QRS detection
fprintf('\n--- 5. QRS detection (Pan-Tompkins) ---\n');
d = syntheticEcg(120, fs, 75, 0.08, 7);
xd = d.x + ecgNoise('baseline', d.t) + ecgNoise('mains', d.t) + ecgNoise('muscle', d.t, 9);
[r, s] = detectQrs(xd, fs);  score = scoreBeats(r, d.r, fs);
fprintf('Synthetic, 120 s with %d ectopic beats: TP %d, FN %d, FP %d, RMS position error %.1f ms\n', nnz(d.ectopic), score.TP, score.FN, score.FP, 1e3*rms(score.offset));
[r1, h0] = deal(detectQrs(noisy, fs), heartRate(e.r, fs));  h1 = heartRate(r1, fs);
fprintf('Heart rate %.2f (true %.2f) 1/min, SDNN %.1f (%.1f) ms, RMSSD %.1f (%.1f) ms\n', h1.rate, h0.rate, h1.sdnn, h0.sdnn, h1.rmssd, h0.rmssd);
levels = -15:3:15;  S = zeros(2, numel(levels));
for k = 1:numel(levels)
    a = zeros(1, 3);
    for seed = 1:6
        q = syntheticEcg(60, fs, 75, 0.05, 20 + seed);
        n = randn(RandStream('mt19937ar', 'Seed', 50 + seed), size(q.x));
        n = n*rms(q.x)/rms(n)*10^(-levels(k)/20);
        c = scoreBeats(detectQrs(q.x + n, fs), q.r, fs);  a = a + [c.TP c.FN c.FP];
    end
    S(:,k) = 100*a(1)./[a(1) + a(2); a(1) + a(3)];
    fprintf('White noise, SNR %4d dB: sensitivity %6.2f %%, precision %6.2f %%\n', levels(k), S(:,k));
end
fig = newFigure('QRS', [1200 760]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
i = find(d.ectopic, 1);  window = d.t(d.r(i)) + [-2 3];
nexttile;  plot(d.t, xd, 'Color', hue(1,:), 'LineWidth', 1);  plot(d.t(r), xd(r), 'v', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:));
xlim(window);  xlabel('Time (s)');  ylabel('Voltage (mV)');  title('Synthetic input and detected beats (one ectopic)');
nexttile;  plot(d.t, s.band, 'Color', hue(1,:), 'LineWidth', 1);  xlim(window);  xlabel('Time (s)');  ylabel('Voltage (mV)');  title('Band-pass 5-15 Hz');
nexttile;  plot(d.t, s.energy, 'Color', hue(1,:), 'LineWidth', 1);  xlim(window);  xlabel('Time (s)');  ylabel('Energy (mV^2/s^2)');  title('Squared slope, 150 ms average');
nexttile;  plot(levels, S(1,:), 'o-', 'Color', hue(1,:), 'DisplayName', 'sensitivity');  plot(levels, S(2,:), 's-', 'Color', hue(2,:), 'DisplayName', 'precision');
ylim([0 103]);  xlabel('SNR with white noise (dB)');  ylabel('Rate (%)');  title('Detection, 6 synthetic records of 60 s');  legend('Location', 'southeast');
exportFigure(fig, root, '05_qrs_detection.png');

%% 6. Recorded ECG
fprintf('\n--- 6. MIT-BIH record 200 (real, annotated) ---\n');
m = loadSample('ecg');
if isempty(m), fprintf('mit200.mat is not installed: skipped\n');
else
    y = wide(m.x);  [r, ~] = detectQrs(m.x, m.fs);  c = scoreBeats(r, m.r, m.fs);
    fprintf('%.1f s, %d annotations: TP %d, FN %d, FP %d -> sensitivity %.1f %%, precision %.1f %%\n', m.t(end), numel(m.r), c.TP, c.FN, c.FP, c.sensitivity, c.precision);
    [f, Pin] = powerSpectrum(m.x - mean(m.x), m.fs);  [~, Pout] = powerSpectrum(y, m.fs);
    band = @(P, a, b) 10*log10(sum(P(f >= a & f <= b)));
    fprintf('Band power before -> after: below 0.4 Hz %.1f -> %.1f dB, 1-30 Hz %.1f -> %.1f dB, 55-150 Hz %.1f -> %.1f dB\n', ...
        band(Pin, 0, 0.4), band(Pout, 0, 0.4), band(Pin, 1, 30), band(Pout, 1, 30), band(Pin, 55, 150), band(Pout, 55, 150));
    fprintf('No clean reference exists for a real record, so no SNR is given.\n');
    fig = newFigure('Record 200', [1200 560]);
    tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    nexttile;  plot(m.t, m.x, 'Color', hue(2,:), 'LineWidth', 1);  xlim([0 14]);  ylabel('Voltage (mV)');  title('MIT-BIH record 200, as recorded');
    nexttile;  plot(m.t, y, 'Color', hue(1,:), 'LineWidth', 1, 'DisplayName', 'filtered 0.5-40 Hz');
    plot(m.t(m.r), y(m.r), 'o', 'Color', 'k', 'MarkerSize', 9, 'DisplayName', 'annotation');  plot(m.t(r), y(r), '.', 'Color', hue(3,:), 'MarkerSize', 15, 'DisplayName', 'detected');
    xlim([0 14]);  xlabel('Time (s)');  ylabel('Voltage (mV)');  title('Filtered, with annotated and detected beats');  legend('Location', 'southeast', 'Orientation', 'horizontal');
    exportFigure(fig, root, '06_record_200.png');
end

%% 7. Audio noise reduction
fprintf('\n--- 7. Audio noise reduction ---\n');
fa = 8192;  lead = 0.5;  sounds = {'synthetic speech-like', syntheticSpeech(6, fa, 2)};
m = loadSample('music');  if ~isempty(m), sounds(2,:) = {'music (handel.mat)', m.x(1:6*fa)}; end
rules = {'FIR low-pass 2.5 kHz', @(x) firZeroDelay(x, 2500, fa, 100, 'low'); ...
    'Butterworth 2.5 kHz', @(x) zeroPhase(butterworthSections(6, 2500, fa, 'low'), x); ...
    'spectral subtraction', @(x) suppressNoise(x, fa, lead, 'subtraction'); 'Wiener, decision-directed', @(x) suppressNoise(x, fa, lead, 'wiener')};
input_ = 0:5:20;  gain = zeros(4, numel(input_), size(sounds, 1));
for q = 1:size(sounds, 1)
    c = [zeros(1, lead*fa) sounds{q,2}];  body = numel(c) - numel(sounds{q,2}) + 1:numel(c);
    fprintf('%s:  output SNR (segmental SNR) in dB\n%-27s', sounds{q,1}, 'white noise, input SNR');  fprintf('%16d', input_);  fprintf('\n');
    n = randn(RandStream('mt19937ar', 'Seed', 1), size(c));
    for m = 0:4
        if m == 0, fprintf('%-27s', 'unprocessed'); else, fprintf('%-27s', rules{m,1}); end
        for k = 1:numel(input_)
            x = c + n*rms(c(body))/rms(n(body))*10^(-input_(k)/20);  y = x;
            if m > 0, y = rules{m,2}(x); end
            [a, b] = snrDb(c(body), y(body), fa);  fprintf('%8.1f (%5.1f)', a, b);
            if m > 0, gain(m,k,q) = a - input_(k); end
        end
        if m > 0, fprintf('   pauses %.1f dB', 20*log10(rms(y(1500:3000))/rms(x(1500:3000)))); end
        fprintf('\n');
    end
end
c = [zeros(1, lead*fa) sounds{1,2}];  tc = (0:numel(c)-1)/fa;
hum = 0.15*sin(2*pi*50*tc) + 0.08*sin(2*pi*150*tc) + 0.05*sin(2*pi*250*tc);
hiss = 0.03*randn(RandStream('mt19937ar', 'Seed', 3), size(c));
x = c + hum + hiss;
comb = [notchSection(50, 10, fa); notchSection(150, 30, fa); notchSection(250, 50, fa)];
y1 = applySections(comb, x);  y2 = suppressNoise(y1, fa, lead, 'wiener');  body = lead*fa+1:numel(c);
fprintf('Hum and hiss: SNR %.1f dB, after notches %.1f dB, after notches and Wiener %.1f dB\n', snrDb(c(body), x(body)), snrDb(c(body), y1(body)), snrDb(c(body), y2(body)));

fig = newFigure('Spectrograms', [1200 760]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
panels = {c, 'clean synthetic sound'; x, 'with hum and hiss'; y1, 'after three notches'; y2, 'after notches and Wiener filter'};
for k = 1:4
    ax = nexttile;  [X, f, tt] = stft(panels{k,1}, fa, 256, 64);
    imagesc(ax, tt, f/1000, 20*log10(abs(X)/64 + 1e-6), [-80 -10]);  ax.YDir = 'normal';  axis(ax, 'tight');  grid(ax, 'off');
    xlim(ax, [0 4]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'Frequency (kHz)');  title(ax, panels{k,2});  colormap(ax, parula);
end
h = colorbar(ax);  h.Layout.Tile = 'east';  h.Label.String = 'Level (dB)';
exportFigure(fig, root, '07_spectrograms.png');
fig = newFigure('Audio comparison', [1200 480]);
tiledlayout(fig, 1, size(sounds, 1) + 1, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(tc, x, 'Color', hue(2,:), 'LineWidth', 0.6, 'DisplayName', 'noisy');  plot(tc, y2, 'Color', hue(1,:), 'LineWidth', 0.6, 'DisplayName', 'processed');
xlim([0 2.5]);  xlabel('Time (s)');  ylabel('Amplitude (1)');  title('Synthetic sound, hum and hiss');  legend('Location', 'northeast');
for q = 1:size(sounds, 1)
    nexttile;
    for m = 1:4, plot(input_, gain(m,:,q), 'o-', 'Color', hue(m,:), 'DisplayName', rules{m,1}); end
    yline(0, '-', 'Color', grey, 'HandleVisibility', 'off');
    xlabel('Input SNR (dB)');  ylabel('SNR improvement (dB)');  title(sounds{q,1});  legend('Location', 'southwest');
end
exportFigure(fig, root, '08_audio_comparison.png');
clear logCleaner

function [f, P] = powerSpectrum(x, fs)
% Welch average, 4 s Hann segments with 50 % overlap.
L = 4*fs;  w = 0.5 - 0.5*cos(2*pi*(0:L-1)/L);  P = 0;  n = 0;
for s = 0:L/2:numel(x)-L
    X = fft(x(s + (1:L)).*w);  P = P + abs(X(1:L/2+1)).^2;  n = n + 1;
end
P = 2*P/n/fs/sum(w.^2);  f = (0:L/2)*fs/L;
end
function H = sectionResponse(s, f, fs)
z = exp(-2i*pi*f/fs);  H = (s(1) + s(2)*z + s(3)*z.^2)./(1 + s(5)*z + s(6)*z.^2);
end
