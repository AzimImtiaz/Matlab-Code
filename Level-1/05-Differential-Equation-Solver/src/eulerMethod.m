function [t, Y] = eulerMethod(f, tspan, y0, h)
%EULERMETHOD y(n+1) = y(n) + h*f(t(n), y(n)). First-order accurate.
%   F(t,y) returns a column vector, so systems of equations work too.
%   Row n of Y is the solution at T(n).
[t, h] = timeGrid(tspan, h);
Y = zeros(numel(t), numel(y0));
Y(1,:) = y0(:).';
for n = 1:numel(t)-1
    y = Y(n,:).';
    Y(n+1,:) = (y + h*f(t(n), y)).';
end
end
