function residual = kclResidual(netlist, sol)
%KCLRESIDUAL Sum of currents leaving each node 1..N (should be zero).
%   The sum uses the element currents, not the matrix equation, so it is a
%   separate check on the solution.
[~, from, to] = checkNetlist(netlist);
n = max([from; to]);
residual = zeros(n, 1);
for node = 1:n
    residual(node) = sum(sol.elementCurrent(from == node)) ...
        - sum(sol.elementCurrent(to == node));
end
end
