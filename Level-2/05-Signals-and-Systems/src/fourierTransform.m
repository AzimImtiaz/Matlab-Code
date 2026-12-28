function X = fourierTransform(x, t, f)
%FOURIERTRANSFORM  X(f) = integral of x(t)*exp(-j*2*pi*f*t) by trapezoids.
X = reshape(trapz(t(:), x(:).*exp(-2i*pi*t(:)*f(:).'), 1), size(f));
end
