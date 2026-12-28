function b = medianBaseline(x, fs)
%MEDIANBASELINE  Baseline estimate by two moving medians.
%   200 ms removes the QRS complex and the P wave, 600 ms removes the T wave.
b = movingMedian(movingMedian(x, round(0.2*fs)), round(0.6*fs));
end

function y = movingMedian(x, w)
h = floor(w/2);  n = numel(x);
i = min(max((-h:h).' + (1:n), 1), n);            % edges repeat the last value
y = median(x(i), 1);
end
