function q = closedLoopPolynomial(G, K)
%CLOSEDLOOPPOLYNOMIAL  den(s) + K num(s), the characteristic polynomial.
q = G.den + K*[zeros(1, numel(G.den) - numel(G.num)) G.num];
end
