function q = flipFlop(type, q, a, b)
%FLIPFLOP  Next state of an SR, D, JK or T flip-flop (vectorised).
%   For 'sr' the inputs S = R = 1 are forbidden and give NaN.
switch lower(type)
    case 'd',  q = a;
    case 't',  q = xor(q, a);
    case 'jk', q = (a & ~q) | (~b & q);
    case 'sr', bad = a & b;  q = double(a | (q & ~b));  q(bad) = NaN;
    otherwise, error('flipFlop:type', 'Unknown flip-flop "%s".', type);
end
q = double(q);
end
