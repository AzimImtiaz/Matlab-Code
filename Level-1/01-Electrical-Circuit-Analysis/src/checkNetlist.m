function [names, from, to, value] = checkNetlist(netlist)
%CHECKNETLIST Validate a netlist and split it into columns.
if ~iscell(netlist) || isempty(netlist) || size(netlist, 2) ~= 4
    error('CircuitSolver:badNetlist', ...
        'The netlist must be an N-by-4 cell array: {name, from, to, value}.');
end
names = netlist(:,1);
from = cell2mat(netlist(:,2));
to = cell2mat(netlist(:,3));
value = cell2mat(netlist(:,4));
if ~all(cellfun(@(s) ischar(s) && ~isempty(s) && any(s(1) == 'RVI'), names))
    error('CircuitSolver:badElement', 'Element names must start with R, V or I.');
end
nodes = [from; to];
if any(nodes < 0 | nodes ~= fix(nodes))
    error('CircuitSolver:badNode', 'Nodes must be integers of 0 or more.');
end
if any(from == to)
    error('CircuitSolver:shortedElement', 'An element starts and ends at the same node.');
end
if ~any(nodes == 0)
    error('CircuitSolver:noGround', 'At least one element must connect to node 0.');
end
if ~all(isfinite(value))
    error('CircuitSolver:badValue', 'Element values must be finite.');
end
if any(value(startsWith(names, 'R')) <= 0)
    error('CircuitSolver:badResistance', 'Resistance must be positive.');
end
end
