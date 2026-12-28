function T = iterationTable(rows)
%ITERATIONTABLE Turn bracket iterations into a labelled table.
T = array2table([(1:size(rows,1)).' rows], 'VariableNames', ...
    {'Iteration', 'a', 'b', 'Estimate', 'FunctionValue', 'ApproxError'});
end
