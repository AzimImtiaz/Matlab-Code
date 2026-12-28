function [contribution, sourceNames, total] = superposition(netlist)
%SUPERPOSITION Node voltages caused by each independent source acting alone.
%   Column k of CONTRIBUTION holds the node voltages with only source k on.
%   A switched-off voltage source is a short circuit (0 V) and a switched-off
%   current source is an open circuit (0 A). TOTAL is the sum of all columns.
names = checkNetlist(netlist);
sourceRows = find(~startsWith(names, 'R'));
if isempty(sourceRows)
    error('CircuitSolver:noSource', 'The circuit has no independent source.');
end
contribution = [];
for k = 1:numel(sourceRows)
    single = netlist;
    off = setdiff(sourceRows, sourceRows(k));
    single(off, 4) = {0};
    s = solveNodal(single);
    contribution(:,k) = s.nodeVoltage; %#ok<AGROW>
end
sourceNames = names(sourceRows).';
total = sum(contribution, 2);
end
