function [y, segmental] = snrDb(clean, processed, fs)
%SNRDB  Signal-to-noise ratio against the known clean signal.
%   Everything that differs from CLEAN counts as noise, also distortion.
%   SEGMENTAL is the mean over 30 ms frames that contain signal, limited to
%   -10...35 dB per frame, which agrees better with hearing.
e = processed - clean;
y = 10*log10(sum(clean.^2)/sum(e.^2));
if nargout > 1
    L = round(0.03*fs);  n = floor(numel(clean)/L);
    P = sum(reshape(clean(1:n*L), L, n).^2);  N = sum(reshape(e(1:n*L), L, n).^2);
    use = P > 1e-3*max(P);
    segmental = mean(min(max(10*log10(P(use)./N(use)), -10), 35));
end
end
