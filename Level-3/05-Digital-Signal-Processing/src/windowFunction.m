function w = windowFunction(name, N, beta)
%WINDOWFUNCTION  Symmetric window of N points.
%   Names: 'rectangular', 'hann', 'hamming', 'blackman', 'kaiser' (with BETA).
arguments
    name (1,:) char
    N (1,1) double {mustBeInteger, mustBePositive}
    beta (1,1) double {mustBeNonnegative} = 6
end
x = (0:N-1)/max(N - 1, 1);  c = @(k) cos(2*pi*k*x);
switch name
    case 'rectangular', w = ones(1, N);
    case 'hann',        w = 0.5 - 0.5*c(1);
    case 'hamming',     w = 0.54 - 0.46*c(1);
    case 'blackman',    w = 0.42 - 0.5*c(1) + 0.08*c(2);
    case 'kaiser',      w = bessel0(beta*sqrt(max(1 - (2*x - 1).^2, 0)))/bessel0(beta);
    otherwise, error('windowFunction:name', 'Unknown window "%s".', name);
end
end

function y = bessel0(x)                          % power series of I0
y = ones(size(x));  term = y;
for k = 1:200
    term = term.*(x/2/k).^2;  y = y + term;
    if all(term <= 1e-17*y), break, end
end
end
