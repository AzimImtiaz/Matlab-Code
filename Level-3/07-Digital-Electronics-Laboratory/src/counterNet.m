function b = counterNet(kind)
%COUNTERNET  Three-bit binary counter from NAND flip-flops at gate level.
%   'ripple'       each flip-flop is clocked by the inverted output before it
%   'synchronous'  common clock, D inputs Q0', Q1^Q0, Q2^(Q1 Q0)
%   Outputs Q2 Q1 Q0 and Y = 1 for the count 4 (a decoder with gate delay).
one = logicBlock('dff').net;  net = one([]);
for k = 0:2
    for g = one                                   % copy with a suffix for every node
        g.in = strcat(g.in, sprintf('_%d', k));  g.out = sprintf('%s_%d', g.out, k);  net(end+1) = g; %#ok<AGROW>
    end
end
wire = @(from, to) struct('type', 'buf', 'in', {{from}}, 'out', to, 'delay', 0.1);
switch kind
    case 'ripple'
        net = [net, wire('CK', 'CK_0'), wire('QN_0', 'CK_1'), wire('QN_1', 'CK_2'), ...
            wire('QN_0', 'D_0'), wire('QN_1', 'D_1'), wire('QN_2', 'D_2')];
    case 'synchronous'
        gate = @(type, in, out, d) struct('type', type, 'in', {in}, 'out', out, 'delay', d);
        net = [net, wire('CK', 'CK_0'), wire('CK', 'CK_1'), wire('CK', 'CK_2'), wire('QN_0', 'D_0'), ...
            gate('xor', {'Q_1', 'Q_0'}, 'D_1', 3), gate('and', {'Q_1', 'Q_0'}, 'T', 2), gate('xor', {'Q_2', 'T'}, 'D_2', 3)];
    otherwise, error('counterNet:kind', 'Unknown counter "%s".', kind);
end
net(end+1) = struct('type', 'and', 'in', {{'Q_2', 'QN_1', 'QN_0'}}, 'out', 'Y', 'delay', 2);
start = struct();                                 % consistent state Q = 0 for every flip-flop
for k = 0:2
    v = {'n1', 1; 'n2', 1; 'n3', 1; 'n4', 0; 'Q', 0; 'QN', 1; 'D', 1};               % clock low
    if strcmp(kind, 'ripple') && k > 0, v([1 3 4], 2) = {0; 0; 1};  v(end+1,:) = {'CK', 1}; end   % clock high: 0 is stored
    for f = v.', start.(sprintf('%s_%d', f{1}, k)) = f{2}; end
end
b = struct('net', net, 'initial', start);
end
