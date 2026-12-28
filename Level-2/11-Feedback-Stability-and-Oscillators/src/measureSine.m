function m = measureSine(t, v)
%MEASURESINE  Frequency, amplitude and distortion of a settled periodic signal.
k = find(v(1:end-1) < 0 & v(2:end) >= 0);
z = t(k) - v(k).*(t(k+1) - t(k))./(v(k+1) - v(k));
m.f = (numel(z) - 1)/(z(end) - z(1));
in = t >= z(1) & t < z(end);
n = 1:9;
A = [ones(nnz(in), 1), cos(2*pi*m.f*t(in)*n), sin(2*pi*m.f*t(in)*n)];
c = A\v(in);
h = hypot(c(1+n), c(1+numel(n)+n));
m.amplitude = h(1);
m.thd = norm(h(2:end))/h(1);
end
