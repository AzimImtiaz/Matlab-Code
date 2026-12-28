function r = toleranceYield(g, spec, tolR, tolC, N)
%TOLERANCEYIELD  Share of N random units that meet the specification.
%   Uniform errors within the tolerances, ideal amplifiers, fixed random seed.
%   r.pass worst passband deviation [dB], r.stop attenuation at fs [dB].
stream = RandStream('mt19937ar', 'Seed', 10);
vary = @(v, tol) v*(1 + tol*(2*rand(stream, N, 1) - 1));
for k = 1:numel(g)
    g(k).R1 = vary(g(k).R1, tolR);  g(k).R2 = vary(g(k).R2, tolR);
    g(k).C1 = vary(g(k).C1, tolC);  g(k).C2 = vary(g(k).C2, tolC);
end
dB = @(f) 20*log10(abs(idealResponse(g, f)));
r.pass = max(abs(dB(linspace(0, spec.fp, 60))), [], 2);
r.stop = -dB(spec.fs);
r.yield = mean(r.pass <= spec.limit & r.stop >= spec.As);
end
