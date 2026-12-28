function v = closedLoopStep(L, t)
%CLOSEDLOOPSTEP  Unit step response of 1/(1+1/T), scaled to its ideal gain.
%   Zeros of the loop gain are taken to lie behind the output (isolation
%   resistor with the load capacitor), so they do not appear in the numerator.
p = closedLoopPoles(L).';
v = ones(size(t));
for k = 1:numel(p)
    q = p([1:k-1, k+1:end]);
    v = v + real(prod(-p)/(p(k)*prod(p(k) - q))*exp(p(k)*t));
end
v = v*L.T0/(1 + L.T0);
end
