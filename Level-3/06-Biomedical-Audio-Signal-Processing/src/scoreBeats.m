function s = scoreBeats(found, truth, fs, tolerance)
%SCOREBEATS  Compare detected beats with the annotation, one to one.
%   TOLERANCE is 0.15 s, as in ANSI/AAMI EC57.
if nargin < 4, tolerance = 0.15; end
free = true(size(truth));  s.TP = 0;  s.offset = [];
for f = found(:).'
    d = abs(truth - f);  d(~free) = Inf;
    [m, k] = min(d);
    if ~isempty(m) && m <= tolerance*fs, free(k) = false;  s.TP = s.TP + 1;  s.offset(end+1) = (f - truth(k))/fs; end
end
s.FN = numel(truth) - s.TP;  s.FP = numel(found) - s.TP;
s.sensitivity = 100*s.TP/max(numel(truth), 1);
s.precision = 100*s.TP/max(numel(found), 1);      % positive predictive value
end
