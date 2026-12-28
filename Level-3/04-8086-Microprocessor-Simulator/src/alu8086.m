function [r, value, mask] = alu8086(op, a, b, flags, width)
%ALU8086  Arithmetic and logic of the 8086 on unsigned numbers.
%   A and B are operands of WIDTH bytes (1 or 2). FLAGS is the flag word. R is
%   the result. VALUE holds the new flags and MASK the bits of all flags that
%   the instruction defines; other flags keep their value.
%   For 'mul' and 'imul' R has twice the width. For shifts B is the count.
%   For the decimal adjust instructions A is AL (AX for 'aaa', 'aas', 'aad').
CF = 1;  PF = 4;  AF = 16;  ZF = 64;  SF = 128;  OF = 2048;
M = 256^width;  top = M/2;
carry = bitand(flags, CF);
low = @(x) mod(x, 16);
value = 0;
switch op
    case {'add', 'adc', 'inc'}
        if strcmp(op, 'inc'), b = 1; end
        k = carry*strcmp(op, 'adc');
        r = mod(a + b + k, M);
        value = CF*(a + b + k >= M) + AF*(low(a) + low(b) + k > 15) ...
            + OF*((a >= top) == (b >= top) && (r >= top) ~= (a >= top));
        mask = CF + PF + AF + ZF + SF + OF;
        if strcmp(op, 'inc'), mask = mask - CF; end
    case {'sub', 'sbb', 'cmp', 'dec', 'neg'}
        if strcmp(op, 'dec'), b = 1; end
        if strcmp(op, 'neg'), b = a;  a = 0; end
        k = carry*strcmp(op, 'sbb');
        r = mod(a - b - k, M);
        value = CF*(a - b - k < 0) + AF*(low(a) - low(b) - k < 0) ...
            + OF*((a >= top) ~= (b >= top) && (r >= top) ~= (a >= top));
        mask = CF + PF + AF + ZF + SF + OF;
        if strcmp(op, 'dec'), mask = mask - CF; end
    case {'and', 'test'}, r = bitand(a, b);  mask = CF + PF + ZF + SF + OF;
    case 'or',            r = bitor(a, b);   mask = CF + PF + ZF + SF + OF;
    case 'xor',           r = bitxor(a, b);  mask = CF + PF + ZF + SF + OF;
    case 'not',           r = M - 1 - a;     mask = 0;
    case {'shl', 'shr', 'sar', 'rol', 'ror', 'rcl', 'rcr'}
        r = a;  c = carry;
        for k = 1:b                              % one bit at a time, as the 8086 does
            before = r;
            switch op
                case 'shl', c = r >= top;       r = mod(2*r, M);
                case 'shr', c = mod(r, 2);      r = floor(r/2);
                case 'sar', c = mod(r, 2);      r = floor(r/2) + top*(r >= top);
                case 'rol', c = r >= top;       r = mod(2*r, M) + c;
                case 'ror', c = mod(r, 2);      r = floor(r/2) + top*c;
                case 'rcl', n = r >= top;       r = mod(2*r, M) + c;  c = n;
                case 'rcr', n = mod(r, 2);      r = floor(r/2) + top*c;  c = n;
            end
        end
        mask = 0;
        if b > 0
            value = CF*c + OF*((before >= top) ~= (r >= top));
            mask = CF + OF;                      % rotations change only these two
            if any(strcmp(op, {'shl', 'shr', 'sar'})), mask = mask + PF + ZF + SF; end
        end
    case {'mul', 'imul'}
        if strcmp(op, 'imul')
            s = (a - M*(a >= top))*(b - M*(b >= top));
            wide = s < -top || s >= top;  r = mod(s, M^2);
        else
            r = a*b;  wide = r >= M;
        end
        value = (CF + OF)*wide;  mask = CF + OF;
        return
    case {'daa', 'das'}
        s = 1 - 2*strcmp(op, 'das');  r = a;
        adjust = low(a) > 9 || bitand(flags, AF) > 0;
        if adjust, r = mod(r + 6*s, 256); end
        high = a > 153 || carry;
        if high, r = mod(r + 96*s, 256); end
        c = high || (adjust && strcmp(op, 'das') && a < 6);
        value = AF*adjust + CF*c;  mask = CF + PF + AF + ZF + SF;
    case {'aaa', 'aas'}
        s = 1 - 2*strcmp(op, 'aas');
        adjust = low(a) > 9 || bitand(flags, AF) > 0;
        al = mod(a, 256);  ah = floor(a/256);
        if adjust, al = al + 6*s;  ah = mod(ah + s, 256); end
        r = 256*ah + low(al);
        value = (CF + AF)*adjust;  mask = CF + AF;
        return
    case 'aam', r = 256*floor(a/10) + mod(a, 10);  mask = PF + ZF + SF;
    case 'aad', r = mod(10*floor(a/256) + mod(a, 256), 256);  mask = PF + ZF + SF;
    otherwise, error('alu8086:operation', 'Unknown operation "%s".', op);
end
if strcmp(op, 'aam'), x = mod(r, 256);  top = 128; else, x = r; end
if any(strcmp(op, {'daa', 'das', 'aad'})), top = 128; end
if bitand(mask, ZF)                              % result flags; parity uses the low byte
    even = mod(sum(bitget(mod(x, 256), 1:8)), 2) == 0;
    value = value + PF*even + ZF*(x == 0) + SF*(x >= top);
end
value = double(bitand(value, mask));
end
