function tests = testPowerElectronics
%TESTPOWERELECTRONICS Level-3 Project 02 against closed-form theory, energy
%   balances and Simscape Electrical.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
s = converterSpec();
t.TestData.s = s;
s.rL = 0;  s.Ron = 0;  s.Vd = 0;  s.rd = 0;
t.TestData.ideal = s;
t.TestData.names = {'buck', 'boost', 'buck-boost', 'cuk', 'sepic'};
end

% --- DC-DC converters -------------------------------------------------------
function testIdealGainOfAllTopologies(t)
for name = t.TestData.names
    m = converterModel(name{1}, t.TestData.ideal);
    for D = [0.3 0.5 0.7]
        r = steadyConverter(m, D);
        verifyEqual(t, r.mode, 'CCM');
        verifyEqual(t, r.Vo, m.gain(D)*24, 'RelTol', 2e-3, sprintf('%s at %g', name{1}, D));
    end
end
end

function testRippleFormulas(t)
for name = t.TestData.names
    r = steadyConverter(converterModel(name{1}, t.TestData.ideal), 0.5);
    q = idealRipple(name{1}, t.TestData.ideal, 0.5);
    verifyEqual(t, r.rippleI, q.di, 'RelTol', 0.02, name{1});
    verifyEqual(t, r.rippleV, q.dv, 'RelTol', 0.03, name{1});
end
end

function testVoltSecondAndChargeBalance(t)
for name = t.TestData.names                     % state repeats after one period
    r = steadyConverter(converterModel(name{1}, t.TestData.s), 0.4);
    verifyEqual(t, r.x(:, end), r.x(:, 1), 'RelTol', 1e-9);
end
end

function testPowerBalance(t)
for name = t.TestData.names                     % input = output + every loss
    for D = [0.2 0.6]
        r = steadyConverter(converterModel(name{1}, t.TestData.s), D);
        loss = r.loss.inductor + r.loss.switchOn + r.loss.diode;
        verifyEqual(t, r.Pin, r.Pout + loss, 'RelTol', 1e-4, name{1});
        verifyLessThan(t, r.eff, r.effConduction);
    end
end
end

function testCriticalInductance(t)
for name = {'buck', 'boost', 'buck-boost'}
    s = t.TestData.ideal;  s.R = 100;
    Lc = idealRipple(name{1}, s, 0.4).Lcrit;
    s.L = 1.03*Lc;  verifyEqual(t, steadyConverter(converterModel(name{1}, s), 0.4).mode, 'CCM');
    s.L = 0.97*Lc;  verifyEqual(t, steadyConverter(converterModel(name{1}, s), 0.4).mode, 'DCM');
end
end

function testDiscontinuousGain(t)
% Textbook DCM gains with K = 2 L f/R
s = t.TestData.ideal;  s.R = 200;  s.C = 1e-3;  D = 0.3;  K = 2*s.L*s.fsw/s.R;
gain = @(n) steadyConverter(converterModel(n, s), D).Vo/s.Vin;
verifyEqual(t, gain('buck'), 2/(1 + sqrt(1 + 4*K/D^2)), 'RelTol', 1e-3);
verifyEqual(t, gain('boost'), (1 + sqrt(1 + 4*D^2/K))/2, 'RelTol', 1e-3);
verifyEqual(t, gain('buck-boost'), D/sqrt(K), 'RelTol', 1e-3);
end

function testStartupSettlesAtSteadyState(t)
for name = t.TestData.names
    m = converterModel(name{1}, t.TestData.s);
    r = simulateStartup(m, 0.4, 3000);
    verifyEqual(t, mean(r.vo(end-99:end)), steadyConverter(m, 0.4).Vo, 'RelTol', 1e-3, name{1});
end
end

function testSimscapeAgrees(t)
assumeTrue(t, license('test', 'Simulink') && license('test', 'Power_System_Blocks'), ...
    'Simscape Electrical is not installed.');
f = t.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
for name = {'buck', 'boost'}
    file = fullfile(f.Folder, [name{1} '_under_test.slx']);
    buildSwitchedModel(file, name{1}, t.TestData.s, 0.4, 2e-3);
    ref = runSwitchedModel(file);
    mine = simulateStartup(converterModel(name{1}, t.TestData.s), 0.4, 200);
    [x, k] = unique(ref.t);
    verifyEqual(t, interp1(x, ref.vo(k), mine.t, 'linear', 'extrap'), mine.vo, 'AbsTol', 0.01*max(mine.vo));
end
end

function testInvalidInputs(t)
verifyError(t, @() converterModel('zeta', t.TestData.s), 'converterModel:name');
verifyError(t, @() steadyConverter(converterModel('buck', t.TestData.s), 1.2), 'MATLAB:validators:mustBeLessThan');
s = t.TestData.s;  s.R = 1000;
verifyError(t, @() steadyConverter(converterModel('cuk', s), 0.4), 'steadyConverter:dcm');
end

% --- Rectifiers -------------------------------------------------------------
function testContinuousRectifierVoltage(t)
for c = {1 'full' 230; 1 'half' 230; 3 'full' 400; 3 'half' 400}.'
    for alpha = [0 45 80]
        r = rectifier(c{1}, c{2}, alpha, c{3}, 10, 2);
        verifyEqual(t, r.Vo, rectifierTheory(c{1}, c{2}, alpha, c{3}), 'RelTol', 2e-3);
        verifyTrue(t, r.continuous);
    end
