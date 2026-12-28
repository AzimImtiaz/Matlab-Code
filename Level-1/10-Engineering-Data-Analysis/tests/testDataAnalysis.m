function tests = testDataAnalysis
%TESTDATAANALYSIS Checks for Project 10. polyfit is a reference only.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
shared = fullfile(root, '..', '04-Numerical-Methods-Toolbox', 'src');
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(shared));
end

function testExactPolynomialIsRecovered(t)
x = (-2:3).'; y = 1 - 2*x + 3*x.^2;
model = fitPolynomial(x, y, 2);
verifyEqual(t, rawCoefficients(model), [1 -2 3], 'AbsTol', 1e-12);
verifyEqual(t, evaluatePolynomial(model, 10), 281, 'RelTol', 1e-12);
end

function testAgainstPolyfit(t)
d = makeDatasets(7);
for degree = 0:5
    model = fitPolynomial(d.wire.T, d.wire.R, degree);
    [p, ~, mu] = polyfit(d.wire.T, d.wire.R, degree);
    verifyEqual(t, evaluatePolynomial(model, d.wire.T), polyval(p, d.wire.T, [], mu), 'RelTol', 1e-10);
end
end

function testResidualsAreOrthogonal(t)
% At the least-squares minimum X'*(y - yFit) = 0.
d = makeDatasets(3); T = d.wire.T/300;
model = fitPolynomial(T, d.wire.R, 2);
r = d.wire.R - evaluatePolynomial(model, T);
verifyEqual(t, (T.^(0:2)).' * r, zeros(3,1), 'AbsTol', 1e-10);
end

function testMetricsByHand(t)
m = fitMetrics([1 2 3 4], [1 2 3 2]);
verifyEqual(t, [m.rmse m.mae m.maxError m.R2], [1 0.5 2 0.2], 'AbsTol', 1e-12);
verifyEqual(t, fitMetrics([1 2 3], [1 2 3]).R2, 1);
verifyTrue(t, isnan(fitMetrics([2 2], [2 2]).R2));
end

function testInterpolationMethodsAgree(t)
x = [0 1 2.5 4 5]; y = [1 3 -2 0 7]; xq = linspace(0, 5, 51);
yN = newtonInterpolation(x, y, xq);
verifyEqual(t, yN, lagrangeInterpolation(x, y, xq), 'AbsTol', 1e-10);
verifyEqual(t, newtonInterpolation(x, y, x), y, 'AbsTol', 1e-12);
end

function testDividedDifferencesByHand(t)
[~, c] = newtonInterpolation([1 2 4], [1 4 16], 0);     % y = x^2
verifyEqual(t, c, [1 3 1], 'AbsTol', 1e-14);
end

function testDatasetsAreReproducible(t)
a = makeDatasets(42); b = makeDatasets(42); other = makeDatasets(43);
verifyEqual(t, a.resistor.I, b.resistor.I);
verifyNotEqual(t, a.resistor.I, other.resistor.I);
end

function testParameterRecovery(t)
% Averaged over 200 data sets, the slope estimate must be unbiased.
slope = zeros(1, 200);
for s = 1:200
    d = makeDatasets(s);
    k = rawCoefficients(fitPolynomial(d.resistor.V, d.resistor.I, 1));
    slope(s) = k(2);
end
verifyEqual(t, mean(slope), 0.01, 'RelTol', 2e-3);
end

function testInvalidInputs(t)
verifyError(t, @() fitPolynomial([1 2], [1 2 3], 1), 'DataAnalysis:sizeMismatch');
verifyError(t, @() fitPolynomial([1 1 1], [1 2 3], 1), 'DataAnalysis:tooFewPoints');
verifyError(t, @() newtonInterpolation([1 1], [1 2], 1), 'DataAnalysis:repeatedPoint');
verifyError(t, @() fitPolynomial([1 2], [1 NaN], 1), 'MATLAB:validators:mustBeFinite');
end
