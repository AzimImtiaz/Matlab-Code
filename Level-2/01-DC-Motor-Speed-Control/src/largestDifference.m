function [ew, ei] = largestDifference(a, b, tEnd)
%LARGESTDIFFERENCE  Largest speed [rad/s] and current [A] gap between two runs.
%   Both runs must cover 0..tEnd: a truncated log is an error, not a match.
t = linspace(0, tEnd, 5000).';
ew = max(abs(onGrid(a, a.w)  - onGrid(b, b.w)));
ei = max(abs(onGrid(a, a.ia) - onGrid(b, b.ia)));

    function yi = onGrid(r, y)
        assert(r.t(1) <= 0 && r.t(end) >= tEnd - 1e-9, 'largestDifference:coverage', ...
               'Run covers %.3f to %.3f s, not 0 to %.3f s.', r.t(1), r.t(end), tEnd);
        [tu, k] = unique(r.t, 'last');          % steps repeat a time instant
        yi = interp1(tu, y(k), min(t, tu(end)));
    end
end
