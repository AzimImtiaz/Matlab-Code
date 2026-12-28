function tests = testInstrumentation
%TESTINSTRUMENTATION Level-3 Project 08: sensors, converters, uncertainty.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

% --- Sensors against standard tables ------------------------------------------
function testPt100AgainstIec60751(t)
verifyEqual(t, rtdSensor([-200 -100 0 100 200 400 850]), [18.52 60.26 100 138.51 175.86 247.09 390.48], 'AbsTol', 0.005);
T = -200:7:850;  verifyEqual(t, rtdSensor(rtdSensor(T), 'inverse'), T, 'AbsTol', 1e-8);
verifyError(t, @() rtdSensor(900), 'rtdSensor:range');
end

function testThermocoupleAgainstNist(t)
verifyEqual(t, thermocoupleK([0 25 100 300 500 1000 1372]), [0 1 4.096 12.209 20.644 41.276 54.886], 'AbsTol', 0.0006);
T = 5:13:1370;  verifyEqual(t, thermocoupleK(thermocoupleK(T), 'inverse'), T, 'AbsTol', 1e-6);
verifyError(t, @() thermocoupleK(-5), 'thermocoupleK:range');
end

function testThermistor(t)
verifyEqual(t, thermistor(25), 1e4);  verifyEqual(t, thermistor(thermistor(0:10:100), 'inverse'), 0:10:100, 'AbsTol', 1e-9);
end

function testStrainBridge(t)
e = 1e-6;
for n = [1 2 4], verifyEqual(t, strainBridge(e, n), n/4*5*2.1*e, 'RelTol', 2e-6); end
verifyEqual(t, strainBridge(2e-3, 4), 5*2.1*2e-3, 'RelTol', 1e-12);          % full bridge is exactly linear
verifyEqual(t, strainBridge(0, 2, 'temperature', 0.01), 0, 'AbsTol', 1e-15);  % heat cancels
verifyGreaterThan(t, strainBridge(0, 1, 'temperature', 0.01), 1e-3);
verifyError(t, @() strainBridge(0, 3), 'MATLAB:validators:mustBeMember');
end

function testPositionSensors(t)
verifyEqual(t, displacementSensor([12 8.5 7 8.5 9.5], 'inductive'), [0 0 1 1 0]);
verifyEqual(t, displacementSensor(0, 'lvdt'), 0);  verifyEqual(t, displacementSensor(10, 'lvdt'), 5*(1 - 0.0025), 'RelTol', 1e-12);
verifyEqual(t, soundSpeed(20), 343.2, 'AbsTol', 0.1);
end

function testPressureHysteresis(t)
ideal = {'offset', 0, 'gain', 0, 'curvature', 0, 'noise', 0};
p = [0:10 9:-1:0];
verifyEqual(t, pressureSensor(p, ideal{:}, 'hysteresis', 0), 2*p, 'AbsTol', 1e-12);
v = pressureSensor(p, ideal{:}, 'hysteresis', 1);
verifyEqual(t, v(17) - v(5), 0.01*20, 'AbsTol', 1e-12);                      % same pressure, falling and rising
end

% --- Meters -------------------------------------------------------------------
function testLoading(t)
[r, v] = voltmeterReading(10, 1e4, 1e4, 1e4);  verifyEqual(t, [r v], [10/3 5], 'RelTol', 1e-12);
r = voltmeterReading(10, 1e4, 1e4, 1e12);  verifyEqual(t, r, 5, 'RelTol', 1e-7);
end

function testFormAndCrestFactors(t)
a = 2*pi*(0.5:99999.5)/1e5;
m = meterValues(sin(a));       verifyEqual(t, [m.form m.crest m.error], [pi/(2*sqrt(2)) sqrt(2) 0], 'AbsTol', 1e-6);
m = meterValues(sign(sin(a))); verifyEqual(t, [m.form m.crest], [1 1], 'AbsTol', 1e-9);
m = meterValues(asin(sin(a))); verifyEqual(t, [m.form m.crest], [2/sqrt(3) sqrt(3)], 'AbsTol', 1e-4);
end

function testPowerMeter(t)
fs = 1e4;  x = (0:1999)/fs;
p = powerMeter(100*sin(2*pi*50*x), 10*sin(2*pi*50*x - 1) + 4*sin(2*pi*250*x), fs);
verifyEqual(t, p.P, 500*cos(1), 'RelTol', 1e-12);  verifyEqual(t, p.S, 100*sqrt(116)/2, 'RelTol', 1e-12);
verifyEqual(t, p.energy, p.P*0.2/3.6e6, 'RelTol', 1e-12);
verifyError(t, @() powerMeter(1:3, 1:4, 1), 'powerMeter:length');
end

