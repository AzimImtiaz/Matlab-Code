function tests = testEmFields
%TESTEMFIELDS Checks for Project 07 against field laws and exact formulas.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function testCoulombLaw(t)
[Ex, Ey, Ez, V] = pointChargeField(1e-9, [0 0 0], 1, 0, 0);
verifyEqual(t, [Ex Ey Ez V], [8.98755179 0 0 8.98755179], 'RelTol', 1e-8);
end

function testSymmetryPoints(t)
pos = [-0.05 0 0; 0.05 0 0];
[Ex, Ey] = pointChargeField([1 1]*1e-9, pos, 0, 0, 0);
verifyEqual(t, [Ex Ey], [0 0], 'AbsTol', 1e-9);
[~, ~, ~, V] = pointChargeField([1 -1]*1e-9, pos, 0, 0.3, 0.1);
verifyEqual(t, V, 0, 'AbsTol', 1e-9);
end

function testFieldIsMinusGradient(t)
q = [2 -1]*1e-9; pos = [0 0 0; 0.1 0.05 0]; p = [0.2 -0.1 0.15]; h = 1e-5;
[Ex, Ey, Ez] = pointChargeField(q, pos, p(1), p(2), p(3));
g = zeros(1,3);
for k = 1:3
    d = zeros(1,3); d(k) = h;
    [~,~,~,vp] = pointChargeField(q, pos, p(1)+d(1), p(2)+d(2), p(3)+d(3));
    [~,~,~,vm] = pointChargeField(q, pos, p(1)-d(1), p(2)-d(2), p(3)-d(3));
    g(k) = (vp - vm)/(2*h);
end
verifyEqual(t, [Ex Ey Ez], -g, 'RelTol', 1e-6);
end

function testGaussLaw(t)
eps0 = 8.8541878128e-12;
verifyEqual(t, sphereFlux([1 -2 3]*1e-9, [0.01 0 0; -0.02 0.01 0; 0 0 0.03], 0.1), 2e-9/eps0, 'RelTol', 1e-4);
verifyEqual(t, sphereFlux(1e-9, [0.3 0 0], 0.1), 0, 'AbsTol', 0.05);
end

function testWireFieldAndDirection(t)
[Bx, By] = longWireField(10, 0.05, 0);
verifyEqual(t, [Bx By], [0 40e-6], 'RelTol', 1e-12);
[Bx, By] = longWireField(10, 0, 0.05);
verifyEqual(t, [Bx By], [-40e-6 0], 'RelTol', 1e-12);
end

function testAmpereLaw(t)
% Line integral round a square that contains the wire equals mu0*I.
n = 20000; s = ((1:n) - 0.5)/n*2 - 1; ds = 2/n;
[bx1, ~] = longWireField(5, s, -1 + 0*s);  [~, by2] = longWireField(5, 1 + 0*s, s);
[bx3, ~] = longWireField(5, s, 1 + 0*s);   [~, by4] = longWireField(5, -1 + 0*s, s);
total = sum(bx1 + by2 - bx3 - by4)*ds;
verifyEqual(t, total, 4e-7*pi*5, 'RelTol', 1e-6);
end

function testBiotSavartFiniteWire(t)
a = 0.05; L = 1;
B = biotSavart([zeros(2001,2) linspace(-L/2, L/2, 2001).'], 10, [a 0 0]);
verifyEqual(t, B(2), 4e-7*pi*10/(2*pi*a)*(L/2)/hypot(L/2, a), 'RelTol', 1e-4);
verifyEqual(t, B([1 3]), [0 0], 'AbsTol', 1e-15);
end

function testLoopCentre(t)
phi = linspace(0, 2*pi, 721).';
B = biotSavart([0.1*cos(phi) 0.1*sin(phi) 0*phi], 3, [0 0 0]);
verifyEqual(t, B(3), 4e-7*pi*3/(2*0.1), 'RelTol', 1e-4);
end

function testSolenoid(t)
coil = solenoidPath(0.02, 0.2, 100);
B = biotSavart(coil, 2, [0 0 0]);
verifyEqual(t, B(3), solenoidAxisField(2, 0.02, 0.2, 100, 0), 'RelTol', 5e-3);
verifyEqual(t, solenoidAxisField(2, 0.02, 200, 1e5, 0), 4e-7*pi*500*2, 'RelTol', 1e-6);
end

function testSingularPointsAndInvalidInputs(t)
verifyTrue(t, isnan(pointChargeField(1, [0 0 0], 0, 0, 0)));
verifyTrue(t, isnan(longWireField(1, 0, 0)));
verifyError(t, @() pointChargeField([1 2], [0 0 0], 1, 1, 1), 'EmField:sizeMismatch');
verifyError(t, @() longWireField(1, [1 2], 1), 'EmField:sizeMismatch');
verifyError(t, @() biotSavart([0 0 0], 1, [1 0 0]), 'EmField:shortPath');
verifyError(t, @() solenoidPath(-1, 1, 10), 'MATLAB:validators:mustBePositive');
end
