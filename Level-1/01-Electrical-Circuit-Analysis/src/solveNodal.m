function sol = solveNodal(netlist)
%SOLVENODAL Solve a DC circuit by matrix-based nodal analysis.
%   SOL = SOLVENODAL(NETLIST) takes an N-by-4 cell array, one element per row:
%
%       {name, fromNode, toNode, value}
%
%   The first letter of the name sets the element type:
%       R  resistor (ohm)
%       V  voltage source (V), positive terminal at fromNode
%       I  current source (A), drives current from fromNode to toNode
%   Node 0 is the reference (ground).
%
%   Method: KCL is written at every node except ground. A voltage source has
%   no conductance, so its current is added as an extra unknown together with
%   the extra equation Vfrom - Vto = value. This is "modified" nodal analysis
%   and does the same job as a supernode in a hand calculation.
%
%   SOL fields:
%       nodeVoltage    voltage of nodes 1..N (V)
%       elementVoltage Vfrom - Vto for each element (V)
%       elementCurrent current through each element, fromNode -> toNode (A)
%       A, z           the matrix equation A*x = z that was solved
[names, from, to, value] = checkNetlist(netlist);
nNodes = max([from; to]);
isV = startsWith(names, 'V');
vRows = find(isV);
nV = numel(vRows);

A = zeros(nNodes + nV);
z = zeros(nNodes + nV, 1);

for k = 1:numel(names)
    a = from(k);
    b = to(k);
    switch names{k}(1)
        case 'R'                       % current leaving a: G*(Va - Vb)
            G = 1 / value(k);
            if a > 0, A(a,a) = A(a,a) + G; end
            if b > 0, A(b,b) = A(b,b) + G; end
            if a > 0 && b > 0
                A(a,b) = A(a,b) - G;
                A(b,a) = A(b,a) - G;
            end
        case 'I'                       % known current: right-hand side
            if a > 0, z(a) = z(a) - value(k); end
            if b > 0, z(b) = z(b) + value(k); end
        case 'V'                       % unknown current plus voltage equation
            row = nNodes + find(vRows == k);
            if a > 0, A(a,row) = 1;  A(row,a) = 1;  end
            if b > 0, A(b,row) = -1; A(row,b) = -1; end
            z(row) = value(k);
    end
end

if rcond(A) < 1e-14
    error('CircuitSolver:singular', ['The circuit has no unique solution. ' ...
        'Check for a floating node or a loop of voltage sources.']);
end
x = A \ z;

nodeV = x(1:nNodes);
padded = [0; nodeV];                   % index 1 is ground
elementVoltage = padded(from + 1) - padded(to + 1);
elementCurrent = zeros(numel(names), 1);
for k = 1:numel(names)
    switch names{k}(1)
        case 'R', elementCurrent(k) = elementVoltage(k) / value(k);
        case 'I', elementCurrent(k) = value(k);
        case 'V', elementCurrent(k) = x(nNodes + find(vRows == k));
    end
end
sol = struct('nodeVoltage', nodeV, 'elementVoltage', elementVoltage, ...
    'elementCurrent', elementCurrent, 'A', A, 'z', z);
end
