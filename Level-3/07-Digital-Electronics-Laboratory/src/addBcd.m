function [digits, carry] = addBcd(x, y)
%ADDBCD  Decimal addition of digit vectors with 4-bit adders and +6 correction.
if numel(x) ~= numel(y) || any([x y] > 9 | [x y] < 0), error('addBcd:digits', 'Two equal-length vectors of digits 0-9 are required.'); end
carry = 0;  digits = zeros(size(x));
for k = numel(x):-1:1
    [s, f] = addBits(toBits(x(k), 4), toBits(y(k), 4), carry);
    carry = f.carry || (s(1) && (s(2) || s(3)));                              % sum above 9
    if carry, s = addBits(s, [0 1 1 0]); end
    digits(k) = fromBits(s);
end
carry = double(carry);
end
