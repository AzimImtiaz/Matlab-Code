function m = scopeMeasure(x, fs, level)
%SCOPEMEASURE  Automatic measurements of a digital oscilloscope.
%   Frequency from rising crossings of LEVEL (linear interpolation), peak to
%   peak, RMS over whole periods and 10-90 % rise time of the first edge.
if nargin < 3, level = (max(x) + min(x))/2; end
i = find(x(1:end-1) < level & x(2:end) >= level);
at = i + (level - x(i))./(x(i+1) - x(i));  m.trigger = at;
m.frequency = NaN;  m.rms = sqrt(mean(x.^2));
if numel(at) > 1
    m.frequency = fs*(numel(at) - 1)/(at(end) - at(1));
    j = round(at(1)):round(at(end)) - 1;  m.rms = sqrt(mean(x(j).^2));
end
m.pp = max(x) - min(x);  lo = min(x) + 0.1*m.pp;  hi = min(x) + 0.9*m.pp;  m.rise = NaN;
a = find(x(1:end-1) < lo & x(2:end) >= lo, 1);
if ~isempty(a)
    b = a - 1 + find(x(a+1:end) >= hi, 1);
    if ~isempty(b)
        c = @(k, v) k + (v - x(k))/(x(k+1) - x(k));  m.rise = (c(b, hi) - c(a, lo))/fs;
    end
end
end