function testInstrumentTransformers(t)
% textbook approximations for small errors
c = instrumentTransformer('ct', 15);  Y = (15/25*(0.8 + 0.6i) + 0.15 + 0.05i)*(0.0040 - 0.0085i);
verifyEqual(t, c.ratioError, -100*real(Y), 'AbsTol', 0.02);  verifyEqual(t, c.phase, -imag(Y)*180/pi*60, 'AbsTol', 0.5);
b = instrumentTransformer('ct', [5 15 30]);  verifyTrue(t, all(diff(b.ratioError) < 0));
p = instrumentTransformer('pt', 1e-6);  verifyLessThan(t, abs(p.ratioError), 0.03);
end

function testScope(t)
m = scopeMeasure(3*sin(2*pi*50*(0:9999)/1e4 + 0.1), 1e4, 0);
verifyEqual(t, m.frequency, 50, 'RelTol', 1e-6);  verifyEqual(t, m.rms, 3/sqrt(2), 'RelTol', 1e-4);
x = 1 - exp(-(0:1e4)/1e3);  verifyEqual(t, scopeMeasure(x, 1).rise, 1e3*log(9), 'RelTol', 1e-3);
m = scopeMeasure(sin(2*pi*1.0*(0:3999)/0.9 + 0.1), 0.9, 0);  verifyEqual(t, m.frequency, 0.1, 'RelTol', 1e-3);   % alias
end

% --- Conditioning -------------------------------------------------------------
function testInstrumentationAmplifier(t)
r = instrumentationAmplifier(Inf, 0.01);
verifyEqual(t, r.commonMode, 0.01/2.01, 'RelTol', 1e-9);                     % exact divider result
verifyEqual(t, instrumentationAmplifier(505, 0).gain, 1 + 2*24.9e3/505, 'RelTol', 1e-12);
a = instrumentationAmplifier(505, 1e-3).cmrr - instrumentationAmplifier(Inf, 1e-3).cmrr;
verifyEqual(t, a, 20*log10(1 + 2*24.9e3/505), 'AbsTol', 1e-9);               % gain in the first stage raises CMRR
end

function testSampleHold(t)
v = sampleHold(@(x) 5*(x > 0), 1e-6, 'track', 1e-6, 'rc', 2e-7);  verifyEqual(t, v, 5*(1 - exp(-5)), 'RelTol', 0.03);
v = sampleHold(@(x) 0*x + 2, (1:20)*1e-5, 'droop', 50, 'hold', 1e-5);  verifyEqual(t, v(end), 2 - 5e-4, 'AbsTol', 1e-7);
ramp = sampleHold(@(x) 1e5*x, 1e-4, 'track', 5e-6, 'rc', 1e-7);  verifyEqual(t, ramp, 1e5*(1e-4 - 1e-7), 'RelTol', 1e-9);   % follows RC late
end

% --- Converters ---------------------------------------------------------------
function testIdealLadder(t)
for n = [1 4 8 12], verifyEqual(t, dacLevels(n, 5), (0:2^n - 1)*5/2^n, 'AbsTol', 1e-12); end
e = adcErrors(dacLevels(8, 5));  verifyLessThan(t, max(abs([e.dnl e.inl])), 1e-9);
end

function testLadderAgainstNodalAnalysis(t)
% independent solution of the 4-bit ladder with a conductance matrix
seed = 3;  s = RandStream('mt19937ar', 'Seed', seed);  R = 1e4*(1 + 0.05*randn(s, 1, 3));  L = 2e4*(1 + 0.05*randn(s, 1, 5));
G = diag([1/L(5) 0 0 0] + 1./L(1:4));
for k = 1:3, G([k k+1], [k k+1]) = G([k k+1], [k k+1]) + [1 -1; -1 1]/R(k); end
for code = [1 6 9 15]
    b = mod(floor(code./2.^(0:3)), 2);  v = G\(5*b./L(1:4)).';
    levels = dacLevels(4, 5, 0.05, seed);  verifyEqual(t, levels(code + 1), v(4), 'RelTol', 1e-12);
end
end

function testSarAdc(t)
v = linspace(0, 4.99, 3000);
verifyEqual(t, adcConvert(v, 'sar'), min(round(v/5*256), 255));
[c, tried] = adcConvert(3.2, 'sar');  verifyEqual(t, c, 164);  verifyEqual(t, numel(tried), 8);
x = 2.5 + 2.49*sin(2*pi*1237*(0:8191)/8192);
for n = [8 10 12], verifyEqual(t, effectiveBits(adcConvert(x, 'sar', 'levels', dacLevels(n, 5))), n, 'AbsTol', 0.08); end
verifyError(t, @() adcConvert(1, 'sar', 'levels', 1:5), 'adcConvert:levels');
end

