classdef testBraking < matlab.unittest.TestCase
    % Braking against momentum and energy balances.
    properties (TestParameter)
        method = {'dynamic', 'plugging', 'regenerative'}
    end
    properties, motor, control, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.motor = motorParameters();
            tc.control = designController(tc.motor);
        end
    end
    methods (Test)
        function currentLimitAndStop(tc, method)
            p = tc.motor;
            b = simulateBraking(p, tc.control, method, p.wRated, 0.01*p.wRated);
            tc.verifyLessThanOrEqual(max(abs(b.ia)), 1.005*tc.control.Imax);
            tc.verifyLessThan(min(b.ia), -0.8*tc.control.Imax);
            tc.verifyEqual(b.w(end), 0.01*p.wRated, 'RelTol', 0.02);
        end
        function energyBalances(tc, method)
            % supply + kinetic energy released = copper + resistor + friction
            p = tc.motor;
            b = simulateBraking(p, tc.control, method, p.wRated, 0.01*p.wRated);
            released = p.J*(b.w(1)^2 - b.w(end)^2)/2 + p.La*(b.ia(1)^2 - b.ia(end)^2)/2;
            used = trapz(b.t, p.Ra*b.ia.^2 + p.B*b.w.^2 + p.Tf*b.w.*tanh(b.w/p.wSmooth));
            tc.verifyEqual(b.Esupply + released, used + b.Eresistor, 'AbsTol', 0.5);
        end
        function pluggingEnergyMatchesClosedForm(tc)
            % Without friction, K*int(ia)dt = -J*dw, so Esupply = V*J*dw/K.
            p = tc.motor;  p.Tf = 0;  p.B = 0;
            b = simulateBraking(p, tc.control, 'plugging', p.wRated, 0.01*p.wRated);
            tc.verifyEqual(b.Esupply, p.Vrated*p.J*0.99*p.wRated/p.K, 'RelTol', 1e-4);
        end
        function onlyRegenerationReturnsEnergy(tc)
            p = tc.motor;
            E = @(m) simulateBraking(p, tc.control, m, p.wRated, 0.01*p.wRated).Esupply;
            tc.verifyEqual(E('dynamic'), 0);
            tc.verifyGreaterThan(E('plugging'), 0);
            tc.verifyLessThan(E('regenerative'), 0);
        end
        function gentlerRegenerationReturnsMore(tc)
            % Copper loss scales with ia^2 but braking time only with 1/ia.
            p = tc.motor;  c = tc.control;
            hard = simulateBraking(p, c, 'regenerative', p.wRated, 0.01*p.wRated);
            c.Imax = p.Irated;
            soft = simulateBraking(p, c, 'regenerative', p.wRated, 0.01*p.wRated);
            tc.verifyLessThan(soft.Esupply, hard.Esupply);
            tc.verifyGreaterThan(soft.time, hard.time);
        end
    end
end
