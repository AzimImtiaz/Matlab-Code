function y = thermocoupleK(x, direction)
%THERMOCOUPLEK  Type K thermocouple, NIST ITS-90 reference function.
%   E = THERMOCOUPLEK(T) in mV with the reference junction at 0 degC, for
%   T = 0...1372 degC. 'inverse' solves for T.
arguments
    x double
    direction (1,:) char {mustBeMember(direction, {'forward', 'inverse'})} = 'forward'
end
c = [-0.176004136860e-1 0.389212049750e-1 0.185587700320e-4 -0.994575928740e-7 0.318409457190e-9 ...
    -0.560728448890e-12 0.560750590590e-15 -0.320207200030e-18 0.971511471520e-22 -0.121047212750e-25];
a = [0.118597600000 -0.118343200000e-3 0.126968600000e3];
f = @(T) polyval(fliplr(c), T) + a(1)*exp(a(2)*(T - a(3)).^2);
if strcmp(direction, 'forward')
    if any(x(:) < 0 | x(:) > 1372), error('thermocoupleK:range', 'Temperature outside 0...1372 degC.'); end
    y = f(x);
else
    grid_ = 0:1:1372;  y = interp1(f(grid_), grid_, x, 'linear', 'extrap');
    for k = 1:6, y = y - (f(y) - x)./((f(y + 1e-3) - f(y - 1e-3))/2e-3); end
end
end
