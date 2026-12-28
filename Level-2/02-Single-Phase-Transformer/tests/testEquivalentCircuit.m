classdef testEquivalentCircuit < matlab.unittest.TestCase
    % Parameters and performance against published answers and power balance.
    properties, c, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.c = equivalentCircuit(transformerData());
        end
    end
    methods (Test)
        function seriesImpedanceMatchesTextbook(tc)
            % Umans, Example 2.6: 1.42 + j1.82 ohm on the HV side.
            tc.verifyEqual(tc.c.Req, 1.42, 'AbsTol', 0.01);
            tc.verifyEqual(tc.c.Xeq, 1.82, 'AbsTol', 0.01);
        end
        function shuntBranchMatchesTextbook(tc)
            % Umans, Example 2.3: 632 + j4370 ohm as a series impedance.
            tc.verifyEqual(tc.c.Zm, 632 + 4370i, 'RelTol', 0.01);
        end
        function windingsMatchTextbookSplit(tc)
            % Umans, Example 2.3: 0.72 + j0.92 and 0.70 + j0.90 ohm.
            tc.verifyEqual(tc.c.Z1, 0.72 + 0.92i, 'RelTol', 0.02);
            tc.verifyEqual(tc.c.Z2, 0.70 + 0.90i, 'RelTol', 0.02);
        end
        function fullLoadMatchesTextbook(tc)
            % Example 2.6 and Practice Problem 2.4 (rounded intermediate values).
            s = loadPoint(tc.c, 1, 0.8);
            tc.verifyEqual(100*s.effA, 98.0, 'AbsTol', 0.05);
            tc.verifyEqual(100*s.regulationA, 1.92, 'AbsTol', 0.03);
            tc.verifyEqual(100*loadPoint(tc.c, 1, 1).regulationA, 1.24, 'AbsTol', 0.03);
        end
        function testsReproduceTheirReadings(tc)
            r = virtualTests(tc.c);  d = tc.c.d;
            tc.verifyEqual([r.oc.I r.oc.P], [d.oc.I d.oc.P], 'RelTol', 0.005);
            tc.verifyEqual([r.sc.V r.sc.P], [d.sc.V d.sc.P], 'RelTol', 0.005);
        end
        function powerBalances(tc)
            s = loadPoint(tc.c, [0.25 0.5 1 1.25], [1 0.8 -0.8 0.6]);
            tc.verifyEqual(s.Pin, s.Pout + s.Pcore + s.Pcopper, 'RelTol', 1e-12);
        end
        function loadPointAgreesWithNetworkSolution(tc)
            % Independent route: apply the calculated V1 to the same load.
            c = tc.c;  s = loadPoint(c, 0.75, 0.8);
            ZL = c.d.VL^2/(0.75*c.d.S)*exp(1i*acos(0.8));
            n = solveCircuit(c, s.V1, ZL);
            tc.verifyEqual([n.V2 n.Pin n.I1], [c.d.VL s.Pin s.I1], 'RelTol', 1e-10);
        end
        function optimumPointsAreOptimal(tc)
            o = optimumPoints(tc.c);
            x = linspace(0.05, 1.5, 20001);
            [~, k] = max(loadPoint(tc.c, x, 0.8).effA);
            tc.verifyEqual(o.xMaxEff, x(k), 'AbsTol', 2e-4);
            tc.verifyEqual(loadPoint(tc.c, 1, o.pfZeroReg).regulationA, 0, 'AbsTol', 1e-12);
            pf = linspace(0.01, 1, 20001);
            [~, k] = max(loadPoint(tc.c, 1, pf).regulationA);
            tc.verifyEqual(o.pfMaxReg, pf(k), 'AbsTol', 0.02);
        end
    end
end
