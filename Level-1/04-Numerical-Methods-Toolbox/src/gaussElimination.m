function x = gaussElimination(A, b)
%GAUSSELIMINATION Solve A*x = b by elimination and back-substitution.
%   Partial pivoting swaps in the largest available pivot, which avoids
%   dividing by zero and limits round-off growth.
[A, b] = checkSystem(A, b);
n = numel(b);
smallest = n * eps * max(abs(A(:)));
Ab = [A b];
for k = 1:n
    [pivot, r] = max(abs(Ab(k:n,k)));
    if pivot <= smallest
        error('NumericalMethods:singular', 'The matrix is singular to working precision.');
    end
    r = r + k - 1;
    Ab([k r],:) = Ab([r k],:);
    for i = k+1:n
        m = Ab(i,k) / Ab(k,k);
        Ab(i,k:end) = Ab(i,k:end) - m * Ab(k,k:end);
    end
end
x = zeros(n, 1);
for i = n:-1:1
    x(i) = (Ab(i,end) - Ab(i,i+1:n) * x(i+1:n,1)) / Ab(i,i);
end
end
