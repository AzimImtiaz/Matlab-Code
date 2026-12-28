function [nRight, table, note] = routhTable(p)
%ROUTHTABLE  Routh array of the polynomial p and its number of right-half-plane roots.
%   A zero in the first column is replaced by a small positive number. A row
%   of zeros is replaced by the derivative of the auxiliary polynomial; NOTE
%   reports which case occurred ('regular', 'epsilon', 'zero row').
arguments
    p (1,:) double {mustBeNonempty, mustBeFinite}
end
p = p(find(p, 1):end)/p(find(p, 1));
n = numel(p) - 1;                               % degree
p = p.*nthroot(max(abs(p(end)), eps), max(n, 1)).^(-(0:n));   % scale time; signs unchanged
cols = ceil((n + 1)/2);
table = zeros(n + 1, cols);
table(1, :) = pad(p(1:2:end), cols);
if n > 0, table(2, :) = pad(p(2:2:end), cols); end
note = 'regular';
for r = 2:n+1
    if r > 2
        a = table(r-2, :);  b = table(r-1, :);
        table(r, 1:cols-1) = (b(1)*a(2:end) - a(1)*b(2:end))/b(1);
    end
    scale = max(abs(table(1:max(r-1, 1), :)), [], 'all');
    if all(abs(table(r, :)) < 1e-10*scale)
        order = n - r + 2;                      % degree of the auxiliary polynomial
        table(r, :) = table(r-1, :).*max(order - 2*(0:cols-1), 0);
        note = 'zero row';
    elseif abs(table(r, 1)) < 1e-10*scale
        table(r, 1) = 1e-7*scale;
        note = 'epsilon';
    end
end
nRight = nnz(diff(sign(table(:, 1))) ~= 0);
end

function v = pad(v, n)
v(end+1:n) = 0;
end