end
end

function testResistiveLoadFormulas(t)
Vm = sqrt(2)*230;
r = rectifier(1, 'full', 60, 230, 10, 0);       % current stops at each voltage zero
verifyEqual(t, r.Vo, Vm/pi*(1 + cosd(60)), 'RelTol', 1e-5);
r = rectifier(3, 'full', 90, 400, 10, 0);
verifyEqual(t, r.Vo, 3*sqrt(2)*400/pi*(1 + cosd(150)), 'RelTol', 1e-5);
end

function testRectifierPowerBalance(t)
for c = {1 'full' 50; 1 'half' 100; 3 'full' 40; 3 'half' 110}.'
    r = rectifier(c{1}, c{2}, c{3}, 400, 10, 0.05);
    verifyEqual(t, r.P, r.Pload, 'RelTol', 1e-9);
    verifyEqual(t, r.Vo, 10*r.Io, 'RelTol', 1e-3);          % no mean voltage on L
end
end

function testSixPulseSupplyCurrent(t)
r = rectifier(3, 'full', 35, 400, 10, 10);      % nearly constant load current
c = abs(harmonics(r.is, 13))/abs(harmonics(r.is, 1));
verifyEqual(t, c([5 7 11 13]).', 1./[5 7 11 13], 'AbsTol', 2e-3);
verifyEqual(t, c([2 3 4 6 9]).', zeros(1, 5), 'AbsTol', 1e-3);
verifyEqual(t, r.displacement, cosd(35), 'AbsTol', 1e-3);
verifyEqual(t, r.pf, 3/pi*cosd(35), 'RelTol', 2e-3);
end

function testBackEmfStopsCurrent(t)
r = rectifier(1, 'full', 0, 230, 5, 0, 200);
b = asind(200/(sqrt(2)*230));
verifyEqual(t, mean(r.io > 0), (180 - 2*b)/180, 'AbsTol', 1e-3);
end

% --- Inverters ----------------------------------------------------------------
function testSquareWaveSpectrum(t)
r = inverter('square', 100);
k = 1:2:25;
verifyEqual(t, abs(r.V(k)).', 400./(pi*k), 'RelTol', 1e-4);
verifyEqual(t, sqrt((pi^2/8) - 1), totalDistortion(harmonics(r.v, 4000)), 'RelTol', 2e-3);
end

function testPwmFundamentalIsLinear(t)
for m = [0.2 0.6 1]
    verifyEqual(t, abs(inverter('bipolar', 100, m, 45).V(1)), 100*m, 'RelTol', 2e-3);
    verifyEqual(t, abs(inverter('unipolar', 100, m, 45).V(1)), 100*m, 'RelTol', 2e-3);
    verifyEqual(t, abs(inverter('pwm3', 100, m, 45).V(1)), 50*m, 'RelTol', 2e-3);
end
end

function testPwmCarrierHarmonicsMatchBesselTheory(t)
% Bipolar PWM: amplitude at the carrier is 4/pi*J0(m*pi/2)*Vdc
m = 0.8;  mf = 45;
V = abs(inverter('bipolar', 100, m, mf).V);
verifyEqual(t, V(mf), 400/pi*besselj(0, m*pi/2), 'RelTol', 5e-3);
verifyEqual(t, V(mf + 2), 400/pi*besselj(2, m*pi/2), 'RelTol', 1e-2);
U = abs(inverter('unipolar', 100, m, mf).V);    % cancels around mf, remains around 2 mf
verifyLessThan(t, U(mf), 0.2);
verifyEqual(t, U(2*mf + 1), 200/pi*besselj(1, m*pi), 'RelTol', 1e-2);
end

function testSixStepHasNoTripleHarmonics(t)
r = inverter('sixstep', 100);
verifyEqual(t, abs(r.V(1)), 200/pi, 'RelTol', 1e-4);
verifyLessThan(t, abs(r.V([3 9 15])), 0.02);
verifyEqual(t, abs(r.V([5 7])).', 200/pi./[5 7], 'RelTol', 1e-3);
end

function testInverterPowerAndCurrent(t)
for type = {'square', 'bipolar', 'unipolar', 'sixstep', 'pwm3'}
    r = inverter(type{1}, 400, 0.8, 21, 10, 20e-3, 50);
    verifyEqual(t, r.P, r.Pbridge, 'RelTol', 1e-4, type{1});
    verifyEqual(t, r.I(1), r.V(1)/(10 + 2i*pi*50*20e-3), 'RelTol', 1e-5);
end
end

function testDevices(t)
d = deviceData();
r = thyristorPulse(d.thyristor, 100, 20, 0.1, 0, 0);
x = @(g) thyristorPulse(d.thyristor, 100, 20, 0.1, g, 0).latched;
verifyEqual(t, [x(0.99*r.minPulse) x(1.01*r.minPulse)], [false true]);
verifyEqual(t, deviceLoss(d.igbt, 10, 0.5, 1e4), 0.5*(9 + 2.5) + 6, 'RelTol', 1e-12);
end
