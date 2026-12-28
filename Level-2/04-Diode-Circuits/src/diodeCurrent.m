function i = diodeCurrent(p, v, R, m)
%DIODECURRENT  Current of m series diodes and a resistor R driven by v.
%   Solves  v = i*R + m*n*Vt*log(1 + i/Is)  exactly. With
%   w = (i + Is)*R/(m*n*Vt) it becomes  w + log(w) = z.
a = m*p.n*p.Vt;
z = (v + p.Is*R)/a + log(p.Is*R/a);
i = wrightOmega(z)*a/R - p.Is;
end
