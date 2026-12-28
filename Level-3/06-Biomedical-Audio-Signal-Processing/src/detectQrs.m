function [r, s] = detectQrs(x, fs)
%DETECTQRS  R-wave positions after Pan and Tompkins (1985).
%   Band-pass 5-15 Hz, derivative, square and moving average, then peaks with
%   two adaptive levels, a refractory time, a T-wave test and a search back.
%   Zero-phase filters are used because the record is complete. S holds the
%   intermediate signals.
arguments
    x (1,:) double
    fs (1,1) double {mustBeGreaterThanOrEqual(fs, 100)}
end
s.band = zeroPhase([butterworthSections(2, 5, fs, 'high'); butterworthSections(2, 15, fs, 'low')], x);
s.slope = conv(s.band, [1 2 0 -2 -1]*fs/8, 'same');
w = round(0.15*fs);
s.energy = conv(s.slope.^2, ones(1, w)/w, 'same');
E = s.energy;
i = find(E(2:end-1) > E(1:end-2) & E(2:end-1) >= E(3:end)) + 1;               % local maxima
p = [];                                           % keep the largest within 200 ms
for k = i
    if isempty(p) || k - p(end) > 0.2*fs, p(end+1) = k; %#ok<AGROW>
    elseif E(k) > E(p(end)), p(end) = k; end
end
first = E(1:min(end, round(2*fs)));
signal = 0.5*max(first);  noise = 0.5*mean(first);                            % learning phase
steep = @(k) max(abs(s.slope(max(1, k - round(0.08*fs)):min(end, k + round(0.08*fs)))));
q = [];  s.threshold = zeros(size(p));
for n = 1:numel(p)
    k = p(n);  level = noise + 0.25*(signal - noise);  s.threshold(n) = level;
    if numel(q) > 2                               % beat missed: search back with half the level
        rr = mean(diff(q(max(1, end-8):end)));
        if k - q(end) > 1.66*rr
            c = p(p > q(end) + 0.25*fs & p < k - 0.25*fs);
            [v, m] = max(E(c));
            if ~isempty(c) && v > 0.5*level, q(end+1) = c(m);  signal = 0.25*v + 0.75*signal; end %#ok<AGROW>
        end
    end
    beat = E(k) > level;
    if beat && ~isempty(q) && k - q(end) < 0.36*fs && steep(k) < 0.5*steep(q(end)), beat = false; end   % T wave
    if beat, q(end+1) = k;  signal = 0.125*E(k) + 0.875*signal; %#ok<AGROW>
    else, noise = 0.125*E(k) + 0.875*noise; end
end
r = zeros(size(q));                               % R wave: largest band-pass value near the peak
for n = 1:numel(q)
    j = max(1, q(n) - round(0.1*fs)):min(numel(x), q(n) + round(0.1*fs));
    [~, m] = max(abs(s.band(j)));  r(n) = j(m);
end
r = unique(r);
end
