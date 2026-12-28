%MAIN_INSTRUMENTATION Level-3 Project 08: sensors, meters, ADC and uncertainty.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'instrumentation_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];
fprintf('LEVEL-3 PROJECT 08: MEASUREMENT AND INSTRUMENTATION LABORATORY\n');

%% 1. Temperature sensors
fprintf('\n--- 1. Temperature sensors ---\n');
fprintf('Pt100 at 100 degC: %.4f ohm (IEC 60751: 138.5055)\n', rtdSensor(100));
fprintf('Type K at 100, 500, 1000 degC: %.3f %.3f %.3f mV (NIST: 4.096 20.644 41.276)\n', thermocoupleK([100 500 1000]));
E = thermocoupleK(500) - thermocoupleK(25);       % reference junction at 25 degC
fprintf('Hot junction 500 degC, terminals 25 degC: %.1f degC without, %.1f degC with cold-junction correction\n', ...
    thermocoupleK(E, 'inverse'), thermocoupleK(E + thermocoupleK(25), 'inverse'));
linear = @(T) thermocoupleK(T)/thermocoupleK(500)*500;
Tn = 0:500;  [worst, k] = max(abs(linear(Tn) - Tn));
fprintf('Largest linearity error 0-500 degC: type K %.1f K at %d degC, Pt100 %.1f K\n', worst, Tn(k), max(abs((rtdSensor(Tn) - 100)/(rtdSensor(500) - 100)*500 - Tn)));
fig = newFigure('Temperature sensors', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
T = -200:850;  nexttile;  plot(T, rtdSensor(T), 'Color', hue(1,:));  xlabel('Temperature (°C)');  ylabel('Resistance (\Omega)');  title('Pt100, IEC 60751');
T = 0:1372;  nexttile;  plot(T, thermocoupleK(T), 'Color', hue(2,:));  xlabel('Temperature (°C)');  ylabel('Voltage (mV)');  title('Thermocouple type K, NIST ITS-90');
T = 0:120;  rel = @(f) abs(gradient(f(T))./f(T))*100;
nexttile;  plot(T, rel(@thermistor), 'Color', hue(3,:), 'DisplayName', 'NTC 10 k\Omega');  plot(T, rel(@rtdSensor), 'Color', hue(1,:), 'DisplayName', 'Pt100');
xlabel('Temperature (°C)');  ylabel('Relative sensitivity (%/K)');  title('NTC: sensitive but not linear');  legend('Location', 'east');
exportFigure(fig, root, '01_temperature_sensors.png');

%% 2. Strain, displacement and proximity
fprintf('\n--- 2. Strain gauge bridges (5 V, k = 2.1, 1000 microstrain) ---\n');
e = 1e-3;
for n = [1 2 4]
    hot = strainBridge(0, n, 'temperature', 2e-3);
    fprintf('%d active gauge(s): %.4f mV, linear formula %.4f mV, output from heating 0.2 %%: %.4f mV\n', n, 1e3*strainBridge(e, n), 1e3*n/4*5*2.1*e, 1e3*hot);
end
fprintf('Quarter bridge, two leads of 0.5 ohm: zero shift %.2f mV = %.0f microstrain\n', 1e3*strainBridge(0, 1, 'lead', 0.5), 1e6*strainBridge(0, 1, 'lead', 0.5)*4/5/2.1);
fig = newFigure('Mechanical sensors', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  s = linspace(-3e-3, 3e-3, 100);  arms = [1 2 4];
for k = 1:3, plot(1e6*s, 1e3*strainBridge(s, arms(k)), 'Color', hue(k,:), 'DisplayName', sprintf('%d gauge(s)', arms(k))); end
xlabel('Strain (µm/m)');  ylabel('Bridge output (mV)');  title('Wheatstone bridge, 5 V');  legend('Location', 'northwest');
nexttile;  x = linspace(-10, 10, 200);  plot(x, 100*(displacementSensor(x, 'lvdt') - 0.5*x)/5, 'Color', hue(1,:));
xlabel('Position (mm)');  ylabel('Linearity error (% of full scale)');  title('LVDT, 0.5 V/mm');
nexttile;  x = [linspace(14, 4, 200) linspace(4, 14, 200)];  y = displacementSensor(x, 'inductive');
plot(x(1:200), y(1:200), 'Color', hue(1,:), 'DisplayName', 'approaching');  plot(x(201:end), y(201:end) + 0.02, '--', 'Color', hue(2,:), 'DisplayName', 'leaving');
ylim([-0.1 1.2]);  xlabel('Distance (mm)');  ylabel('Switch output (logic)');  title('Inductive proximity switch');  legend('Location', 'northeast');
exportFigure(fig, root, '02_mechanical_sensors.png');
fprintf('Ultrasonic distance 1000 mm at 20 degC, air really at 0 / 40 degC but 20 assumed: errors %.1f / %.1f mm\n', ...
    1e3*(2/soundSpeed(0)/2*soundSpeed(20) - 1), 1e3*(2/soundSpeed(40)/2*soundSpeed(20) - 1));

%% 3. Voltmeter loading and waveform errors
fprintf('\n--- 3. Voltmeter loading, 10 V, two equal resistors ---\n');
Rs = logspace(2, 7, 200);  fig = newFigure('Meters', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  nexttile;
types = {'moving coil, 20 k\Omega/V, 10 V range', 200e3; 'digital, 10 M\Omega', 10e6};
for k = 1:2
    [r, v] = voltmeterReading(10, Rs, Rs, types{k,2});  plot(Rs, 100*(r./v - 1), 'Color', hue(3-k,:), 'DisplayName', types{k,1});
    [r, v] = voltmeterReading(10, 1e5, 1e5, types{k,2});  fprintf('R = 100 kohm: %.3f V instead of %.3f V (%.1f %%) with Rm = %.1f Mohm\n', r, v, 100*(r/v-1), types{k,2}/1e6);
end
set(gca, 'XScale', 'log');  xlabel('Divider resistors (\Omega)');  ylabel('Reading error (%)');  title('Loading by the voltmeter');  legend('Location', 'southwest');
a = 2*pi*(0.5:9999.5)/1e4;
waves = {'sine', sin(a); 'square', sign(sin(a)); 'triangle', 2/pi*asin(sin(a)); 'dimmer, 90 degrees', sin(a).*(mod(a, pi) > pi/2); 'pulse, 10 %', double(a < 0.2*pi)};
fprintf('%-20s %8s %8s %8s %18s\n', 'Waveform', 'RMS', 'form', 'crest', 'average meter');
err = zeros(1, 5);
for k = 1:5, m = meterValues(waves{k,2});  err(k) = m.error;  fprintf('%-20s %8.4f %8.4f %8.3f %15.1f %%\n', waves{k,1}, m.rms, m.form, m.crest, m.error); end
ax = nexttile;  bar(ax, err, 'FaceColor', hue(2,:));  xticks(ax, 1:5);  xticklabels(ax, waves(:,1));  ylabel(ax, 'Reading error (%)');  title(ax, 'Average-responding meter against true RMS');
exportFigure(fig, root, '03_meters.png');

%% 4. Power and instrument transformers
fprintf('\n--- 4. Power, energy, CT and PT ---\n');
fs = 10e3;  t = (0:fs-1)/fs;  v = sqrt(2)*230*sin(2*pi*50*t);  i = sqrt(2)*(5*sin(2*pi*50*t - pi/6) + 2*sin(2*pi*150*t));
p = powerMeter(v, i, fs);
fprintf('Distorted load: P = %.2f W (theory %.2f), S = %.2f VA (theory %.2f), pf = %.4f, energy in 1 h %.4f kWh\n', p.P, 230*5*cos(pi/6), p.S, 230*sqrt(29), p.pf, 3600*p.energy);
burden = 1:60;  ct = instrumentTransformer('ct', burden);  pt = instrumentTransformer('pt', burden);
c = instrumentTransformer('ct', 15);  q = instrumentTransformer('pt', 15);
fprintf('CT 200/5 A at 15 VA: ratio error %.2f %%, phase %.1f min.  PT 11000/110 V: %.2f %%, %.1f min\n', c.ratioError, c.phase, q.ratioError, q.phase);
pf = 0.05:0.01:1;  phi = acos(pf);  wrong = 100*(real(c.k*conj(q.k)*exp(-1i*phi))./cos(phi) - 1);
for x = [1 0.8 0.5 0.1], fprintf('  power error at pf %.1f lagging: %.2f %%\n', x, interp1(pf, wrong, x)); end
fig = newFigure('Transformers', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  plot(burden, ct.ratioError, 'Color', hue(1,:), 'DisplayName', 'CT 200/5 A');  plot(burden, pt.ratioError, 'Color', hue(2,:), 'DisplayName', 'PT 11000/110 V');
xlabel('Burden (VA)');  ylabel('Ratio error (%)');  title('Ratio error');  legend('Location', 'southwest');
nexttile;  plot(burden, ct.phase, 'Color', hue(1,:), 'DisplayName', 'CT');  plot(burden, pt.phase, 'Color', hue(2,:), 'DisplayName', 'PT');
xlabel('Burden (VA)');  ylabel('Phase displacement (min)');  title('Phase error');  legend('Location', 'northwest');
nexttile;  plot(pf, wrong, 'Color', hue(1,:));  xlabel('Power factor (lagging)');  ylabel('Error of the wattmeter (%)');  title('Effect on power, 15 VA burden');
exportFigure(fig, root, '04_power_transformers.png');

%% 5. Oscilloscope
fprintf('\n--- 5. Digital oscilloscope ---\n');
for rate = [20e6 2.5e6 0.9e6]
    n = 0:3999;  m = scopeMeasure(sin(2*pi*1e6*n/rate + 0.2), rate, 0);
    fprintf('1 MHz sine at %5.2f MS/s: displayed frequency %.4f MHz\n', rate/1e6, m.frequency/1e6);
end
B = 100e6;  true_ = logspace(-9.5, -7.5, 25);  shown = zeros(size(true_));
for k = 1:numel(true_)
    tau = [true_(k)/log(9), 1/(2*pi*B)];  tt = linspace(0, 12*sum(tau), 20000);                  % edge and scope, first order
    y = 1 - (tau(1)*exp(-tt/tau(1)) - tau(2)*exp(-tt/tau(2)))/(tau(1) - tau(2));
    m = scopeMeasure(y, 1/(tt(2) - tt(1)));  shown(k) = m.rise;
end
rule = hypot(true_, 0.35/B);
fprintf('100 MHz scope: 1 ns edge shown as %.2f ns, rule sqrt(t^2 + (0.35/B)^2) = %.2f ns; largest deviation of the rule %.0f %%\n', ...
    1e9*interp1(true_, shown, 1e-9), 1e9*hypot(1e-9, 0.35/B), 100*max(abs(rule./shown - 1)));
fig = newFigure('Oscilloscope', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  tt = linspace(0, 12, 3000);  plot(tt, sin(2*pi*tt + 0.2), 'Color', [0.8 0.8 0.8], 'LineWidth', 1, 'DisplayName', '1 MHz input');
n = 0:10;  plot(n/0.9, sin(2*pi*n/0.9 + 0.2), 'o-', 'Color', hue(2,:), 'DisplayName', '0.9 MS/s: looks like 0.1 MHz');
xlabel('Time (µs)');  ylabel('Voltage (V)');  title('Too low a sampling rate shows a false signal');  legend('Location', 'southoutside', 'Orientation', 'horizontal');
nexttile;  plot(1e9*true_, 1e9*shown, 'Color', hue(1,:), 'DisplayName', 'simulated 100 MHz scope');  plot(1e9*true_, 1e9*rule, '--', 'Color', hue(2,:), 'DisplayName', 'square-root rule');
plot(1e9*true_, 1e9*true_, ':', 'Color', grey, 'DisplayName', 'ideal');  set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('True rise time (ns)');  ylabel('Displayed rise time (ns)');  title('Bandwidth limits the edge');  legend('Location', 'northwest');
exportFigure(fig, root, '05_oscilloscope.png');

%% 6. Signal conditioning
fprintf('\n--- 6. Amplifier and sample-and-hold ---\n');
for d = [0.01 0.001 0.0001]
    r = instrumentationAmplifier(505, d);  fprintf('Gain %.1f, resistor mismatch %.2f %%: CMRR %.1f dB\n', r.gain, 100*d, r.cmrr);
end
f = logspace(3, 6, 13);  sinad = zeros(2, 13);  jitter = [100e-12 1e-9];
for k = 1:13
    N = 4096;  tk = (0:N-1)*7e-6 + 1e-3;  fk = round(f(k)*N*7e-6)/(N*7e-6);  if mod(round(fk*N*7e-6), 2) == 0, fk = fk + 1/(N*7e-6); end
    for m = 1:2, [~, sinad(m,k)] = effectiveBits(sin(2*pi*fk*(tk + jitter(m)*randn(RandStream('mt19937ar', 'Seed', k), size(tk))))); end
end
fprintf('Jitter 1 ns at 1 MHz: SNR %.1f dB, theory %.1f dB\n', sinad(2,end), -20*log10(2*pi*1e6*1e-9));
step_ = @(rc) sampleHold(@(t) 5*(t > 0), 2e-6, 'track', 2e-6, 'rc', rc);
for rc = [1e-7 3e-7], fprintf('Track time 2 us, RC = %.1f us: error after a 5 V step %.3f mV\n', 1e6*rc, 1e3*(5 - step_(rc))); end
fprintf('Droop 100 V/s during 10 us: %.2f mV = %.2f LSB of a 12-bit, 5 V converter\n', 1e3*(1 - sampleHold(@(t) 0*t + 1, 1e-3, 'droop', 100, 'hold', 1e-5)), 1e-3/(5/4096));
fig = newFigure('Conditioning', [1200 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  d = logspace(-5, -1.5, 60);  Rg = [Inf 5533 505];
for k = 1:3, plot(100*d, arrayfun(@(x) instrumentationAmplifier(Rg(k), x).cmrr, d), 'Color', hue(k,:), 'DisplayName', sprintf('gain %.0f', instrumentationAmplifier(Rg(k), 0).gain)); end
set(gca, 'XScale', 'log');  xlabel('Mismatch of one resistor (%)');  ylabel('CMRR (dB)');  title('Instrumentation amplifier');  legend('Location', 'northeast');
nexttile;
for m = 1:2, plot(f/1e3, sinad(m,:), 'o', 'Color', hue(m,:), 'DisplayName', sprintf('simulated, %.1f ns', 1e9*jitter(m)));  plot(f/1e3, -20*log10(2*pi*f*jitter(m)), '--', 'Color', hue(m,:), 'DisplayName', 'theory'); end
set(gca, 'XScale', 'log');  xlabel('Signal frequency (kHz)');  ylabel('SNR (dB)');  title('Sampling jitter');  legend('Location', 'northeast');
exportFigure(fig, root, '06_signal_conditioning.png');

%% 7. DAC and ADC
fprintf('\n--- 7. R-2R DAC, SAR ADC, dual-slope ADC ---\n');
fprintf('%-12s %10s %10s %12s %10s\n', 'Tolerance', 'max |DNL|', 'max |INL|', 'monotonic', 'ENOB');
N = 8192;  sine = 2.5 + 2.495*sin(2*pi*1237*(0:N-1)/N);  list = [0 0.001 0.01];  levels = cell(1, 3);
for k = 1:3
    levels{k} = dacLevels(8, 5, list(k), 4);  z = adcErrors(levels{k});
    en = effectiveBits(adcConvert(sine, 'sar', 'levels', levels{k}));
    word = {'no', 'yes'};  fprintf('%8.1f %%   %10.3f %10.3f %12s %10.2f\n', 100*list(k), max(abs(z.dnl)), max(abs(z.inl)), word{1 + z.monotonic}, en);
end
[code, tried] = adcConvert(3.2, 'sar');  fprintf('SAR conversion of 3.2 V: code %d, tried %s V\n', code, num2str(tried, '%.3f  '));
fm = 1:1:250;  reject = zeros(size(fm));
for k = 1:numel(fm)                               % worst phase of an interference of 1 V
    g = @(a) mean(sin(2*pi*fm(k)*((0:1999) + 0.5)*0.02/2000 + a));  reject(k) = hypot(g(0), g(pi/2));
end
hum = zeros(1, 40);  sar = hum;
for k = 1:40
    s = @(t) 2 + 0.1*sin(2*pi*50*t + 2*pi*k/40);  hum(k) = adcConvert(s, 'dual')*5/20000;  sar(k) = adcConvert(s(0), 'sar', 'levels', dacLevels(12, 5))*5/4096;
end
fprintf('2 V with 100 mV of 50 Hz: SAR readings %.3f to %.3f V, dual-slope %.4f to %.4f V\n', min(sar), max(sar), min(hum), max(hum));
fig = newFigure('Converters', [1200 720]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile;  z = adcErrors(levels{3});  plot(0:255, z.inl, 'Color', hue(1,:), 'DisplayName', 'INL');  plot(0.5:254.5, z.dnl, 'Color', hue(2,:), 'LineWidth', 1, 'DisplayName', 'DNL');
xlabel('Code');  ylabel('Error (LSB)');  title('8-bit R-2R ladder, 1 % resistors');  legend('Location', 'northeast');
nexttile;  stairs(0:8, [tried tried(end)], 'Color', hue(1,:), 'DisplayName', 'comparison voltage');  yline(3.2, '--', 'Color', hue(2,:), 'DisplayName', 'input 3.2 V');
xlabel('Clock');  ylabel('Voltage (V)');  title('Successive approximation');  legend('Location', 'southeast');
nexttile;  v = linspace(0, 5, 4000);  c8 = adcConvert(v, 'sar', 'levels', dacLevels(3, 5));
plot(v, c8, 'Color', hue(1,:), 'DisplayName', 'code');  plot(v, v/5*8 - c8, 'Color', hue(2,:), 'DisplayName', 'quantisation error (LSB)');
xlabel('Input voltage (V)');  ylabel('Code, error (LSB)');  title('3-bit converter');  legend('Location', 'northwest');
nexttile;  plot(fm, 20*log10(max(reject, 1e-5)), 'Color', hue(1,:));  ylim([-80 3]);
xlabel('Interference frequency (Hz)');  ylabel('Transfer (dB)');  title('Dual slope, 20 ms: zeros at multiples of 50 Hz');
exportFigure(fig, root, '07_converters.png');

%% 8. Calibration of a pressure sensor
fprintf('\n--- 8. Pressure sensor 0-10 bar: static errors and calibration ---\n');
up = 0:10;  cycle = [up fliplr(up)];  P = repmat(cycle, 1, 5);  V = pressureSensor(P);
Y = reshape(V, 22, 5);  upm = mean(Y(1:11,:), 2);  dnm = flipud(mean(Y(12:22,:), 2));
hyst = max(abs(upm - dnm))/20*100;  rep = max(std(Y, 0, 2))/20*100;
fprintf('Hysteresis %.2f %% FS, repeatability (1 s) %.3f %% FS\n', hyst, rep);
raw = V/2;                                        % nominal 2 mV/bar
fprintf('%-22s %18s\n', 'Evaluation', 'largest error (bar)');  fprintf('%-22s %18.4f\n', 'nominal sensitivity', max(abs(raw - P)));
Vc = pressureSensor([0:0.5:10, 10:-0.5:0], 'seed', 9);  Pc = [0:0.5:10, 10:-0.5:0];
fig = newFigure('Calibration', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax1 = nexttile;  plot(ax1, up, 5*(upm/2 - up.')*2, 'o-', 'Color', hue(1,:), 'DisplayName', 'rising');  plot(ax1, up, 5*(dnm/2 - up.')*2, 's-', 'Color', hue(2,:), 'DisplayName', 'falling');
xlabel(ax1, 'Pressure (bar)');  ylabel(ax1, 'Error (% of full scale)');  title(ax1, 'Before calibration');  legend(ax1, 'Location', 'southeast');
ax2 = nexttile;
for order = 1:2
    c = calibrate(V, P, order);  r = c.apply(Vc) - Pc;
    fprintf('%-22s %18.4f   (independent run, s = %.4f bar, u at mid-range %.4f bar)\n', sprintf('calibration, order %d', order), max(abs(r)), c.s, c.u(10));
    plot(ax2, Pc, 1e3*r, 'o', 'Color', hue(order,:), 'DisplayName', sprintf('order %d', order));
end
xlabel(ax2, 'Pressure (bar)');  ylabel(ax2, 'Error (mbar)');  title(ax2, 'After calibration, new data');  legend(ax2, 'Location', 'south');
ax3 = nexttile;  target = randn(RandStream('mt19937ar', 'Seed', 3), 60, 8);  spread = [0.15 0.6 0.15 0.6];  shift = [0 0 1.2 1.2];
label = {'accurate, precise', 'not precise', 'not accurate', 'neither'};
for k = 1:4, plot(ax3, 4*mod(k-1, 2) + shift(k) + spread(k)*target(:,2*k-1), -4*(k > 2) + shift(k)*0.7 + spread(k)*target(:,2*k), '.', 'Color', hue(k,:), 'MarkerSize', 9);
    plot(ax3, 4*mod(k-1, 2), -4*(k > 2), 'k+', 'MarkerSize', 14);  text(ax3, 4*mod(k-1, 2), -4*(k > 2) - 1.75, label{k}, 'HorizontalAlignment', 'center'); end
axis(ax3, 'equal', 'off');  title(ax3, 'Accuracy and precision (cross = true value)');
exportFigure(fig, root, '08_calibration.png');

%% 9. Uncertainty
fprintf('\n--- 9. Uncertainty of a DC power measurement P = V Vs / Rs ---\n');
name = ["voltage V"; "shunt voltage Vs"; "shunt Rs"; "repeatability (relative)"];
inputs = table(name, [24.012; 0.05024; 0.010003; 1], [0.0144/sqrt(3)*2; 3.5e-5; 1e-5/sqrt(3); 2.2e-4], [Inf; Inf; Inf; 9], ["uniform"; "uniform"; "uniform"; "normal"], ...
    'VariableNames', {'name', 'value', 'u', 'freedom', 'distribution'});
power = @(x) x(:,1).*x(:,2)./x(:,3).*x(:,4);
b = uncertaintyBudget(power, inputs);  m = monteCarlo(power, inputs, 4e5, 1);
fprintf('%-26s %12s %12s %14s %10s\n', 'Quantity', 'value', 'u', 'contribution', 'share');
for k = 1:4, fprintf('%-26s %12.6g %12.3g %12.4f W %8.1f %%\n', inputs.name(k), inputs.value(k), inputs.u(k), b.table.contribution(k), b.share(k)); end
fprintf('GUM:         P = %.3f W, uc = %.4f W, k = %.3f (%.0f degrees of freedom), U = %.3f W\n', b.value, b.uc, b.k, b.freedom, b.U);
fprintf('Monte Carlo: P = %.3f W, u  = %.4f W, 95 %% interval +-%.3f W (400000 trials)\n', m.mean, m.u, diff(m.interval)/2);

%% 10. Virtual temperature instrument
fprintf('\n--- 10. Virtual Pt100 instrument at 100 degC, 200 readings ---\n');
cases = {'2 wires, 1 sample, 12 bits', 2, 1, 12; '4 wires, 1 sample, 12 bits', 4, 1, 12; '4 wires, 20 samples, 12 bits', 4, 20, 12; '4 wires, 20 samples, 8 bits', 4, 20, 8; '4 wires, 100 samples, 16 bits', 4, 100, 16};
fprintf('%-32s %12s %14s\n', 'Settings', 'mean error', 'std deviation');
fig = newFigure('Virtual instrument', [1200 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  ax1 = nexttile;  ax2 = nexttile;
stat = zeros(5, 2);
for k = 1:5
    s = struct('wires', cases{k,2}, 'average', cases{k,3}, 'bits', cases{k,4}, 'pickup', 0.02);
    y = measurementChain(repmat(100, 1, 200), s) - 100;  stat(k,:) = [mean(y) std(y)];
    fprintf('%-32s %10.3f K %12.3f K\n', cases{k,1}, mean(y), std(y));
    plot(ax1, y(1:60), 'Color', hue(k,:), 'LineWidth', 1.1, 'DisplayName', cases{k,1});
end
xlabel(ax1, 'Reading number');  ylabel(ax1, 'Error (K)');  title(ax1, 'Repeated readings');  legend(ax1, 'Location', 'southoutside', 'NumColumns', 2);
Tcal = [0 100 200 300];  s = struct('wires', 4, 'average', 100, 'bits', 16, 'pickup', 0.02);
shown = zeros(1, 4);  for k = 1:4, shown(k) = mean(measurementChain(repmat(Tcal(k), 1, 20), s, k)); end
c = calibrate(shown, Tcal, 1);  Tn = 10:20:290;  y = zeros(2, numel(Tn));
for k = 1:numel(Tn), r = mean(measurementChain(repmat(Tn(k), 1, 20), s, 50 + k));  y(:,k) = [r; c.apply(r)] - Tn(k); end
plot(ax2, Tn, y(1,:), 'o-', 'Color', hue(2,:), 'DisplayName', 'before calibration');  plot(ax2, Tn, y(2,:), 's-', 'Color', hue(1,:), 'DisplayName', 'after 4-point calibration');
xlabel(ax2, 'True temperature (°C)');  ylabel(ax2, 'Error (K)');  title(ax2, '4 wires, 100 samples, 16 bits');  legend(ax2, 'Location', 'northwest');
fprintf('Calibration at 4 points: largest error %.3f K before, %.3f K after\n', max(abs(y), [], 2));
exportFigure(fig, root, '09_virtual_instrument.png');
writeReport(root, b, inputs, m, cases, stat, max(abs(y), [], 2), hyst, rep);
try
    app = measurementApp();  drawnow;  pause(1);  exportapp(app.fig, fullfile(root, 'figures', '10_app.png'));  delete(app.fig);
    fprintf('Saved figure: figures/10_app.png (screenshot of measurementApp)\n');
catch problem
    fprintf('App screenshot not possible here: %s\n', problem.message);
end
clear logCleaner

function writeReport(root, b, inputs, m, cases, stat, cal, hyst, rep)
%WRITEREPORT  Measurement report generated from the results of this run.
f = fopen(fullfile(root, 'results', 'measurement_report.md'), 'w', 'n', 'UTF-8');  done = onCleanup(@() fclose(f));
fprintf(f, '# Measurement report (generated by `main_instrumentation.m`)\n\nAll instruments are simulated. No real device was measured.\n\n');
fprintf(f, '## 1. DC power, P = V Vs / Rs\n\n| Quantity | Value | Standard uncertainty | Share of variance |\n|---|---|---|---|\n');
for k = 1:height(inputs), fprintf(f, '| %s | %.6g | %.3g | %.1f %% |\n', inputs.name(k), inputs.value(k), inputs.u(k), b.share(k)); end
fprintf(f, '\n**P = (%.2f ± %.2f) W**, coverage factor k = %.2f, 95 %% level. Monte Carlo check: ± %.2f W.\n\n', b.value, b.U, b.k, diff(m.interval)/2);
fprintf(f, '## 2. Pressure sensor, 0–10 bar\n\n- Hysteresis: %.2f %% of full scale\n- Repeatability: %.3f %% of full scale (one standard deviation)\n\n', hyst, rep);
fprintf(f, '## 3. Temperature channel at 100 °C, 200 readings\n\n| Settings | Mean error (K) | Standard deviation (K) |\n|---|---|---|\n');
for k = 1:size(cases, 1), fprintf(f, '| %s | %.3f | %.3f |\n', cases{k,1}, stat(k,:)); end
fprintf(f, '\nLargest error from 10 to 290 °C: %.3f K before and %.3f K after calibration at four points.\n', cal);
end
