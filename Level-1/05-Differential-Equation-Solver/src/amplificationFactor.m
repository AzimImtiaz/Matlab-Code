function g = amplificationFactor(method, z)
%AMPLIFICATIONFACTOR Growth per step for y' = lambda*y with z = lambda*h.
%   Each method gives y(n+1) = g(z)*y(n), so the numerical solution decays
%   only if |g| < 1. The g(z) are the Taylor series of exp(z) cut short.
arguments
    method (1,:) char {mustBeMember(method, {'euler','modifiedEuler','rk4'})}
    z double
end
switch method
    case 'euler',         g = 1 + z;
    case 'modifiedEuler', g = 1 + z + z.^2/2;
    case 'rk4',           g = 1 + z + z.^2/2 + z.^3/6 + z.^4/24;
end
end
