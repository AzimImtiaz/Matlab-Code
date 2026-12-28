function eq = theveninEquivalent(netlist, a, b)
%THEVENINEQUIVALENT Thevenin and Norton equivalents seen from nodes a and b.
%   Remove the load from NETLIST first. Three separate circuits are solved:
%     1. Open circuit:  Vth = Vab
%     2. Sources off, 1 A test source into a:  Rth = Vab / 1 A
%     3. Terminals shorted by a 0 V source:  In = short-circuit current
%   Because Rth and In come from different circuits, Vth = In*Rth is a
%   genuine check. The mismatch is returned in EQ.checkError.
[names, from, to] = checkNetlist(netlist);
if a == b || ~all(ismember([a b], [from; to]))
    error('CircuitSolver:badTerminals', 'Choose two different nodes of the circuit.');
end

open = solveNodal(netlist);
v = [0; open.nodeVoltage];
eq.Vth = v(a+1) - v(b+1);

off = netlist;
off(~startsWith(names, 'R'), 4) = {0};
test = solveNodal([off; {'Itest', b, a, 1}]);
v = [0; test.nodeVoltage];
eq.Rth = v(a+1) - v(b+1);

short = solveNodal([netlist; {'Vshort', a, b, 0}]);
eq.In = short.elementCurrent(end);
eq.checkError = eq.Vth - eq.In * eq.Rth;
end
