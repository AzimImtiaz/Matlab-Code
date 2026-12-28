classdef testTransient < matlab.unittest.TestCase
    % Open-loop time response against theory.
    properties, p, end
    methods (TestClassSetup)
        function setup(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src')));
            tc.p = motorParameters();
        end
    end
    methods (Test)
        function matchesTransferFunctionWithoutCoulombFriction(tc)
            q = tc.p;  q.Tf = 0;
            r = simulateOpenLoop(q, segment(0.4, 100, 0, 0));
            t = linspace(0, 0.4, 400).';
            y = 100*step(linearModels(q).speedPerVolt, t);
            [tu, i] = unique(r.t);
            tc.verifyEqual(interp1(tu, r.w(i), t, 'pchip'), y, 'AbsTol', 1e-3);
        end
        function settlesAtClosedFormPoint(tc)
            r = simulateOpenLoop(tc.p, segment(1.5, 240, 0, tc.p.Trated));
            s = steadyState(tc.p, 240, tc.p.Trated);
            tc.verifyEqual([r.w(end) r.ia(end)], [s.w s.ia], 'RelTol', 1e-5);
        end
        function energyIsConserved(tc)
            p = tc.p;
            r = simulateOpenLoop(p, segment(0.5, 240, 0, p.Trated));
            in   = trapz(r.t, r.V.*r.ia);
            loss = trapz(r.t, p.Ra*r.ia.^2 + p.B*r.w.^2);
            coul = trapz(r.t, (p.Tf + p.Trated)*tanh(r.w/p.wSmooth).*r.w);
            stored = p.J*r.w(end)^2/2 + p.La*r.ia(end)^2/2;
            tc.verifyEqual(loss + coul + stored, in, 'RelTol', 1e-3);
        end
        function starterHoldsCurrentBetweenLimits(tc)
            p = tc.p;  st = designStarter(p);
            g = segment(3, p.Vrated, 0, p.Trated);
            g = repmat(g, 1, st.n + 1);
            for k = 1:st.n + 1
                g(k).Rext = st.Rext(k);
                if k <= st.n, g(k).Iswitch = st.I2; else, g(k).duration = 0.6; end
            end
            r = simulateOpenLoop(p, g);
            tc.verifyLessThanOrEqual(max(r.ia), st.I1);
            tc.verifyGreaterThan(max(r.ia), 0.85*st.I1);
            s = steadyState(p, p.Vrated, p.Trated);
            tc.verifyEqual(r.w(end), s.w, 'RelTol', 1e-3);
        end
        function missingSwitchIsReported(tc)
            g = segment(0.05, 240, 0, tc.p.Trated);  g.Iswitch = 1;
            tc.verifyError(@() simulateOpenLoop(tc.p, g), 'simulateOpenLoop:noSwitch');
        end
    end
end

function g = segment(duration, V, Rext, Tload)
g = struct('duration', duration, 'V', V, 'Rext', Rext, 'Tload', Tload, 'Iswitch', NaN);
end
