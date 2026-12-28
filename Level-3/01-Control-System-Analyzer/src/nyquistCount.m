function n = nyquistCount(L)
%NYQUISTCOUNT  Nyquist criterion by counting encirclements of -1.
%   The contour runs up the imaginary axis and passes poles on the axis on a
%   small semicircle to their right. n.N: clockwise encirclements, n.P: open-
%   loop poles inside the contour, n.Z = N + P: unstable closed-loop poles.
%   n.curve is L(s) along the upper half of the contour, for plotting.
p = roots(L.den);  z = roots(L.num);
scale = max([abs(p); abs(z); 1e-3]);
onAxis = abs(real(p)) < 1e-9*scale;
stops = unique(round(abs(imag(p(onAxis)))/scale, 9))*scale;   % by symmetry, w >= 0
r = 1e-4*min([abs(p(abs(p) > 1e-9*scale)); scale]);           % indentation radius
order = max(numel(L.den) - numel(L.num), 1);
far = 1e4*max(scale, abs(L.num(1))^(1/order));                % |L| is negligible here
s = [];  w0 = 0;
for a = stops(:).'
    if a > 0, s = [s, 1i*spread(w0, a - r, r)]; end %#ok<AGROW>
    arc = linspace(-pi/2*(a > 0), pi/2, 4000);                % half an arc at s = 0
    s = [s, 1i*a + r*exp(1i*arc)]; %#ok<AGROW>
    w0 = a + r;
end
s = [s, 1i*spread(w0, far, r)];
turn = unwrap(angle(1 + evalTf(L, s)));
n.N = round(-2*(turn(end) - turn(1))/(2*pi));                 % lower half is a mirror
n.P = nnz(real(p) > 1e-9*scale);
n.Z = n.N + n.P;
n.s = s;  n.curve = evalTf(L, s);
end

function w = spread(a, b, smallest)
% Log-spaced distances from both ends, starting at the indentation radius.
mid = (a + b)/2;
u = logspace(log10(smallest/10), log10(mid - a), 40000);
w = unique([a, a + u, b - u, b]);
end
