function [t, Y] = rungeKutta4(f, tspan, y0, h)
%RUNGEKUTTA4 Classical fourth-order Runge-Kutta method.
%   Uses a weighted average of four slopes: (k1 + 2*k2 + 2*k3 + k4)/6.
[t, h] = timeGrid(tspan, h);
Y = zeros(numel(t), numel(y0));
Y(1,:) = y0(:).';
for n = 1:numel(t)-1
    y = Y(n,:).';
    k1 = f(t(n),       y);
    k2 = f(t(n) + h/2, y + h/2*k1);
    k3 = f(t(n) + h/2, y + h/2*k2);
    k4 = f(t(n) + h,   y + h*k3);
    Y(n+1,:) = (y + h/6*(k1 + 2*k2 + 2*k3 + k4)).';
end
end
