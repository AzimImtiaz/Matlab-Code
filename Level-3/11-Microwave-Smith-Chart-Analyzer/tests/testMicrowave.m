function tests = testMicrowave
%TESTMICROWAVE Level-3 Project 11: lines, reflection, matching networks.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function g = chain(varargin)
% input reflection of a chain of ABCD matrices with a load (last argument), 50 ohm
M = eye(2);  for k = 1:nargin-1, M = M*varargin{k}; end
Z = (M(1,1)*varargin{end} + M(1,2))/(M(2,1)*varargin{end} + M(2,2));  g = (Z - 50)/(Z + 50);
end
function M = piece(Z0, d), M = [cos(2*pi*d) 1i*Z0*sin(2*pi*d); 1i*sin(2*pi*d)/Z0 cos(2*pi*d)]; end

% --- Lines --------------------------------------------------------------------
function testCoaxClosedForms(t)
p = struct('a', 0.5e-3, 'b', 1.7e-3, 'er', 2.1, 'tand', 3e-4, 'sigma', 5.8e7);  r = lineConstants('coax', p, 5e9);
verifyEqual(t, real(r.Z0), 59.96/sqrt(2.1)*log(3.4), 'RelTol', 1e-3);
Rs = sqrt(pi*5e9*4e-7*pi/5.8e7);  a = Rs/(2*376.73/sqrt(2.1)*log(3.4))*(1/p.a + 1/p.b) + 2*pi*5e9*sqrt(2.1)/299792458*3e-4/2;
verifyEqual(t, r.loss, 8.6859*a, 'RelTol', 1e-4);  verifyEqual(t, r.wavelength, 299792458/5e9/sqrt(2.1), 'RelTol', 1e-3);
p.b = 0.1e-3;  verifyError(t, @() lineConstants('coax', p, 1e9), 'lineConstants:radius');
end

function testMicrostrip(t)
p = struct('w', 0.483e-3, 'h', 0.5e-3, 'er', 9.9, 'tand', 0, 'sigma', 5.8e7);  r = lineConstants('microstrip', p, 10e9);   % Pozar, Example 3.7
verifyEqual(t, real(r.Z0), 50, 'AbsTol', 0.6);  verifyEqual(t, r.eff, 6.665, 'AbsTol', 0.02);
for Z = [30 50 75 100], p.w = microstripWidth(Z, 3.5, 0.5e-3);  p.er = 3.5;  verifyEqual(t, real(lineConstants('microstrip', p, 1e9).Z0), Z, 'RelTol', 2e-3); end
verifyError(t, @() microstripWidth(900, 10, 1e-3), 'microstripWidth:range');
end

function testReflection(t)
r = reflection([50 0 Inf 100 25], 50);
verifyEqual(t, r.gamma, [0 -1 1 1/3 -1/3], 'AbsTol', 1e-15);  verifyEqual(t, r.vswr, [1 Inf Inf 2 2], 'AbsTol', 1e-12);
verifyEqual(t, r.absorbed([1 4]), [1 8/9], 'AbsTol', 1e-15);  verifyEqual(t, r.zmin([4 5]), [0.25 0], 'AbsTol', 1e-12);
verifyError(t, @() reflection(50, -1), 'MATLAB:validators:mustBePositive');
end

function testInputImpedance(t)
d = [0.05 0.1 0.2];  g = 2i*pi*d;
verifyEqual(t, inputImpedance(0, 50, g), 50i*tan(2*pi*d), 'AbsTol', 1e-10);  verifyEqual(t, inputImpedance(Inf, 50, g), -50i./tan(2*pi*d), 'AbsTol', 1e-10);
verifyEqual(t, inputImpedance(100+20i, 50, 0.5i*pi), 2500/(100+20i), 'AbsTol', 1e-10);
verifyEqual(t, inputImpedance(30-70i, 50, 1i*pi), 30-70i, 'AbsTol', 1e-10);
verifyEqual(t, inputImpedance(0, 50, 30), 50, 'AbsTol', 1e-9);                % long lossy line
Z = inputImpedance(75-20i, 50, 0.1 + 0.8i);  G = (25-20i)/(125-20i)*exp(-2*(0.1 + 0.8i));  verifyEqual(t, (Z-50)/(Z+50), G, 'AbsTol', 1e-14);
end

function testStandingWave(t)
ZL = 100+50i;  z = linspace(0, 0.5, 20001);  [V, I] = standingWave(z, ZL, 50, 2i*pi);  r = reflection(ZL, 50);
verifyEqual(t, max(abs(V))/min(abs(V)), r.vswr, 'RelTol', 1e-6);  [~, k] = min(abs(V));  verifyEqual(t, z(k), r.zmin, 'AbsTol', 5e-5);
verifyEqual(t, V./I, inputImpedance(ZL, 50, 2i*pi*z), 'RelTol', 1e-9);
verifyEqual(t, real(V.*conj(I)), r.absorbed/50*ones(size(z)), 'RelTol', 1e-9);   % same power everywhere
end

% --- Matching -----------------------------------------------------------------
function testQuarterWaveExamples(t)
q = quarterWave(10, 50);  verifyEqual(t, q.Z, 22.36, 'AbsTol', 0.01);  verifyEqual(t, q.bandwidth(0.2), 0.29, 'AbsTol', 0.005);     % Pozar 5.5
q = quarterWave(50, 100, 3);  verifyEqual(t, q.Z, [91.7 70.7 54.5], 'AbsTol', 0.05);  verifyEqual(t, q.bandwidth(0.05), 0.70, 'AbsTol', 0.01);  % 5.6
q = quarterWave(100, 50, 3, 0.05);  verifyEqual(t, q.Z, [57.5 70.7 87.0], 'AbsTol', 0.1);  verifyEqual(t, q.bandwidth(0.05), 1.01, 'AbsTol', 0.01);  % 5.7
verifyEqual(t, abs(quarterWave(200, 50).gamma([1 2])), [0 0.6], 'AbsTol', 1e-12);
end

