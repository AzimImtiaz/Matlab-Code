classdef testControl < matlab.unittest.TestCase
    % Closed-loop design targets and limits.
    properties, p, c, s, r, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.p = motorParameters();
            tc.c = designController(tc.p);
            tc.s = speedScenario(tc.p);
            tc.r = simulateClosedLoop(tc.p, tc.c, tc.s);
        end
    end
    methods (Test)
        function loopHasDesignedMargin(tc)
            [~, pm, ~, wc] = margin(linearModels(tc.p, tc.c).speedLoop);
            tc.verifyEqual(pm, 90 - 2*atand(1/5), 'AbsTol', 2);
            tc.verifyEqual(wc, tc.c.wcs, 'RelTol', 0.05);
        end
        function noSteadyStateErrorBeforeOrAfterLoad(tc)
            for t = [tc.s.tRef2 tc.s.tLoad tc.s.tEnd]
                k = find(tc.r.t <= t - 1e-6, 1, 'last');
                tc.verifyEqual(tc.r.w(k), tc.r.wref(k), 'RelTol', 1e-3);
            end
        end
        function limitsAreRespected(tc)
            tc.verifyLessThanOrEqual(max(abs(tc.r.iref)), tc.c.Imax*(1 + 1e-9));
            tc.verifyLessThanOrEqual(max(abs(tc.r.V)), tc.c.Vdc*(1 + 1e-9));
            tc.verifyLessThanOrEqual(max(abs(tc.r.ia)), 1.02*tc.c.Imax);
        end
        function noOvershootForSmallOrLargeSteps(tc)
            % Small steps stay linear; large ones hit the current limit.
            for rpm = [50 300 1000 1750]
                w = rpm*2*pi/60;
                q = struct('tRef1', 0.01, 'wRef1', w, 'tRef2', 0.31, 'wRef2', w, ...
                           'tLoad', 0.32, 'Tload', 0, 'tEnd', 0.33);
                y = simulateClosedLoop(tc.p, tc.c, q);
                tc.verifyLessThan(max(y.w), 1.01*w, sprintf('%d rpm step', rpm));
            end
        end
    end
end
