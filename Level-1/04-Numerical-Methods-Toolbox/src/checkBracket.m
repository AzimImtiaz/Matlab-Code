function [fa, fb] = checkBracket(f, a, b)
%CHECKBRACKET Make sure a continuous f must have a root between a and b.
if a >= b
    error('NumericalMethods:badInterval', 'The interval needs a < b.');
end
fa = f(a);
fb = f(b);
if ~isfinite(fa) || ~isfinite(fb)
    error('NumericalMethods:badFunctionValue', 'f must be finite at both end points.');
end
if fa * fb > 0
    error('NumericalMethods:noSignChange', 'f(a) and f(b) must have opposite signs.');
end
end
