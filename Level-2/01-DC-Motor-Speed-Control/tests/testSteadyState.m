classdef testSteadyState < matlab.unittest.TestCase
    % Closed-form operating points, power balance and starter design.
    properties, p, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.p = motorParameters();
        end
    end
    methods (Test)
        function parametersReproduceNameplate(tc)
            % Equations + block constants must give back 1750 rpm at 240 V.
            s = steadyState(tc.p, tc.p.Vrated, tc.p.Trated);
            tc.verifyEqual(s.w, tc.p.wRated, 'RelTol', 0.01);
            tc.verifyEqual(s.Pshaft, tc.p.Prated, 'RelTol', 0.01);
        end
        function satisfiesBothEquations(tc)
            p = tc.p;
            s = steadyState(p, 200, 12, 1.5, 0.8);
            dx = motorDerivatives(setfield(p, 'K', 0.8*p.K), [s.ia; s.w], 200, 1.5, 12); %#ok<SFLD>
            tc.verifyEqual(dx, [0; 0], 'AbsTol', 1e-8);
        end
        function powerBalances(tc)
            s = steadyState(tc.p, [120 180 240], tc.p.Trated);
            tc.verifyEqual(s.Pin, s.Pshaft + s.PcuA + s.Pfield + s.Pfric, 'RelTol', 1e-12);
        end
        function speedDropIsRTOverKSquared(tc)
            % Slope of the torque-speed line, dw/dT = -Ra/(K^2 + Ra*B).
            s = steadyState(tc.p, 240, [5 15]);
            slope = -tc.p.Ra/(tc.p.K^2 + tc.p.Ra*tc.p.B);
            tc.verifyEqual(diff(s.w)/10, slope, 'RelTol', 1e-10);
        end
        function impossiblePointIsNaN(tc)
            s = steadyState(tc.p, 20, tc.p.Trated);
            tc.verifyTrue(isnan(s.w));
        end
        function starterResistancesAreGeometric(tc)
            st = designStarter(tc.p);
            tc.verifyEqual(st.Rtotal(1), tc.p.Vrated/st.I1, 'RelTol', 1e-12);
            tc.verifyEqual(st.Rtotal(end), tc.p.Ra, 'RelTol', 1e-12);
            tc.verifyEqual(st.Rtotal(1:end-1)./st.Rtotal(2:end), ...
                           repmat(st.I1/st.I2, 1, st.n), 'RelTol', 1e-12);
            tc.verifyGreaterThanOrEqual(st.I2, 1.1*tc.p.Irated);
            tc.verifyEqual(sum(st.sections), st.Rext(1), 'RelTol', 1e-12);
        end
    end
end
