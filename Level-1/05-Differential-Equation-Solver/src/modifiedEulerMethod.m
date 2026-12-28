function [t, Y] = modifiedEulerMethod(f, tspan, y0, h)
%MODIFIEDEULERMETHOD Predict with Euler, then average the two end slopes.
%   Also called Heun's method. Second-order accurate.
[t, h] = timeGrid(tspan, h);
Y = zeros(numel(t), numel(y0));
Y(1,:) = y0(:).';
for n = 1:numel(t)-1
    y = Y(n,:).';
    k1 = f(t(n), y);
    k2 = f(t(n) + h, y + h*k1);
    Y(n+1,:) = (y + h/2*(k1 + k2)).';
end
end
