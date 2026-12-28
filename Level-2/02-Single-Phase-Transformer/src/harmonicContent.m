function h = harmonicContent(t, y, f, tStart, orders)
%HARMONICCONTENT  Amplitudes of the given harmonic orders over one cycle.
%   Fourier integrals over [tStart, tStart + 1/f]. Order 0 gives the mean.
tt = linspace(tStart, tStart + 1/f, 4001);
yy = interp1(t, y, tt);
h = zeros(size(orders));
for k = 1:numel(orders)
    n = orders(k);
    h(k) = abs(2*f*trapz(tt, yy.*exp(-2i*pi*n*f*tt)));
    if n == 0, h(k) = h(k)/2; end
end
end
