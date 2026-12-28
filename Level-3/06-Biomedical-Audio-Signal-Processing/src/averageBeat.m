function [t, b] = averageBeat(x, r, fs)
%AVERAGEBEAT  Mean of all beats aligned at the R wave.
k = round(-0.25*fs):round(0.45*fs);
r = r(r + k(1) > 0 & r + k(end) <= numel(x));
b = mean(x(r(:) + k), 1);  t = k/fs;
end
