function v = sampleWave(wave, t)
%SAMPLEWAVE  Logic level at the times T from a list of changes [time value].
v = zeros(size(t));
for k = 1:numel(t), v(k) = wave(find(wave(:,1) <= t(k) + 1e-9, 1, 'last'), 2); end
end
