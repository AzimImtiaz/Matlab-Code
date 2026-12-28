function [x, w] = gaussNodes(n)
%GAUSSNODES  Gauss-Legendre nodes and weights on [-1, 1] (Golub-Welsch).
b = (1:n-1)./sqrt(4*(1:n-1).^2 - 1);
[V, D] = eig(diag(b, 1) + diag(b, -1));  [x, k] = sort(diag(D));  w = 2*V(1,k).'.^2;
end
