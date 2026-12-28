function f = ecgFeatures(x, r, fs)
%ECGFEATURES  R amplitude and ST level relative to the PR segment, per beat.
r = r(r > 0.2*fs & r < numel(x) - 0.3*fs);
level = @(a, b) arrayfun(@(k) mean(x(k + (round(a*fs):round(b*fs)))), r);
base = level(-0.095, -0.075);
f.R = arrayfun(@(k) max(x(k + (-round(0.03*fs):round(0.03*fs)))), r) - base;
f.ST = level(0.10, 0.14) - base;
f.beats = r;
end
