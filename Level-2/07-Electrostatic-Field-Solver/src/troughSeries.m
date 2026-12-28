function V = troughSeries(x, y, a, b, V0, terms)
%TROUGHSERIES  Analytical potential in a grounded box a x b, lid at V0.
V = zeros(size(x));
for n = 1:2:2*terms-1
    k = n*pi/a;                                 % sinh ratio without overflow
    r = exp(k*(y - b)).*(1 - exp(-2*k*y))/(1 - exp(-2*k*b));
    V = V + 4*V0/(n*pi)*r.*sin(k*x);
end
end
