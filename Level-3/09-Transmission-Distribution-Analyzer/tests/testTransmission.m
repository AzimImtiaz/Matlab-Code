function tests = testTransmission
%TESTTRANSMISSION Level-3 Project 09: lines, distribution, mechanics.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
c = conductorData();  t.TestData.c = c;
t.TestData.p = lineParameters(c, [0 15; 8 15; 16 15], 50);
end

% --- Line parameters ----------------------------------------------------------
function testParametersAgainstTextbook(t)
% Grainger and Stevenson, Examples 4.4 and 5.2: Drake, 20/20/38 ft, 60 Hz
c = t.TestData.c;  ft = 0.3048;  x = 19*ft;  h = sqrt(20^2 - 19^2)*ft;
p = lineParameters(c, [-x 10; 0 10 + h; x 10], 60);
verifyEqual(t, p.gmd/ft, 24.8, 'AbsTol', 0.05);
verifyEqual(t, 2*pi*60*p.L*1609.344, 0.788, 'AbsTol', 0.001);                % ohm/mile
verifyEqual(t, p.C, 8.8466e-12, 'RelTol', 2e-3);
end

function testEarthAgainstPotentialMatrix(t)
% transposed line from the full potential coefficient matrix
c = t.TestData.c;  xy = [0 9; 5 12; 11 10];  e0 = 8.8541878128e-12;  B = zeros(3);
for i = 1:3, for j = 1:3 %#ok<ALIGN>
    d = hypot(xy(i,1) - xy(j,1), xy(i,2) - xy(j,2));  if i == j, d = c.radius; end
    B(i,j) = log(hypot(xy(i,1) - xy(j,1), xy(i,2) + xy(j,2))/d)/(2*pi*e0);
end, end
exact = 1/(mean(diag(B)) - (B(1,2) + B(1,3) + B(2,3))/3);
p = lineParameters(c, xy, 50, 'earth', true);  q = lineParameters(c, xy, 50);
verifyEqual(t, p.C, exact, 'RelTol', 1e-9);  verifyGreaterThan(t, p.C, q.C);
end

function testBundleAndSkinEffect(t)
c = t.TestData.c;  xy = [0 20; 10 20; 20 20];
one = lineParameters(c, xy, 50);  two = lineParameters(c, xy, 50, 'bundle', 2, 'spacing', 0.45);  four = lineParameters(c, xy, 50, 'bundle', 4, 'spacing', 0.45);
verifyEqual(t, two.gmrL, sqrt(c.gmr*0.45), 'RelTol', 1e-12);
verifyEqual(t, four.gmrL, (c.gmr*0.45^2*0.45*sqrt(2))^(1/4), 'RelTol', 1e-12);
verifyLessThan(t, [two.L four.L], [one.L two.L]);  verifyGreaterThan(t, two.C, one.C);
verifyEqual(t, lineParameters(c, xy, 1e-3).skin, 1, 'AbsTol', 1e-9);
verifyTrue(t, one.skin > 1 && one.skin < 1.05);
verifyError(t, @() lineParameters(c, [0 9; 0.01 9; 5 9], 50), 'lineParameters:geometry');
end

% --- Line models --------------------------------------------------------------
function testMatrixIdentities(t)
p = t.TestData.p;
for model = {'short', 'pi', 't', 'long'}
    M = lineMatrix(p.z, p.y, 2.5e5, model{1});
    verifyEqual(t, det(M), 1 + 0i, 'AbsTol', 1e-12);  verifyEqual(t, M(1,1), M(2,2), 'AbsTol', 1e-14);
end
end

function testLongLineAgainstManySections(t)
p = t.TestData.p;  M = lineMatrix(p.z, p.y, 4e5);  N = lineMatrix(p.z, p.y, 1000, 'pi')^400;
verifyEqual(t, N./M, ones(2), 'AbsTol', 1e-5);
halves = lineMatrix(p.z, p.y, 1.5e5)*lineMatrix(p.z, p.y, 2.5e5);  verifyEqual(t, halves./M, ones(2), 'AbsTol', 1e-12);
end

function testShortLineFormula(t)
r = sendingEnd(element('series', 5 + 20i), 66e3, 20e6, 0.8);
I = 20e6/(sqrt(3)*66e3*0.8);
verifyEqual(t, r.loss, 3*I^2*5, 'RelTol', 1e-9);
verifyEqual(t, r.regulation, 100*sqrt(3)*I*(5*0.8 + 20*0.6)/66e3, 'RelTol', 0.03);   % approximate formula
verifyLessThan(t, sendingEnd(element('series', 5 + 20i), 66e3, 20e6, -0.6).regulation, 0);
verifyError(t, @() sendingEnd(eye(2), 1e3, 1, 0), 'sendingEnd:pf');
end

