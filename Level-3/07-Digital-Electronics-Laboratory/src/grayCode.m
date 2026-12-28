function g = grayCode(b, direction)
%GRAYCODE  Binary to Gray code for rows of bits; 'decode' reverses it.
if nargin < 2, g = double(xor(b, [zeros(size(b, 1), 1), b(:, 1:end-1)]));
else
    assert(strcmp(direction, 'decode'), 'grayCode:direction', 'Unknown direction.');
    g = mod(cumsum(b, 2), 2);
end
end
