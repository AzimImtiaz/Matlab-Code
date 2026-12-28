function tests = testAntenna
%TESTANTENNA Level-3 Project 10: dipoles, arrays, polarisation, patch.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.theta = linspace(0, pi, 7201);
end

% --- Mathematics --------------------------------------------------------------
function testSineAndCosineIntegrals(t)
[S, C] = sinCosIntegral([1 pi 10 40]);                                          % Abramowitz and Stegun
verifyEqual(t, S(1:3), [0.946083070367 1.851937051982 1.658347594219], 'AbsTol', 1e-11);
Ci = 0.577215664901533 + log([1 10]) - C([1 3]);  verifyEqual(t, Ci, [0.337403922901 -0.045456433004], 'AbsTol', 1e-11);
verifyEqual(t, S(4), integral(@(x) sin(x)./x, 0, 40, 'AbsTol', 1e-12), 'AbsTol', 1e-9);
end

function testGaussNodesIntegratePolynomials(t)
[x, w] = gaussNodes(6);  for n = 0:11, verifyEqual(t, w.'*x.^n, (1 + (-1)^n)/(n + 1), 'AbsTol', 1e-13); end
end

function testDirectivityOfKnownPatterns(t)
verifyEqual(t, directivity(@(a, b) ones(size(a))), 1, 'RelTol', 1e-10);
verifyEqual(t, directivity(@(a, b) sin(a).^2), 1.5, 'RelTol', 1e-10);
verifyEqual(t, directivity(@(a, b) cos(a), 'half', true), 4, 'RelTol', 1e-10);
verifyEqual(t, directivity(@(a, b) sin(a).^2.*sin(b).^2), 3, 'RelTol', 1e-10);
end

% --- Dipoles ------------------------------------------------------------------
function testHalfWaveDipole(t)
k = 376.730313668/(120*pi);                       % textbooks use 120 pi for the wave impedance
r = dipoleImpedance(0.5);  verifyEqual(t, r.Z/k, 73.13 + 42.54i, 'AbsTol', 0.01);
verifyEqual(t, directivity(@(a, b) dipoleField(a, 0.5).^2), 1.6409, 'AbsTol', 1e-4);
b = beamProperties(t.TestData.theta, dipoleField(t.TestData.theta, 0.5).^2);  verifyEqual(t, [b.direction b.hpbw], [90 78.08], 'AbsTol', 0.02);
end

function testShortDipoleLimit(t)
L = 0.01;  verifyEqual(t, real(dipoleImpedance(L, 1e-4).Z), 20*pi^2*L^2, 'RelTol', 2e-3);
verifyEqual(t, directivity(@(a, b) dipoleField(a, L).^2), 1.5, 'RelTol', 1e-4);
b = beamProperties(t.TestData.theta, dipoleField(t.TestData.theta, L).^2);  verifyEqual(t, b.hpbw, 90, 'AbsTol', 0.05);
end

function testRadiationResistanceFromPattern(t)
% closed form with Si and Ci against integration of the radiated power
for L = [0.1 0.5 0.8 1 1.5 2.3]
    [~, P] = directivity(@(a, b) dipoleField(a, L).^2);  verifyEqual(t, dipoleImpedance(L).Rm, 376.730313668/(4*pi^2)*P, 'RelTol', 1e-8);
end
verifyError(t, @() dipoleImpedance(0.005, 1e-3), 'dipoleImpedance:thick');
end

function testMonopole(t)
D = directivity(@(a, b) dipoleField(a, 0.5).^2, 'half', true);  verifyEqual(t, D, 2*1.6409, 'AbsTol', 2e-4);
end

function testEfficiency(t)
% short dipole: triangular current, loss resistance Rs*l/(6*pi*a) at the feed
f = 1e6;  Rs = sqrt(pi*f*4e-7*pi/5.8e7);  L = 0.01;  a = 1e-5;  e = wireLoss(L, a, f).efficiency;
verifyEqual(t, e, 1/(1 + Rs*L/(6*pi*a)/(20*pi^2*L^2)), 'RelTol', 1e-2);
v = wireLoss([0.01 0.1 0.5], 1e-4, 30e6).efficiency;  verifyTrue(t, all(diff(v) > 0) && all(v < 1));
end

function testAgainstMethodOfMoments(t)
assumeTrue(t, license('test', 'Antenna_Toolbox') && exist('cylinder2strip', 'file') > 0);
f = 100e6;  lam = 299792458/f;  d = dipole('Length', 0.47*lam, 'Width', cylinder2strip(1e-3*lam));
verifyEqual(t, 10*log10(directivity(@(a, b) dipoleField(a, 0.47).^2)), max(pattern(d, f), [], 'all'), 'AbsTol', 0.05);
z = impedance(d, f);  y = dipoleImpedance(0.47).Z;                              % the assumed sinusoidal current gives a too small R
verifyEqual(t, imag(y), imag(z), 'AbsTol', 2);  verifyEqual(t, real(y), real(z), 'RelTol', 0.12);
end

function testMutualImpedance(t)
verifyEqual(t, mutualImpedance(1e-7), dipoleImpedance(0.5).Z, 'AbsTol', 1e-3);   % distance zero: self impedance
verifyEqual(t, mutualImpedance(0.5)/376.730313668*120*pi, -12.53 - 29.93i, 'AbsTol', 0.005);
for d = [0.2 0.5 0.9]                                                             % radiated power of the pair
    [~, P] = directivity(@(a, b) dipoleField(a, 0.5).^2.*abs(1 + exp(2i*pi*d*sin(a).*cos(b))).^2);
    verifyEqual(t, 376.730313668/(4*pi^2)*P, 2*real(dipoleImpedance(0.5).Z + mutualImpedance(d)), 'RelTol', 1e-8);
end
end

% --- Arrays -------------------------------------------------------------------
function testArrayFactorClosedForm(t)
a = 0.01:0.01:3.1;  psi = 2*pi*0.4*cos(a) + 0.7;
verifyEqual(t, abs(arrayFactor(a, ones(1, 7), 0.4, 0.7)), abs(sin(3.5*psi)./sin(psi/2))/7, 'AbsTol', 1e-12);
end

function testUniformArrayProperties(t)
for N = [2 5 10], verifyEqual(t, arrayDirectivity(ones(1, N), 0.5, 0), N, 'RelTol', 1e-10); end
b = beamProperties(t.TestData.theta, abs(arrayFactor(t.TestData.theta, ones(1, 10), 0.5)).^2);
verifyEqual(t, b.hpbw, 10.17, 'AbsTol', 0.05);  verifyEqual(t, b.sll, -12.97, 'AbsTol', 0.02);
verifyEqual(t, b.fnbw, 2*asind(1/5), 'AbsTol', 0.05);
end

function testArrayDirectivityByIntegration(t)
w = arrayWeights('chebyshev', 8, 25);
for d = [0.3 0.7], for beta = [0 1.1] %#ok<ALIGN>
    verifyEqual(t, arrayDirectivity(w, d, beta), directivity(@(a, b) abs(arrayFactor(a, w, d, beta)).^2), 'RelTol', 2e-4);
end, end
end

function testScanningAndEndFire(t)
b = beamProperties(t.TestData.theta, abs(arrayFactor(t.TestData.theta, ones(1, 12), 0.5, -pi*cosd(60))).^2);  verifyEqual(t, b.direction, 60, 'AbsTol', 0.03);
N = 10;  verifyEqual(t, arrayDirectivity(ones(1, N), 0.25, -pi/2), N, 'RelTol', 1e-9);
r = arrayDirectivity(ones(1, N), 0.25, -(pi/2 + pi/N))/N;  verifyGreaterThan(t, r, 1.7);  verifyLessThan(t, r, 1.85);     % theory 1.805 for long arrays
verifyEqual(t, abs(arrayFactor(0, ones(1, N), 1)), 1, 'AbsTol', 1e-12);          % grating lobe
end

function testTapers(t)
w = arrayWeights('chebyshev', 10, 20*log10(20));                                 % Balanis, Example 6.9: ratio 20. The book rounds z0,
verifyEqual(t, w(10:-1:6)/w(10), [1 1.357 1.974 2.496 2.798], 'RelTol', 0.01);        % which moves its values by up to 0.9 %; see also the chebwin test
b = beamProperties(t.TestData.theta, abs(arrayFactor(t.TestData.theta, w, 0.5)).^2);  verifyEqual(t, b.sll, -20*log10(20), 'AbsTol', 0.01);
verifyEqual(t, arrayWeights('binomial', 5), [1 4 6 4 1]/6, 'AbsTol', 1e-14);
b = beamProperties(t.TestData.theta, abs(arrayFactor(t.TestData.theta, arrayWeights('binomial', 8), 0.5)).^2);  verifyLessThan(t, max([b.sll -Inf], [], 'omitnan'), -200);
verifyEqual(t, arrayDirectivity(arrayWeights('binomial', 10), 0.5, 0), 5.392, 'AbsTol', 1e-3);   % Balanis, Example 6.8
verifyError(t, @() arrayWeights('taylor', 5), 'MATLAB:validators:mustBeMember');
end

function testChebyshevAgainstToolbox(t)
assumeTrue(t, license('test', 'Signal_Toolbox') && exist('chebwin', 'file') > 0);
for N = [7 12], verifyEqual(t, arrayWeights('chebyshev', N, 35), chebwin(N, 35).', 'AbsTol', 1e-10); end
end

function testPlanarArray(t)
F = planarField(0.3, 0.8, [1 1], 0.5, [0 0]);  verifyEqual(t, F, cos(0.3), 'AbsTol', 1e-12);
[P, T] = meshgrid(linspace(0, 2*pi, 181), linspace(0, pi/2, 181));  U = planarField(T, P, [8 8], 0.5, [0.5 1]).^2;
[~, k] = max(U(:));  verifyEqual(t, [T(k) P(k)], [0.5 1], 'AbsTol', 0.04);
D = directivity(@(a, b) planarField(a, b, [16 16], 0.5, [0 0]).^2, 'half', true);  verifyEqual(t, D, 4*pi*64, 'RelTol', 0.05);     % 4 pi A / lambda^2
end

% --- Polarisation and link ----------------------------------------------------
function testPolarisation(t)
p = polarisation([1; -1i]);  verifyEqual(t, p.sense, 'right');  verifyEqual(t, p.axialRatio, 1, 'AbsTol', 1e-7);
p = polarisation([1; 1]);  verifyEqual(t, p.sense, 'linear');  verifyEqual(t, p.tilt, 45, 'AbsTol', 1e-12);
E = [1; 0.6*exp(1i*0.9)];  p = polarisation(E);
e = real(E*exp(1i*(0:1e-4:2*pi)));  r = vecnorm(e);  verifyEqual(t, p.axialRatio, max(r)/min(r), 'RelTol', 1e-6);
verifyError(t, @() polarisation([0; 0]), 'polarisation:zero');
end

function testPolarisationLoss(t)
R = [1; -1i];  L = [1; 1i];  X = [1; 0];
verifyEqual(t, [polarisationLoss(R, R) polarisationLoss(L, L) polarisationLoss(X, X)], [1 1 1], 'AbsTol', 1e-12);
verifyEqual(t, [polarisationLoss(R, L) polarisationLoss(X, [0; 1])], [0 0], 'AbsTol', 1e-12);  verifyEqual(t, polarisationLoss(R, X), 0.5, 'AbsTol', 1e-12);
end

function testFriis(t)
verifyEqual(t, -10*log10(friis(1, 1, 1, 2.4e9, 1000)), 100.05, 'AbsTol', 0.01);
verifyEqual(t, friis(1, 2, 3, 1e9, 200)/friis(1, 2, 3, 1e9, 100), 0.25, 'RelTol', 1e-12);
end

% --- Patch --------------------------------------------------------------------
function testPatchAgainstBalanis(t)
p = patchDesign(10e9, 2.2, 1.588e-3);                                           % Examples 14.1 and 14.2
verifyEqual(t, 100*[p.W p.L p.dL], [1.186 0.906 0.081], 'AbsTol', 1.5e-3);  verifyEqual(t, p.eff, 1.972, 'AbsTol', 1e-3);
verifyEqual(t, [p.G1 p.G12], [0.00157 6.1683e-4], 'RelTol', 0.01);  verifyEqual(t, p.edge, 228.35, 'RelTol', 0.01);  verifyEqual(t, 100*p.y0, 0.3126, 'RelTol', 0.01);
verifyError(t, @() patchDesign(10e9, 2.2, 5e-3), 'patchDesign:height');
end

function testPatchPatterns(t)
p = patchDesign(2.45e9, 2.2, 1.588e-3);  a = 0:0.1:1.5;
verifyEqual(t, p.U(a, 0*a), p.E(a).^2, 'AbsTol', 1e-12);  verifyEqual(t, p.U(a, 0*a + pi/2), p.H(a).^2, 'AbsTol', 1e-12);
verifyTrue(t, 10*log10(p.D) > 6 && 10*log10(p.D) < 8.5);
end
