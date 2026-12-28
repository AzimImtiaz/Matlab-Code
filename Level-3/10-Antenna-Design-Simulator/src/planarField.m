function F = planarField(theta, phi, n, d, steer)
%PLANARFIELD  N(1) x N(2) array in the xy plane over a perfect reflector.
%   Elements: cos(theta) for theta < pi/2 and no radiation behind. D spacing in
%   wavelengths, STEER = [theta0 phi0] in rad.
u = @(t, p) deal(sin(t).*cos(p), sin(t).*sin(p));  [x, y] = u(theta, phi);  [x0, y0] = u(steer(1), steer(2));
line_ = @(v, m) abs(arrayFactor(acos(min(max(v/2, -1), 1)), ones(1, m), 2*d));   % v/2 keeps the argument inside -1...1
F = line_(x - x0, n(1)).*line_(y - y0, n(2)).*max(cos(theta), 0);
end
