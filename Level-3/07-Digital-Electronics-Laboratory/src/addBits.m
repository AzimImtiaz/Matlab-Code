function [s, f] = addBits(a, b, carryIn)
%ADDBITS  Add two binary words bit by bit. F: carry chain, carry, overflow.
if nargin < 3, carryIn = 0; end
n = numel(a);
if numel(b) ~= n, error('addBits:length', 'Both words need the same length.'); end
c = zeros(1, n + 1);  c(end) = carryIn;  s = zeros(1, n);
for k = n:-1:1
    s(k) = xor(xor(a(k), b(k)), c(k+1));
    c(k) = (a(k) && b(k)) || (c(k+1) && xor(a(k), b(k)));
end
f = struct('chain', c, 'carry', c(1), 'overflow', double(c(1) ~= c(2)));
end
