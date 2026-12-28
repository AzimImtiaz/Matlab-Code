function y = stepResponse(G, t)
%STEPRESPONSE  Exact unit-step response of G at the equally spaced times t.
%   The transfer function is written in controllable canonical state-space
%   form. exp(A dt) then advances the state without integration error.
arguments
    G (1,1) struct
    t (1,:) double
end
n = numel(G.den) - 1;
num = [zeros(1, n + 1 - numel(G.num)) G.num];
D = num(1);
C = num(2:end) - D*G.den(2:end);
if n == 0, y = D*ones(size(t));  return, end
A = [-G.den(2:end); eye(n-1, n)];
B = [1; zeros(n-1, 1)];
E = expm([A B; zeros(1, n+1)]*(t(2) - t(1)));    % input held at 1 as an extra state
x = [zeros(n, 1); 1];
y = zeros(size(t));
for k = 1:numel(t)
    y(k) = C*x(1:n) + D;
    x = E*x;
end
end
