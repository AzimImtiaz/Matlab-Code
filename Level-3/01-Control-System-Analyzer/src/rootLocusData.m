function d = rootLocusData(G, K)
%ROOTLOCUSDATA  Closed-loop poles of 1 + K G(s) = 0 and the features of the locus.
%   d.poles has one row per gain; each column follows one branch.
%   Construction rules give the asymptotes and breakaway points.
arguments
    G (1,1) struct
    K (1,:) double {mustBeNonnegative}
end
n = numel(G.den) - 1;
d.K = K;
d.poles = zeros(numel(K), n);
for i = 1:numel(K)
    r = roots(closedLoopPolynomial(G, K(i))).';
    if i > 1                                    % keep each branch in its column
        old = d.poles(i-1, :);
        for c = 1:n
            [~, j] = min(abs(r(c:end) - old(c)));
            r([c, c+j-1]) = r([c+j-1, c]);
        end
    end
    d.poles(i, :) = r;
end
d.openPoles = roots(G.den);  d.openZeros = roots(G.num);
excess = numel(d.openPoles) - numel(d.openZeros);
d.angles = 180*(2*(0:excess-1) + 1)/max(excess, 1);
d.centroid = real(sum(d.openPoles) - sum(d.openZeros))/max(excess, 1);
% Breakaway: dK/ds = 0 with K = -den/num, so num'*den - num*den' = 0
q = conv(polyder(G.num), G.den);  r = conv(G.num, polyder(G.den));
m = max(numel(q), numel(r));
s = roots([zeros(1, m-numel(r)) r] - [zeros(1, m-numel(q)) q]);
gain = -polyval(G.den, s)./polyval(G.num, s);
real_ = abs(imag(gain)) < 1e-6*max(1, abs(gain)) & real(gain) > 0;
d.breakaway = s(real_);  d.breakawayGain = real(gain(real_));
end
