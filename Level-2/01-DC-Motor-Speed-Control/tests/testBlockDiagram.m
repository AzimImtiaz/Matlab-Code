classdef testBlockDiagram < matlab.unittest.TestCase
    % Closed-loop ode45 model against the Simulink block diagram.
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
        end
    end
    methods (Test)
        function blockDiagramMatchesOde(tc)
            % Build into a temporary folder so the committed .slx is untouched.
            f = tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            p = motorParameters();  c = designController(p);  s = speedScenario(p);
            a = simulateClosedLoop(p, c, s);
            file = fullfile(f.Folder, 'block_diagram_under_test.slx');
            buildSimulinkModel(file, p, c, s);
            b = runSimulinkModel(file);
            [ew, ei] = largestDifference(a, b, s.tEnd);
            tc.log(1, sprintf('Block diagram vs ode45: %.2g rad/s, %.2g A', ew, ei));
            tc.verifyLessThan(ew, 0.02);
            tc.verifyLessThan(ei, 0.1);
        end
        function truncatedLogIsRejected(tc)
            a = struct('t', [0;1], 'w', [0;1], 'ia', [0;1]);
            b = struct('t', [0.5;1], 'w', [0;1], 'ia', [0;1]);
            tc.verifyError(@() largestDifference(a, b, 1), 'largestDifference:coverage');
        end
    end
end
