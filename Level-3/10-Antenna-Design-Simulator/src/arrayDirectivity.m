function D = arrayDirectivity(w, d, beta)
%ARRAYDIRECTIVITY  Directivity of a linear array of isotropic sources.
%   Exact double sum: the integral of exp(j x cos(theta)) over the sphere is
%   4 pi sin(x)/x.
n = numel(w);  k = (0:n-1).' - (0:n-1);  x = 2*pi*d*k;  s = ones(n);  s(k ~= 0) = sin(x(k ~= 0))./x(k ~= 0);
P = real(sum((w.'*w).*s.*exp(1i*beta*k), 'all'));
D = max(abs(arrayFactor(linspace(0, pi, 7201), w, d, beta)).^2)*sum(abs(w))^2/P;
end
