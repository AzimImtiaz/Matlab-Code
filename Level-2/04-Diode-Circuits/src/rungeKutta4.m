function [t, y] = rungeKutta4(f, tEnd, h)
%RUNGEKUTTA4  Classical fixed-step integration of dy/dt = f(t, y), y(0) = 0.
%   Suitable when h is well below the shortest time constant of the circuit.
n = round(tEnd/h);
t = (0:n).'*h;
y = zeros(n + 1, 1);
for k = 1:n
    tk = t(k);  yk = y(k);
    a = f(tk, yk);
    b = f(tk + h/2, yk + h/2*a);
    c = f(tk + h/2, yk + h/2*b);
    d = f(tk + h, yk + h*c);
    y(k+1) = yk + h/6*(a + 2*b + 2*c + d);
end
end
