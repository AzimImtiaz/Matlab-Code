function tests = testTransformerDesign
%TESTTRANSFORMERDESIGN Level-2 Project 12 against theory and Projects 02 and 07.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
for p = {fullfile(root, 'src'), fullfile(root, '..', '02-Single-Phase-Transformer', 'src'), ...
        fullfile(root, '..', '07-Electrostatic-Field-Solver', 'src')}
    t.applyFixture(matlab.unittest.fixtures.PathFixture(p{1}));
end
s = designSpec();
[t.TestData.x, t.TestData.r] = optimiseDesign(s, 'lifetime');
t.TestData.s = s;
end

function testSteppedCore(t)
verifyEqual(t, steppedCore(1), 2/pi, 'AbsTol', 1e-10);                  % square
verifyEqual(t, steppedCore(2), 2*(sqrt(5) - 1)/pi, 'AbsTol', 1e-10);    % cruciform
verifyEqual(t, [steppedCore(3) steppedCore(4)], [0.851 0.886], 'AbsTol', 5e-4);
verifyEqual(t, [steppedCore(10) steppedCore(11)], [0.953 0.958], 'AbsTol', 5e-4);
end

function testLossValues(t)
s = t.TestData.s;  s.interest = 1e-9;           % no interest: simply the energy cost
[A, B] = lossValues(s);
verifyEqual(t, A, 8.76*s.energy*s.years, 'RelTol', 1e-6);
verifyEqual(t, B/A, 0.8^2*0.3, 'RelTol', 1e-12);
end

function testDesignEquations(t)
s = t.TestData.s;  x = t.TestData.x;  r = t.TestData.r;
verifyEqual(t, 4.44*s.f*r.B*r.Ai*x.N2, s.V2, 'RelTol', 1e-12);
verifyEqual(t, r.N1/x.N2, s.V1/s.V2, 'RelTol', 1e-3);
% Copper loss again, from volume and current density
v1 = r.N1*r.mH*r.a1;  v2 = x.N2*r.mL*r.a2;
verifyEqual(t, r.Pk, s.kEddy*s.rhoCu*(x.J1^2*v1 + x.J2^2*v2), 'RelTol', 1e-12);
verifyEqual(t, r.mCu, s.dCu*(v1 + v2), 'RelTol', 1e-12);
% Output equation S = 2.22*f*B*Ai*(copper section in the window)*J
Aw = (r.N1*r.a1*x.J1 + x.N2*r.a2*x.J2);
verifyEqual(t, 2.22*s.f*r.B*r.Ai*Aw, s.S, 'RelTol', 1e-3);
end

function testLimitsAreMet(t)
s = t.TestData.s;
for goal = {'price', 'lifetime'}
    [x, r] = optimiseDesign(s, goal{1});
    verifyLessThanOrEqual(t, [r.B x.J1 x.J2 r.Z], [s.Bmax s.Jmax*[1 1]*(1 + 1e-9) s.Z(2)]);
    verifyGreaterThanOrEqual(t, r.Z, s.Z(1));
    verifyEqual(t, mod(x.N2, 2), 0);
end
end

function testNoRandomDesignIsBetter(t)
% Two million random designs with continuous sizes must not beat the result.
s = t.TestData.s;  rng(12);  n = 2e6;
u = @(a, b) a + (b - a)*rand(n, 1);
g = struct('d', u(0.10, 0.17), 'N2', 2*randi([20 65], n, 1), 'J1', u(1e6, 4e6), 'J2', u(1e6, 4e6), 'Hw', u(0.15, 0.5));
r = evaluateDesign(s, g);
verifyGreaterThan(t, nnz(r.ok), 1e4);
verifyGreaterThan(t, min(r.lifetime(r.ok)), 0.998*t.TestData.r.lifetime);
r = evaluateDesign(s, setfield(g, 'd', u(0.09, 0.14))); %#ok<SFLD>
[~, p] = optimiseDesign(s, 'price');
verifyGreaterThan(t, min(r.price(r.ok)), 0.99*p.price);
end

function testNoSolutionIsReported(t)
s = t.TestData.s;  s.Z = [0.001 0.002];     % less than the resistance alone
verifyError(t, @() optimiseDesign(s, 'price'), 'optimiseDesign:none');
end

function testLeakageAgainstFieldSolver(t)
s = t.TestData.s;  r = t.TestData.r;  x = t.TestData.x;
b = round([r.bL r.bH]*1e3)*1e-3;
f = leakageField(s, b, x.Hw, r.Hc, 1e-3);
verifyEqual(t, f.L, f.rogowski, 'RelTol', 0.02);
g = leakageField(setfield(s, 'cEnd', 0), b, 0.4, 0.4, 0.5e-3); %#ok<SFLD>
verifyEqual(t, g.L, g.simple, 'RelTol', 2e-3);  % windings touch the yokes: no end effect
end

function testAgainstProject02(t)
% The finished design goes through the test-based model of Project 02.
s = t.TestData.s;  r = t.TestData.r;
I1 = s.S/s.V1;  I2 = s.S/s.V2;
d = struct('S', s.S, 'VH', s.V1, 'VL', s.V2, 'f', s.f);
d.oc = struct('V', s.V2, 'I', 0.01*I2, 'P', r.P0);          % 1 % no-load current
d.sc = struct('V', I1*r.Z*s.V1^2/s.S, 'I', I1, 'P', r.Pk);
for load_ = [0.5 1]
    q = loadPoint(equivalentCircuit(d), load_, 0.8);
    p = performance(s, r, load_, 0.8);
    verifyEqual(t, [p.eff p.regulation], [q.effA q.regulationA], 'RelTol', 1e-9);
    verifyEqual(t, p.eff, q.eff, 'AbsTol', 1e-3);
end
end
