function [xq, code, q] = quantise(x, bits, fullScale)
%QUANTISE  Uniform rounding quantiser with 2^BITS levels from -FS to FS-q.
arguments
    x double {mustBeReal}
    bits (1,1) double {mustBeInteger, mustBePositive}
    fullScale (1,1) double {mustBePositive} = 1
end
q = 2*fullScale/2^bits;
code = min(max(round(x/q), -2^(bits-1)), 2^(bits-1) - 1);
xq = q*code;
end
