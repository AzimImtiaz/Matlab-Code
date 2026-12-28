function tests = testFieldSolver
%TESTFIELDSOLVER Level-2 Project 07 against analytical electrostatics.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function g = trough(n)
g = makeGrid([0 1], [0 1], 1/n);
g.fixed([1 end], :) = true;  g.fixed(:, [1 end]) = true;
g.V(end, 2:end-1) = 100;
end

function testTroughMatchesSeries(t)
g = trough(80);
s = solvePotential(g);
in = g.Y < 0.8 & g.X > 0 & g.X < 1;             % away from the corner jumps
exact = troughSeries(g.X, g.Y, 1, 1, 100, 100);
verifyEqual(t, s.V(in), exact(in), 'AbsTol', 0.05);
verifyEqual(t, s.V(41, 41), 25, 'AbsTol', 1e-9);   % symmetry gives exactly V0/4
end

function testErrorIsSecondOrder(t)
e = zeros(1, 2);  n = [20 40];
for k = 1:2
    g = trough(n(k));  s = solvePotential(g);
    j = [n(k)/4 + 1, n(k)/2 + 1];
    e(k) = abs(s.V(j(1), j(2)) - troughSeries(0.5, 0.25, 1, 1, 100, 60));
end
verifyEqual(t, e(1)/e(2), 4, 'AbsTol', 0.3);
end

function testManufacturedPoissonSolution(t)
% V = sin(pi x) sin(pi y) needs rho = 2 pi^2 e0 V.
g = makeGrid([0 1], [0 1], 1/60);
g.fixed([1 end], :) = true;  g.fixed(:, [1 end]) = true;
V = sin(pi*g.X).*sin(pi*g.Y);
g.rho = 2*pi^2*g.e0*V;
verifyEqual(t, solvePotential(g).V, V, 'AbsTol', 3e-4);
end

function testTwoDielectricLayers(t)
% One-dimensional field: D is continuous, layers are capacitors in series.
g = makeGrid([0 0.2], [0 1], 0.05);
g.fixed([1 end], :) = true;  g.V(end, :) = 10;
g.er(g.Yc < 0.4) = 4;                           % 0.4 m of er = 4, 0.6 m of air
s = solvePotential(g);
D = g.e0*10/(0.4/4 + 0.6);
verifyEqual(t, sum(s.q(end, :)), D*0.2, 'RelTol', 1e-10);
verifyEqual(t, s.Ey(1, 1)*4, s.Ey(end, 1), 'RelTol', 1e-10);
end

function testCoaxialCapacitance(t)
g = coaxialGrid(1e-3, 4e-3, 4e-3/160, 1, 2.3);
s = solvePotential(g);
C = 4*sum(s.q(g.V == 1));
verifyEqual(t, C, 2*pi*g.e0*2.3/log(4), 'RelTol', 0.01);
end

function testChargeAndEnergyGiveSameCapacitance(t)
g = plateCapacitorGrid(10e-3, 2e-3, 4, 10e-3, 0.25e-3);
s = solvePotential(g);
q = sum(s.q(g.fixed & g.V > 0));
verifyEqual(t, sum(s.q(:)), 0, 'AbsTol', 1e-12*q);       % no net charge
verifyEqual(t, 2*s.W, q, 'RelTol', 1e-10);               % C = 2W/V^2 = q/V
verifyEqual(t, s.q(~g.fixed), zeros(nnz(~g.fixed), 1), 'AbsTol', 1e-12*q);
end

function testPlateCapacitorMatchesMethodOfMoments(t)
g = plateCapacitorGrid(10e-3, 2e-3, 1, 40e-3, 0.25e-3);
C = 4*solvePotential(g).W;                               % both halves, 1 V
verifyEqual(t, C, stripCapacitance(10e-3, 2e-3, 200), 'RelTol', 0.03);
end

function testMethodOfMomentsLimits(t)
% Wide plates: e0*(w/d)*(1 + d/(pi*w)*(1 + ln(2*pi*w/d))).
% Narrow plates act as wires of radius w/4: pi*e0/ln(4*d/w).
e0 = 8.8541878128e-12;
wide = e0*100*(1 + (1 + log(200*pi))/(100*pi));
verifyEqual(t, stripCapacitance(100, 1, 400), wide, 'RelTol', 1e-3);
verifyEqual(t, stripCapacitance(0.01, 1, 200), pi*e0/log(400), 'RelTol', 1e-3);
end

function testRelaxationReachesDirectSolution(t)
g = trough(40);
w = 2/(1 + sin(pi/40));
[V, change] = relaxPotential(g, w, 1e-9, 2000);
verifyEqual(t, V, solvePotential(g).V, 'AbsTol', 1e-6);
[~, slow] = relaxPotential(g, 1, 1e-9, 20000);
verifyGreaterThan(t, numel(slow)/numel(change), 10);
end

function testProblemWithoutPotentialIsRejected(t)
verifyError(t, @() solvePotential(makeGrid([0 1], [0 1], 0.5)), 'solvePotential:floating');
end
