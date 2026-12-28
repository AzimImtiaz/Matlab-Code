function tests = testOdeSolver
%TESTODESOLVER Checks for Project 05 against exact solutions.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.solvers = {@eulerMethod, @modifiedEulerMethod, @rungeKutta4};
end

function testSingleStepByHand(t)
% y' = y, y(0) = 1, h = 1: the methods give 2, 2.5 and 65/24.
expected = [2, 2.5, 65/24];
for k = 1:3
    [~, Y] = t.TestData.solvers{k}(@(t,y) y, [0 1], 1, 1);
    verifyEqual(t, Y(end), expected(k), 'RelTol', 1e-14);
end
end

function testObservedOrder(t)
f = @(t,y) -2*y + sin(t);
exact = @(t) (2*sin(t) - cos(t))/5 + 6/5*exp(-2*t);
for k = 1:3
    e = zeros(1,2);
    for j = 1:2
        [x, Y] = t.TestData.solvers{k}(f, [0 2], 1, 0.05/2^(j-1));
        e(j) = max(abs(Y - exact(x)));
    end
    verifyEqual(t, log2(e(1)/e(2)), 2^(k-1), 'AbsTol', 0.15);
end
end

function testPolynomialExactness(t)
% Euler is exact for y' = 1, modified Euler for y' = 2t, RK4 for y' = 4t^3.
slopes = {@(t,y) 1, @(t,y) 2*t, @(t,y) 4*t^3};
for k = 1:3
    [x, Y] = t.TestData.solvers{k}(slopes{k}, [0 2], 0, 0.5);
    verifyEqual(t, Y, x.^k + (k == 3)*(x.^4 - x.^3), 'AbsTol', 1e-12);
end
end

function testSecondOrder(t)
[x, Y] = rungeKutta4(@(t,x) [x(2); 10 - 2*x(2) - 5*x(1)], [0 6], [0;0], 0.01);
verifyEqual(t, Y(:,1), 2 - 2*exp(-x).*(cos(2*x) + 0.5*sin(2*x)), 'AbsTol', 1e-7);
end

function testCoupledSystem(t)
[x, Y] = rungeKutta4(@(t,x) [-2 1; 1 -2]*x, [0 5], [2;0], 0.01);
verifyEqual(t, Y, [exp(-x)+exp(-3*x), exp(-x)-exp(-3*x)], 'AbsTol', 1e-8);
end

function testStabilityLimits(t)
f = @(t,y) -10*y;
stable = [0.19 0.19 0.27]; unstable = [0.21 0.21 0.29];
for k = 1:3
    [~, S] = t.TestData.solvers{k}(f, [0 100*stable(k)], 1, stable(k));
    [~, U] = t.TestData.solvers{k}(f, [0 100*unstable(k)], 1, unstable(k));
    verifyLessThan(t, abs(S(end)), 1);
    verifyGreaterThan(t, abs(U(end)), 1);
end
end

function testAmplificationMatchesSolvers(t)
names = {'euler', 'modifiedEuler', 'rk4'};
for k = 1:3
    [~, Y] = t.TestData.solvers{k}(@(t,y) -10*y, [0 0.15], 1, 0.15);
    verifyEqual(t, Y(end), amplificationFactor(names{k}, -1.5), 'RelTol', 1e-12);
end
end

function testInvalidInputs(t)
f = @(t,y) y;
verifyError(t, @() eulerMethod(f, [0 1], 1, 0.3), 'OdeSolver:badStep');
verifyError(t, @() eulerMethod(f, [1 0], 1, 0.1), 'OdeSolver:badInterval');
verifyError(t, @() rungeKutta4(f, [0 1], 1, -0.1), 'MATLAB:validators:mustBePositive');
verifyError(t, @() amplificationFactor('ode45', 1), 'MATLAB:validators:mustBeMember');
end
