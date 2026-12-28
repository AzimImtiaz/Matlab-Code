function b = toBits(value, n)
%TOBITS  N-bit two's complement, most significant bit first, one row per value.
v = value(:);
if any(v < -2^(n-1) | v >= 2^n | v ~= round(v)), error('toBits:range', 'Value does not fit into %d bits.', n); end
b = mod(floor(mod(v, 2^n)./2.^(n-1:-1:0)), 2);
end
