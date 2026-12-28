function e = partialSumRmse(meanSquare, a0, a, b)
%PARTIALSUMRMSE RMS error left after 1, 2, ..., N harmonics (Parseval).
%   The error power is the signal power minus the power already included:
%   e(N)^2 = mean(f^2) - a0^2 - sum_{n<=N} (a(n)^2 + b(n)^2)/2
e = sqrt(max(0, meanSquare - a0^2 - cumsum(a.^2 + b.^2)/2));
end
