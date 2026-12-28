function r = reverseRecovery(ratio, options)
%REVERSERECOVERY  Turn-off of a long one-sided junction by the diffusion equation.
%   Normalised: x in diffusion lengths, t in lifetimes, currents to the forward
%   current. RATIO = IR/IF. The circuit forces -RATIO until the excess density
%   at the junction is zero (storage time), then the density there stays zero.
%   r.t, r.i, r.storage, r.fall (to 10 % of IR), r.charge(t)
arguments
    ratio (1,1) double {mustBePositive}
    options.dt (1,1) double {mustBePositive} = 1e-3
    options.time (1,1) double {mustBePositive} = 3
end
h = 0.004;  x = (0:h:10).';  n = numel(x);  dt = options.dt;
p = exp(-x);                                      % steady state, -dp/dx = 1 at x = 0
steps = round(options.time/dt);  r.t = (0:steps)*dt;  r.i = -ratio*ones(1, steps + 1);  r.charge = zeros(1, steps + 1);
D = spdiags([1 -2 1].*ones(n, 1), -1:1, n, n)/h^2;  D(1, 2) = 2/h^2;           % mirror point at x = 0
A = speye(n) - dt*(D - speye(n));  A(n, :) = 0;  A(n, n) = 1;                  % backward Euler, p = 0 at the end
B = A;  B(1, :) = 0;  B(1, 1) = 1;  dA = decomposition(A);  dB = decomposition(B);
r.charge(1) = h*(sum(p) - p(1)/2);  r.storage = NaN;
for k = 2:steps + 1
    if isnan(r.storage)
        b = p;  b(1) = b(1) + dt*2/h*(-ratio);  b(n) = 0;  new = dA\b;        % flux boundary: -dp/dx = -ratio
        if new(1) < 0, r.storage = r.t(k-1) + dt*p(1)/(p(1) - new(1)); end
    end
    if ~isnan(r.storage)
        b = p;  b([1 n]) = 0;  new = dB\b;
        r.i(k) = max(-(-3*new(1) + 4*new(2) - new(3))/(2*h), -ratio);         % i = -dp/dx
    end
    p = new;  r.charge(k) = h*(sum(p) - p(1)/2);
end
j = find(r.t > r.storage & r.i > -0.1*ratio, 1);  r.fall = NaN;
if ~isempty(j), r.fall = r.t(j) - r.storage; end
end
