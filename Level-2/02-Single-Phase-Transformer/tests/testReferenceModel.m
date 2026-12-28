classdef testReferenceModel < matlab.unittest.TestCase
    % Comparison with MathWorks' Saturable Transformer block.
    properties, c, file, end
    methods (TestClassSetup)
        function setup(tc)
            tc.assumeTrue(license('test', 'Power_System_Blocks') == 1, ...
                'Simscape Electrical is not available.');
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            f = tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            tc.file = fullfile(f.Folder, 'transformer_under_test.slx');
            tc.c = equivalentCircuit(transformerData());
        end
    end
    methods (Test)
        function fullLoadMatches(tc)
            c = tc.c;
            ZL = c.d.VL^2/c.d.S*exp(1i*acos(0.8));
            buildReferenceModel(tc.file, c, ZL, 90, 0, 0.2);
            r = runReferenceModel(tc.file);
            s = solveCircuit(c, c.d.VH, ZL);
            t0 = 0.2 - 1/c.d.f;
            tc.verifyEqual(harmonicContent(r.t, r.v2, c.d.f, t0, 1)/sqrt(2), s.V2, 'RelTol', 1e-3);
            tc.verifyEqual(harmonicContent(r.t, r.i1, c.d.f, t0, 1)/sqrt(2), s.I1, 'RelTol', 1e-3);
        end
        function inrushWaveformMatches(tc)
            c = tc.c;
            buildReferenceModel(tc.file, c, Inf, 0, c.d.residual, 0.1);
            r = runReferenceModel(tc.file);
            m = simulateInrush(c, 0, c.d.residual, 0.1);
            tc.verifyEqual([r.t(1) r.t(end)], [0 0.1], 'AbsTol', 1e-9);
            t = linspace(0, 0.1, 5000);
            [tu, k] = unique(r.t);
            gap = max(abs(interp1(tu, r.i1(k), t) - interp1(m.t, m.i, t)));
            tc.log(1, sprintf('Largest inrush difference %.3g A of %.1f A peak', gap, m.peak));
            tc.verifyLessThan(gap, 0.01*m.peak);
        end
    end
end