function testFerrantiAndSurgeLoading(t)
p = t.TestData.p;  M = lineMatrix(1i*imag(p.z), 1i*imag(p.y), 3e5);  b = abs(p.gamma);
verifyEqual(t, 1/abs(M(1,1)), 1/cos(imag(sqrt(1i*imag(p.z)*1i*imag(p.y)))*3e5), 'RelTol', 1e-12);
Zc = sqrt(imag(p.z)/imag(p.y));  V = lineProfile(1i*imag(p.z), 1i*imag(p.y), linspace(0, 4e5, 50), 230e3, 230e3/sqrt(3)/Zc);
verifyEqual(t, V, 230e3*ones(1, 50), 'RelTol', 1e-12);                        % flat at natural load
verifyEqual(t, 2*pi/b/1e3, 6000, 'RelTol', 0.05);                             % wavelength at 50 Hz in km
end

function testReceivingVoltageInverts(t)
p = t.TestData.p;  M = lineMatrix(p.z, p.y, 2e5);  r = sendingEnd(M, 220e3, 1.5e8, 0.9);
Q = 1.5e8*tan(acos(0.9));
verifyEqual(t, receivingVoltage(M, r.Vs, 1.5e8, Q), 220e3, 'RelTol', 1e-9);
verifyTrue(t, isnan(receivingVoltage(M, 230e3, 5e9, 0)));
X = 50;  verifyEqual(t, receivingVoltage(element('series', 1i*X), 1e5, 1e5^2/(2*X)*(1 - 1e-12), 0), 1e5/sqrt(2), 'RelTol', 1e-5);  % nose point
end

% --- Voltage control ----------------------------------------------------------
function testCompensators(t)
E = 0.7:0.01:1.3;  X = 0.25;
for kind = {'svc', 'statcom'}
    r = compensatorResponse(kind{1}, E, X);  verifyEqual(t, r.V, E - X*r.I, 'AbsTol', 1e-12);
    free = abs(r.V - (1 + 0.03*r.I)) < 1e-9;  verifyTrue(t, any(free) && any(~free));
end
s = compensatorResponse('svc', 0.7, X);  c = compensatorResponse('statcom', 0.7, X);
verifyEqual(t, s.I/s.V, -0.5, 'AbsTol', 1e-12);  verifyEqual(t, c.I, -0.5);
verifyGreaterThan(t, c.V, s.V);                                               % STATCOM holds its current at low voltage
end

function testTapChanger(t)
r = simulateTap([ones(1, 5) 0.93*ones(1, 40)]);
verifyLessThanOrEqual(t, abs(r.V(end) - 1), 0.0125);  verifyEqual(t, r.operations, r.tap(end));
r = simulateTap(0.7*ones(1, 60));  verifyEqual(t, r.tap(end), 8);             % end position
verifyError(t, @() simulateTap(1, 'band', 0.001), 'simulateTap:hunting');
end

