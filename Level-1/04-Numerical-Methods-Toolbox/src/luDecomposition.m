function [L, U, P] = luDecomposition(A)
%LUDECOMPOSITION Doolittle factorisation with partial pivoting: P*A = L*U.
%   L is unit lower triangular, U is upper triangular, P swaps rows.
A = checkSystem(A, zeros(size(A,1), 1));
n = size(A, 1);
smallest = n * eps * max(abs(A(:)));
U = A;
L = eye(n);
P = eye(n);
for k = 1:n
    [pivot, r] = max(abs(U(k:n,k)));
    if pivot <= smallest
        error('NumericalMethods:singular', 'The matrix is singular to working precision.');
    end
    r = r + k - 1;
    U([k r],k:n) = U([r k],k:n);
    L([k r],1:k-1) = L([r k],1:k-1);
    P([k r],:) = P([r k],:);
    for i = k+1:n
        L(i,k) = U(i,k) / U(k,k);
        U(i,k) = 0;
        U(i,k+1:n) = U(i,k+1:n) - L(i,k) * U(k,k+1:n);
    end
end
end
