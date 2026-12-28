function x = rk4Solve(f, t, x0)
%RK4SOLVE Fixed-step fourth-order Runge-Kutta for x' = f(t,x).
%   Row k of X is the state at T(k).
t = t(:);
if numel(t) < 2 || any(diff(t) <= 0)
    error('Rlc:badTime', 'The time vector must be increasing.');
end
x = zeros(numel(t), numel(x0));
x(1,:) = x0(:).';
for n = 1:numel(t)-1
    h = t(n+1) - t(n);
    xn = x(n,:).';
    k1 = f(t(n),       xn);
    k2 = f(t(n) + h/2, xn + h/2*k1);
    k3 = f(t(n) + h/2, xn + h/2*k2);
    k4 = f(t(n) + h,   xn + h*k3);
    x(n+1,:) = (xn + h/6*(k1 + 2*k2 + 2*k3 + k4)).';
end
end