function testTransformerAgainstMatrices(t)
q = quarterWave(150, 50, 2);
for x = [0.6 1.1], verifyEqual(t, q.gamma(x), chain(piece(q.Z(1), x/4), piece(q.Z(2), x/4), 150), 'AbsTol', 1e-12); end
q = quarterWave(80, 50, 3, 0.02);  verifyEqual(t, max(abs(q.gamma(linspace(1 - q.bandwidth(0.02)/2, 1 + q.bandwidth(0.02)/2, 501)))), 0.02, 'RelTol', 0.05);
end

function testSingleStubExample(t)
s = singleStub(60-80i, 50);                                                     % Pozar 5.2
verifyEqual(t, sort(s.d), [0.110 0.260], 'AbsTol', 1e-3);  verifyEqual(t, sort(s.short), [0.095 0.405], 'AbsTol', 1e-3);
s = singleStub(100+80i, 50, 'series');  verifyEqual(t, sort(s.d), [0.120 0.463], 'AbsTol', 1.5e-3);  verifyEqual(t, sort(s.open), [0.103 0.397], 'AbsTol', 1e-3);   % 5.3
end

function testStubsMatchEveryLoad(t)
rng(2);
for n = 1:200
    ZL = 10^(4*rand - 1) + 1i*400*(rand - 0.5);
    for kind = {'shunt', 'series'}
        s = singleStub(ZL, 50, kind{1});  for k = 1:2, for e = {'open', 'short'}, verifyLessThan(t, abs(stubReflection(s, k, e{1}, 1)), 1e-9); end, end
    end
end
s = singleStub(50, 50);  verifyLessThan(t, abs(stubReflection(s, 1, 'open', 1)), 1e-9);
s = singleStub(1/(0.02 + 0.01i), 50);  verifyLessThan(t, abs(stubReflection(s, 1, 'open', 1)), 1e-9);
verifyError(t, @() singleStub(20i, 50), 'singleStub:load');
end

function testDoubleStub(t)
s = doubleStub(60-80i, 50, 0.125);
for k = 1:2, verifyLessThan(t, abs(chain([1 0; 1i*s.B2(k)/50 1], piece(50, 0.125), [1 0; 1i*s.B1(k)/50 1], 60-80i)), 1e-12); end
verifyEqual(t, tan(2*pi*s.open1), s.B1, 'RelTol', 1e-9);
doubleStub(25.1, 50, 0.125);  verifyError(t, @() doubleStub(24.9, 50, 0.125), 'doubleStub:forbidden');   % limit g = 2
end

function testLSection(t)
s = lMatch(200-100i, 100);  verifyEqual(t, sort(s.X), [-122 122], 'AbsTol', 0.6);  verifyEqual(t, s.B(1)*100, 0.29, 'AbsTol', 0.005);        % Pozar 5.1
for ZL = [200-100i, 12+40i, 80, 30]
    s = lMatch(ZL, 50);
    for k = 1:2
        a = [1 1i*s.X(k); 0 1];  b = [1 0; 1i*s.B(k) 1];
        if strcmp(s.order, 'shunt at load'), g = chain(a, b, ZL); else, g = chain(b, a, ZL); end, verifyLessThan(t, abs(g), 1e-12);
    end
end
verifyError(t, @() lMatch(1i, 50), 'lMatch:load');
end

% --- Two-ports, transients, toolbox -------------------------------------------
function testScattering(t)
S = scattering(piece(50, 0.1), 50);  verifyEqual(t, S, [0 1; 1 0]*exp(-0.2i*pi), 'AbsTol', 1e-14);
S = scattering([1 30i; 0 1]*piece(80, 0.17), 50);  verifyEqual(t, S'*S, eye(2), 'AbsTol', 1e-12);  verifyEqual(t, S(1,2), S(2,1), 'AbsTol', 1e-14);
end

function testBounce(t)
time = linspace(0, 200e-9, 5000);  r = bounce(5, 25, 50, 200, 2e-9, time, [0 0.5 1]);
verifyEqual(t, r.V(:,end), [1; 1; 1]*5*200/225, 'AbsTol', 1e-6);
r = bounce(5, 50, 50, Inf, 2e-9, [1e-9 3e-9 5e-9], [0 1]);  verifyEqual(t, r.V, [2.5 2.5 5; 0 5 5], 'AbsTol', 1e-12);
end

function testAgainstRfToolbox(t)
assumeTrue(t, license('test', 'RF_Toolbox') && exist('z2gamma', 'file') > 0 && exist('abcd2s', 'file') > 0);
Z = [10+5i 75 200-90i];  verifyEqual(t, reflection(Z, 50).gamma, reshape(z2gamma(Z, 50), size(Z)), 'AbsTol', 1e-14);
M = [1 30i; 0 1]*piece(80, 0.17)*[1 0; 0.01+0.02i 1];  S = scattering(M, 50);  verifyEqual(t, S, abcd2s(M, 50), 'AbsTol', 1e-13);
Zi = (M(1,1)*75 + M(1,2))/(M(2,1)*75 + M(2,2));  verifyEqual(t, gammain(S, 50, 75), (Zi - 50)/(Zi + 50), 'AbsTol', 1e-13);
end

function testSmithDrawingRuns(t)
f = figure('Visible', 'off');  done = onCleanup(@() close(f));  ax = drawSmith(axes(f));  n = numel(findall(ax, 'Type', 'line'));  verifyEqual(t, n, 17);
end