% --- Distribution -------------------------------------------------------------
function testDistributorAgainstNodalSolution(t)
L = 300;  r = 5e-4;  taps = [60 40; 150 70; 240 30];  u = 0.4;
d = distributor(L, r, taps, u, 230, 226);
n = 3000;  g = n/(r*L);  x = (0:n)*L/n;  J = u*L/n*ones(1, n+1);  J([1 end]) = J(1)/2;
for k = 1:3, [~, i] = min(abs(x - taps(k,1)));  J(i) = J(i) + taps(k,2); end
A = spdiags(g*[-1 2 -1].*ones(n-1, 1), -1:1, n-1, n-1);  q = -J(2:n).';  q(1) = q(1) + g*230;  q(end) = q(end) + g*226;
verifyEqual(t, d.voltage(x(2:n)), (A\q).', 'AbsTol', 1e-5);
verifyEqual(t, d.Ia + d.Ib, 140 + 0.4*300, 'RelTol', 1e-12);
verifyError(t, @() distributor(100, r, [120 5], 0, 230), 'distributor:position');
end

function testDistributorTextbookForms(t)
d = distributor(200, 1e-3, zeros(0, 2), 0.5, 230);
verifyEqual(t, 230 - d.minimum, 100*0.2/2, 'RelTol', 1e-9);                   % I R / 2
verifyEqual(t, d.loss, 100^2*0.2/3, 'RelTol', 1e-5);                          % I^2 R / 3
d = distributor(200, 1e-3, zeros(0, 2), 0.5, 230, 230);
verifyEqual(t, 230 - d.minimum, 100*0.2/8, 'RelTol', 1e-9);  verifyEqual(t, d.position, 100, 'AbsTol', 0.05);
end

function testFeederAgainstPublishedResults(t)
f = feeder33();  r = radialFlow(f);
verifyEqual(t, sum(f.S)/1e3, 3715 + 2300i);
verifyEqual(t, r.loss/1e3, 202.7, 'AbsTol', 0.1);
[v, k] = min(abs(r.V));  verifyEqual(t, [v k], [0.9131 18], 'AbsTol', 1e-4);
b = radialFlow(f, [7 9 14 32 37]);  verifyEqual(t, b.loss/1e3, 139.55, 'AbsTol', 0.05);
end

function testTwoLoadFlowMethodsAgree(t)
f = feeder33();
for s = [0 0.5 1 2]
    a = radialFlow(f, f.open, s);  b = meshedFlow(f, f.open, s);
    verifyEqual(t, a.V, b.V, 'AbsTol', 1e-8);  verifyEqual(t, a.loss, b.loss, 'AbsTol', 1e-2);
    verifyEqual(t, real(a.supply), s*real(sum(f.S)) + a.loss, 'AbsTol', 1);     % power balance
end
verifyLessThan(t, meshedFlow(f, []).loss, radialFlow(f, [7 9 14 32 37]).loss);
verifyError(t, @() radialFlow(f, 1:5), 'radialFlow:tree');
verifyError(t, @() radialFlow(f, [33 34 35 36]), 'radialFlow:tree');
verifyError(t, @() radialFlow(f, f.open, 10), 'radialFlow:divergence');
end

function testCopperTable(t)
v = copperVolume(0.8).volume.';                                                % textbook table
verifyEqual(t, v, [1 0.25 0.3125 [2 0.5 0.5 0.5833]/0.64], 'AbsTol', 1e-3);
end

% --- Mechanics and insulators -------------------------------------------------
function testCatenary(t)
s = sagTension(300, 16, 28e3);
verifyEqual(t, s.sag, 28e3/16*(cosh(300*16/2/28e3) - 1), 'RelTol', 1e-10);
verifyEqual(t, s.sag, s.parabola, 'RelTol', 2e-3);  verifyEqual(t, s.length, 300 + 8*s.sag^2/900, 'AbsTol', 1e-3);
u = sagTension(400, 16, 28e3, 30);  x = linspace(0, 400, 20001);
verifyEqual(t, u.y(400), 30, 'AbsTol', 1e-9);  verifyEqual(t, u.sag, max(30*x/400 - u.y(x)), 'AbsTol', 1e-6);
[~, k] = min(u.y(x));  verifyEqual(t, x(k), u.lowest, 'AbsTol', 0.05);
end

function testChangeOfStateFromConductorLength(t)
c = t.TestData.c;  L = 300;  w1 = 9.80665*c.mass;  w2 = conductorLoad(c, 0.01, 400).total;
verifyEqual(t, changeOfState(c, L, 28e3, w1, 15, w1, 15), 28e3, 'RelTol', 1e-9);
H = changeOfState(c, L, 28e3, w1, 15, w2, -5);                                  % compare unstressed catenary lengths
free = @(H, w, T) sagTension(L, w, H).length/(1 + H/(c.E*c.area))/(1 + c.alpha*(T - 15));
exact = fzero(@(h) free(h, w2, -5) - free(28e3, w1, 15), [2e4 2e5]);
verifyEqual(t, H, exact, 'RelTol', 0.01);
verifyLessThan(t, changeOfState(c, L, 28e3, w1, 15, w1, 75), 28e3);
end

function testInsulatorString(t)
s = insulatorString(3, 0.1);                                                    % textbook: 1, 1.1, 1.31
verifyEqual(t, s.share/s.share(1), [1 1.1 1.31], 'AbsTol', 1e-12);
verifyEqual(t, s.efficiency, 100*3.41/3/1.31, 'RelTol', 1e-12);
verifyEqual(t, sum(insulatorString(10, 0.1, 0.05).share), 1, 'AbsTol', 1e-12);
verifyEqual(t, insulatorString(8, 0).efficiency, 100, 'RelTol', 1e-12);
e = arrayfun(@(n) insulatorString(n, 0.1).efficiency, 1:12);  verifyTrue(t, all(diff(e) < 0));
verifyGreaterThan(t, insulatorString(10, 0.1, 0.08).efficiency, insulatorString(10, 0.1).efficiency);
end
