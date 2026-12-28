classdef testReferenceMachine < matlab.unittest.TestCase
    % Open-loop ode45 model against the MathWorks DC Machine block.
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
        end
    end
    methods (Test)
        function mathworksMachineMatchesOde(tc)
            tc.assumeTrue(license('test', 'Power_System_Blocks') == 1, ...
                'Simscape Electrical is not available.');
            tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            p = motorParameters();
            g = struct('duration', {0.5 0.4}, 'V', p.Vrated, 'Rext', 0, ...
                       'Tload', {0 p.Trated}, 'Iswitch', NaN);
            w0 = 1;                 % rad/s, avoids sgn(0) chatter in the block
            a = simulateOpenLoop(p, g, [0; w0]);
            b = runReferenceMachine(p, w0, 0.5, 0.9);
            [ew, ei] = largestDifference(a, b, 0.9);
            tc.log(1, sprintf('MathWorks DC Machine vs ode45: %.2g rad/s, %.2g A', ew, ei));
            tc.verifyLessThan(ew, 0.05);
            tc.verifyLessThan(ei, 0.05);
        end
    end
end
