function G = makeTf(num, den)
%MAKETF  Transfer function num(s)/den(s) as a struct with a monic denominator.
arguments
    num (1,:) double {mustBeNonempty, mustBeFinite}
    den (1,:) double {mustBeNonempty, mustBeFinite}
end
if ~any(den), error('makeTf:zeroDenominator', 'The denominator is zero.'); end
den = den(find(den, 1):end);
first = find(num, 1);
if isempty(first), num = 0; else, num = num(first:end); end
if numel(num) > numel(den)
    error('makeTf:improper', 'The numerator order exceeds the denominator order.');
end
G = struct('num', num/den(1), 'den', den/den(1));
end
