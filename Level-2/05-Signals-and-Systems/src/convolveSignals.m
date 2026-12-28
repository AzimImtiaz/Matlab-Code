function y = convolveSignals(x, h, dt, method)
%CONVOLVESIGNALS  y(t) = integral of x(tau)*h(t - tau), both starting at t = 0.
%   Trapezoidal rule, so the error falls with dt^2. y has the length of x.
%   method 'direct' (the definition) or 'fft' (convolution theorem).
x = x(:).';  h = h(:).';
n = numel(x);
h(end+1:n) = 0;  h = h(1:n);
switch method
    case 'direct'
        y = zeros(1, n);
        for k = 1:n
            y(k) = x(1:k)*h(k:-1:1).';          % flip, shift, multiply, add
        end
    case 'fft'
        N = 2^nextpow2(2*n);                    % zero padding: no wrap-around
        y = real(ifft(fft(x, N).*fft(h, N)));
        y = y(1:n);
    otherwise
        error('convolveSignals:method', 'Unknown method "%s".', method);
end
y = dt*(y - (x(1)*h + x*h(1))/2);               % trapezoidal end correction
end