function testDualSlopeRejectsMains(t)
f = @(a, h) adcConvert(@(x) 2 + 0.5*sin(2*pi*h*x + a), 'dual');
for a = 0:0.7:6, verifyEqual(t, [f(a, 50) f(a, 100)], [8000 8000]); end
verifyGreaterThan(t, abs(f(pi/2, 25) - 8000) + abs(f(0, 25) - 8000), 500);
end

% --- Calibration and uncertainty ----------------------------------------------
function testCalibrationAgainstPolyfit(t)
rng(1);  x = linspace(0, 20, 25);  y = 1 + 0.5*x + 0.01*x.^2 + 0.05*randn(1, 25);
for order = 1:2
    c = calibrate(x, y, order);  [p, S] = polyfit(x, y, order);  z = linspace(0, 20, 7);
    [v, d] = polyval(p, z, S);
    verifyEqual(t, c.apply(z), v, 'AbsTol', 1e-10);  verifyEqual(t, c.s, S.normr/sqrt(S.df), 'RelTol', 1e-9);
    verifyEqual(t, sqrt(c.u(z).^2 + c.s^2), d, 'RelTol', 1e-9);
end
verifyError(t, @() calibrate(1:3, 1:3, 2), 'calibrate:points');
end

function testUncertaintyAnalytic(t)
in = table(["a"; "b"], [3; 4], [0.1; 0.2], [Inf; Inf], ["normal"; "normal"], 'VariableNames', {'name', 'value', 'u', 'freedom', 'distribution'});
b = uncertaintyBudget(@(x) x(:,1).*x(:,2), in);
verifyEqual(t, b.uc, hypot(4*0.1, 3*0.2), 'RelTol', 1e-8);  verifyEqual(t, sum(b.share), 100, 'AbsTol', 1e-9);
verifyEqual(t, b.k, 1.96, 'AbsTol', 1e-3);
in.freedom = [9; Inf];  in.u = [0.1; 0];  b = uncertaintyBudget(@(x) x(:,1).*x(:,2), in);
verifyEqual(t, [b.freedom b.k], [9 2.262], 'AbsTol', 1e-3);                  % Student table
in.u = [-1; 0];  verifyError(t, @() uncertaintyBudget(@(x) x(1), in), 'uncertaintyBudget:negative');
end

function testGumAgainstMonteCarlo(t)
in = table(["V"; "I"; "k"], [230; 5; 1], [0.4; 0.02; 0.001], [Inf; Inf; Inf], ["uniform"; "normal"; "normal"], 'VariableNames', {'name', 'value', 'u', 'freedom', 'distribution'});
f = @(x) x(:,1).*x(:,2).*x(:,3);  b = uncertaintyBudget(f, in);  m = monteCarlo(f, in, 2e5, 5);
verifyEqual(t, m.u, b.uc, 'RelTol', 0.01);  verifyEqual(t, diff(m.interval)/2, b.U, 'RelTol', 0.02);
verifyEqual(t, m.samples, monteCarlo(f, in, 2e5, 5).samples);
end

% --- Virtual instrument -------------------------------------------------------
function testMeasurementChain(t)
s = struct('wires', 4, 'average', 100, 'bits', 16, 'pickup', 0.02);
verifyEqual(t, mean(measurementChain(repmat(150, 1, 50), s)), 150, 'AbsTol', 0.35);
two = s;  two.wires = 2;  d = mean(measurementChain(repmat(150, 1, 50), two)) - mean(measurementChain(repmat(150, 1, 50), s));
verifyEqual(t, d, 0.8/0.3733, 'RelTol', 0.02);                              % lead resistance / sensitivity at 150 degC
few = s;  few.average = 10;                                                  % 10 ms: half a mains period
verifyGreaterThan(t, std(measurementChain(repmat(150, 1, 50), few)), 5*std(measurementChain(repmat(150, 1, 50), s)));
end

function testAppBuildsAndUpdates(t)
try app = measurementApp(false); catch e, assumeFail(t, ['No graphics for uifigure: ' e.message]); end
clean = onCleanup(@() delete(app.fig));
app.T.Value = 200;  app.wires.Value = 4;  y = app.update();
verifyEqual(t, mean(y), 200, 'AbsTol', 0.8);  verifySubstring(t, app.reading.Text, 'degC');
end
