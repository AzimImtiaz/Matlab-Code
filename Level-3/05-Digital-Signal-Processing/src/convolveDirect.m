function y = convolveDirect(x, h)
%CONVOLVEDIRECT  Linear convolution from the definition.
arguments
    x (1,:) double {mustBeNonempty}
    h (1,:) double {mustBeNonempty}
end
y = zeros(1, numel(x) + numel(h) - 1);
for k = 1:numel(h)
    i = k:k + numel(x) - 1;
    y(i) = y(i) + h(k)*x;
end
end
