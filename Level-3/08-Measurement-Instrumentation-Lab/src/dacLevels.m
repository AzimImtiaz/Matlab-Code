function v = dacLevels(bits, reference, tolerance, seed)
%DACLEVELS  Output levels of an R-2R ladder with real resistors.
%   All 2^BITS codes from 0. TOLERANCE is the standard deviation of the
%   relative resistor error. The ladder is reduced from the far end (Thevenin).
arguments
    bits (1,1) double {mustBeInteger, mustBeInRange(bits, 1, 16)}
    reference (1,1) double {mustBePositive} = 5
    tolerance (1,1) double {mustBeNonnegative} = 0
    seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', seed);
R = 1e4*(1 + tolerance*randn(s, 1, bits - 1));  R2 = 2e4*(1 + tolerance*randn(s, 1, bits + 1));
code = (0:2^bits - 1).';  b = mod(floor(code./2.^(0:bits-1)), 2);              % LSB first
v = zeros(size(code));  r = R2(end);              % termination to ground
for k = 1:bits
    v = (v*R2(k) + reference*b(:,k)*r)/(r + R2(k));  r = r*R2(k)/(r + R2(k));
    if k < bits, r = r + R(k); end
end
v = v.';
end
