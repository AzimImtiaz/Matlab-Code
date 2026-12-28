function u = limiterVoltage(w, i)
%LIMITERVOLTAGE  Voltage across Rf2 in parallel with two opposite diodes.
%   Solves i = u/Rf2 + 2*Is*sinh(u/nVt) by Newton's method for any array i.
a = abs(i);
u = min(a*w.Rf2, w.nVt*asinh(a/(2*w.Is)));      % starts above or at the solution
for k = 1:50
    d = (u/w.Rf2 + 2*w.Is*sinh(u/w.nVt) - a)./(1/w.Rf2 + 2*w.Is/w.nVt*cosh(u/w.nVt));
    u = u - d;
    if all(abs(d) < 1e-13), break, end
end
u = sign(i).*u;
end
