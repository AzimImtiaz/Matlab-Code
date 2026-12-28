function tests = testNumericalMethods
%TESTNUMERICALMETHODS Checks for Project 04. Built-ins are references only.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.G = [0.2 -0.05 0; -0.05 0.175 -0.1; 0 -0.1 0.15];
end

function testRootsOfSqrtTwo(t)
f = @(x) x.^2 - 2;
verifyEqual(t, bisectionMethod(f, 0, 2), sqrt(2), 'AbsTol', 1e-10);
verifyEqual(t, falsePositionMethod(f, 0, 2), sqrt(2), 'AbsTol', 1e-9);
verifyEqual(t, newtonRaphson(f, @(x) 2*x, 1), sqrt(2), 'AbsTol', 1e-12);
end

function testBisectionIterationCount(t)
% The half-bracket (b-a)/2^k first drops below tol at k = ceil(log2((b-a)/tol)).
[~, h] = bisectionMethod(@(x) x - 0.3, 0, 1, 1e-6);
verifyEqual(t, height(h), ceil(log2(1/1e-6)));
end

function testRootAtEndPoint(t)
verifyEqual(t, bisectionMethod(@(x) x, 0, 1), 0);
verifyEqual(t, bisectionMethod(@(x) x - 1, 0, 1), 1);
verifyEqual(t, falsePositionMethod(@(x) x, 0, 1), 0);
end

function testNewtonIsQuadratic(t)
[~, h] = newtonRaphson(@(x) x.^2 - 2, @(x) 2*x, 2);
e = abs(h.Estimate - sqrt(2));
verifyEqual(t, e(3)/e(2)^2, 1/(2*sqrt(2)), 'RelTol', 0.02);
end

function testLinearSolvers(t)
G = t.TestData.G; b = [2; 0; 1];
verifyEqual(t, gaussElimination(G, b), G\b, 'RelTol', 1e-12);
[L, U, P] = luDecomposition(G);
verifyEqual(t, luSolve(L, U, P, b), G\b, 'RelTol', 1e-12);
verifyEqual(t, gaussSeidel(G, b, [], 1e-12), G\b, 'RelTol', 1e-10);
end

function testOneByOneSystem(t)
[L, U, P] = luDecomposition(4);
verifyEqual(t, [gaussElimination(4, 8), luSolve(L, U, P, 8), gaussSeidel(4, 8)], [2 2 2]);
end

function testZeroPivotNeedsRowSwap(t)
A = [0 2 1; 1 1 1; 2 1 0]; xTrue = [1; 2; 3];
verifyEqual(t, gaussElimination(A, A*xTrue), xTrue, 'AbsTol', 1e-12);
[L, U, P] = luDecomposition(A);
verifyEqual(t, L*U, P*A, 'AbsTol', 1e-12);
verifyTrue(t, istril(L) && istriu(U));
end

function testPivotingLimitsRoundOff(t)
% Without pivoting this system gives x1 = 0 instead of 1.
x = gaussElimination([1e-20 1; 1 1], [1; 2]);
verifyEqual(t, x, [1; 1], 'AbsTol', 1e-12);
end

function testIntegrationExactness(t)
verifyEqual(t, trapezoidalRule(@(x) 3*x + 1, 0, 2, 1), 8, 'AbsTol', 1e-12);
verifyEqual(t, simpsonOneThird(@(x) x.^3 - x, 0, 2, 2), 2, 'AbsTol', 1e-12);
end

function testIntegrationOrder(t)
e = @(rule, n) abs(rule(@exp, 0, 1, n) - (exp(1) - 1));
verifyEqual(t, log2(e(@trapezoidalRule, 20)/e(@trapezoidalRule, 40)), 2, 'AbsTol', 0.01);
verifyEqual(t, log2(e(@simpsonOneThird, 20)/e(@simpsonOneThird, 40)), 4, 'AbsTol', 0.01);
end

function testLineFit(t)
[m, k, R2] = fitLine([0 1 2 3], [1 3 5 7]);
verifyEqual(t, [m k R2], [2 1 1], 'AbsTol', 1e-12);
[m, k] = fitLine([1 2 3], [2 2 5]);           % hand result: m = 1.5, c = 0
verifyEqual(t, [m k], [1.5 0], 'AbsTol', 1e-12);
end

function testLagrange(t)
x = [0 1 3 4]; p = @(x) x.^3 - 2*x + 1;
verifyEqual(t, lagrangeInterpolation(x, p(x), [0 0.5 2 4]), p([0 0.5 2 4]), 'AbsTol', 1e-11);
end

function testInvalidInputs(t)
verifyError(t, @() bisectionMethod(@(x) x.^2 + 1, 0, 1), 'NumericalMethods:noSignChange');
verifyError(t, @() bisectionMethod(@(x) x, 1, -1), 'NumericalMethods:badInterval');
verifyError(t, @() newtonRaphson(@(x) x.^2 + 1, @(x) 2*x, 0), 'NumericalMethods:zeroSlope');
verifyError(t, @() newtonRaphson(@(x) x.^2 + 1, @(x) 2*x, 0.7), 'NumericalMethods:noConvergence');
verifyError(t, @() gaussElimination([1 2; 2 4], [1; 2]), 'NumericalMethods:singular');
verifyError(t, @() luDecomposition([1 2 3; 4 5 6]), 'NumericalMethods:notSquare');
verifyError(t, @() simpsonOneThird(@sin, 0, 1, 3), 'NumericalMethods:oddIntervals');
verifyError(t, @() lagrangeInterpolation([1 1], [2 3], 1), 'NumericalMethods:repeatedPoint');
verifyError(t, @() fitLine([2 2], [1 3]), 'NumericalMethods:repeatedPoint');
end

function testGaussSeidelWarnsAndFails(t)
state = warning('off', 'NumericalMethods:notDominant');
restore = onCleanup(@() warning(state));
verifyError(t, @() gaussSeidel([1 3; 4 1], [1; 1]), 'NumericalMethods:noConvergence');
clear restore
verifyWarning(t, @() gaussSeidel([1 1; 0.5 1], [1; 1]), 'NumericalMethods:notDominant');
end
