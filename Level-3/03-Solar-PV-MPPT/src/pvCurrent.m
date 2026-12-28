function I = pvCurrent(q, V)
%PVCURRENT  Module current at voltage V (Newton's method on the diode voltage).
%   f(Vd) = Iph - I0 (exp(Vd/a) - 1) - Vd/Rsh - (Vd - V)/Rs falls steadily, so
%   there is one solution. Starting above it, Newton cannot overshoot.
Vd = max(V, q.a*log(q.Iph/q.I0 + 1)) + 0*V;
Vd = max(Vd, V + 0.01);
for k = 1:200
    e = q.I0*exp(Vd/q.a);
    f = q.Iph - (e - q.I0) - Vd/q.Rsh - (Vd - V)/q.Rs;
    step = f./(-e/q.a - 1/q.Rsh - 1/q.Rs);
    Vd = Vd - step;
    if max(abs(step(:))) < 1e-12, break, end
end
I = (Vd - V)/q.Rs;
end
