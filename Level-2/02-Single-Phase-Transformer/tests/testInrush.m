classdef testInrush < matlab.unittest.TestCase
    % Inrush simulation against flux theory and an energy balance.
    properties, c, worst, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.c = equivalentCircuit(transformerData());
            tc.worst = simulateInrush(tc.c, 0, tc.c.d.residual, 0.1);
        end
    end
    methods (Test)
        function peakIsJustBelowLosslessLimit(tc)
            limit = losslessInrushPeak(tc.c, 0, tc.c.d.residual);
            tc.verifyLessThan(tc.worst.peak, limit);
            tc.verifyGreaterThan(tc.worst.peak, 0.9*limit);
        end
        function limitIsReachedWithoutResistance(tc)
            q = tc.c;
            q.Z1 = 1i*imag(q.Z1);  q.Rc_pu = 1e4;
            r = simulateInrush(q, 0, 0.5, 0.012);
            tc.verifyEqual(r.peak, losslessInrushPeak(q, 0, 0.5), 'RelTol', 0.005);
        end
        function closingAtVoltagePeakAvoidsInrush(tc)
            r = simulateInrush(tc.c, 90, 0, 0.1);
            tc.verifyLessThan(max(abs(r.flux)), 1.02);
            tc.verifyLessThan(r.peak, 0.05*sqrt(2)*tc.c.I);
        end
        function energyBalances(tc)
            r = tc.worst;  c = tc.c;
            in = c.w*trapz(r.t, r.v_pu.*r.i_pu);
            [flux, cur] = magnetisingCurve(c);
            im = @(p) sign(p).*interp1(flux, cur, abs(p), 'linear', 'extrap');
            copper = c.w*trapz(r.t, real(c.Z1)/c.Zbase*r.i_pu.^2);
            core = c.w*trapz(r.t, c.Rc_pu*(r.i_pu - im(r.flux)).^2);
            stored = @(p) integral(@(q) im(q), 0, p, 'Waypoints', min(p, 1.2)) ;
            dField = stored(r.flux(end)) - stored(r.flux(1)) + ...
                     imag(c.Z1)/c.Zbase*(r.i_pu(end)^2 - r.i_pu(1)^2)/2;
            tc.verifyEqual(copper + core + dField, in, 'RelTol', 0.01);
        end
        function harmonicsOfKnownSignal(tc)
            t = linspace(0, 0.1, 20001);
            y = 3 + 5*sin(2*pi*60*t) + 2*cos(4*pi*60*t);
            tc.verifyEqual(harmonicContent(t, y, 60, 0.02, [0 1 2 3]), [3 5 2 0], ...
                           'AbsTol', 1e-3);
        end
    end
end
