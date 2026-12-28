function y = convolveCircular(x, h, N)
%CONVOLVECIRCULAR  N-point circular convolution from the definition.
arguments
    x (1,:) double
    h (1,:) double
    N (1,1) double {mustBeInteger, mustBePositive} = max(numel(x), numel(h))
end
if N < max(numel(x), numel(h)), error('convolveCircular:length', 'N is shorter than a sequence.'); end
x(end+1:N) = 0;  h(end+1:N) = 0;
y = zeros(1, N);
for n = 0:N-1
    y(n+1) = sum(x.*h(mod(n - (0:N-1), N) + 1));
end
end
