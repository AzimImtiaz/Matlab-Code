function tests = testSolarCell
%TESTSOLARCELL Checks for Project 09.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.cell = referenceCell();
t.TestData.p = cellParameters(referenceCell(), 1000, 298.15);
end

function testReferenceEndPoints(t)
verifyEqual(t, cellCurrent(t.TestData.p, 0), 9.0, 'AbsTol', 1e-6);
verifyEqual(t, openCircuitVoltage(t.TestData.p), 0.62, 'AbsTol', 1e-10);
verifyEqual(t, cellCurrent(t.TestData.p, 0.62), 0, 'AbsTol', 1e-9);
end

function testNewtonAgainstExplicitParametricCurve(t)
% Choosing the diode voltage Vd first makes the model explicit:
% I = Iph - I0*(exp(Vd/a)-1) - Vd/Rsh and V = Vd - I*Rs. No iteration needed.
for G = [50 200 1000]
    for T = [273.15 298.15 348.15]
        p = cellParameters(t.TestData.cell, G, T);
        Vd = linspace(0.05, openCircuitVoltage(p), 60);
        I = p.Iph - p.I0*(exp(Vd/p.a) - 1) - Vd/p.Rsh;
        verifyEqual(t, cellCurrent(p, Vd - I*p.Rs), I, 'AbsTol', 1e-9);
    end
end
end

function testIdealCellOpenCircuitFormula(t)
c = t.TestData.cell; c.Rsh = 1e12; c.Rs = 0;
p = cellParameters(c, 500, 298.15);
verifyEqual(t, openCircuitVoltage(p), p.a*log(p.Iph/p.I0 + 1), 'RelTol', 1e-9);
verifyEqual(t, cellCurrent(p, 0.5), p.Iph - p.I0*(exp(0.5/p.a) - 1), 'RelTol', 1e-9);
end

function testMaximumPowerPoint(t)
p = t.TestData.p; m = maximumPowerPoint(p);
V = linspace(0, m.Voc, 20001);
verifyEqual(t, m.P, max(V.*cellCurrent(p, V)), 'RelTol', 1e-7);
h = 1e-5; dI = (cellCurrent(p, m.V+h) - cellCurrent(p, m.V-h))/(2*h);
verifyEqual(t, dI, -m.I/m.V, 'RelTol', 1e-3);
verifyTrue(t, m.FF > 0.6 && m.FF < 0.85);
end

function testEnvironmentalTrends(t)
at = @(G, T) maximumPowerPoint(cellParameters(t.TestData.cell, G, T));
ref = at(1000, 298.15); dim = at(500, 298.15); hot = at(1000, 323.15);
verifyEqual(t, dim.Isc/ref.Isc, 0.5, 'RelTol', 1e-6);
verifyLessThan(t, dim.Voc, ref.Voc);
verifyLessThan(t, hot.Voc, ref.Voc);
verifyGreaterThan(t, hot.Isc, ref.Isc);
verifyLessThan(t, hot.P, ref.P);
slope = 1e3*(hot.Voc - ref.Voc)/25;                 % silicon: roughly -2 mV/K
verifyTrue(t, slope > -2.4 && slope < -1.7);
end

function testDarkCell(t)
p = cellParameters(t.TestData.cell, 0, 298.15); m = maximumPowerPoint(p);
verifyEqual(t, [m.Voc m.P], [0 0]);
verifyLessThan(t, cellCurrent(p, 0.5), 0);          % absorbs current like a diode
end

function testReverseAndForwardBias(t)
p = t.TestData.p;
verifyGreaterThan(t, cellCurrent(p, -1), p.Iph);
verifyLessThan(t, cellCurrent(p, 0.7), 0);
end

function testInvalidInputs(t)
c = t.TestData.cell;
verifyError(t, @() cellParameters(c, -1, 298), 'MATLAB:validators:mustBeNonnegative');
verifyError(t, @() cellParameters(c, 1000, 0), 'MATLAB:validators:mustBePositive');
verifyError(t, @() cellCurrent(t.TestData.p, NaN), 'MATLAB:validators:mustBeFinite');
end
