function v = fromBits(b, signed)
%FROMBITS  Value of each row of bits; SIGNED selects two's complement.
n = size(b, 2);  w = 2.^(n-1:-1:0);
if nargin > 1 && signed, w(1) = -w(1); end
v = b*w.';
end
