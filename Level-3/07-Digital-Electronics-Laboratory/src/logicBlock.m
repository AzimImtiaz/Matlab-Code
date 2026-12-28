function b = logicBlock(name, n)
%LOGICBLOCK  Gate network of a standard circuit.
%   b.net, b.inputs, b.outputs. All words have the most significant bit first.
%   'mux4' 'demux4' 'decoder3' 'priority4' 'comparator' 'segments'
%   'ripple' (N-bit adder) 'lookahead' (4-bit carry generation per group)
%   'addsub' (N-bit adder/subtractor) 'dff' (edge-triggered, six NAND gates)
%   Delays: inverter 1 ns, other gates 2 ns, XOR 3 ns (assumed values).
if nargin < 2, n = 4; end
net = struct('type', {}, 'in', {}, 'out', {}, 'delay', {});
word = @(p, m) compose('%s%d', p, m-1:-1:0);
switch name
    case 'mux4'                                   % Y = D[S]
        in = [word('S', 2) word('D', 4)];  out = {'Y'};  inverter('S1', 'N1');  inverter('S0', 'N0');
        s = {{'N1','N0'}, {'N1','S0'}, {'S1','N0'}, {'S1','S0'}};
        for k = 0:3, add('and', [s{k+1}, sprintf('D%d', k)], sprintf('P%d', k)); end
        add('or', {'P0', 'P1', 'P2', 'P3'}, 'Y');
    case 'demux4'
        in = {'S1', 'S0', 'D'};  out = word('Y', 4);  inverter('S1', 'N1');  inverter('S0', 'N0');
        s = {{'N1','N0'}, {'N1','S0'}, {'S1','N0'}, {'S1','S0'}};
        for k = 0:3, add('and', [s{k+1}, 'D'], sprintf('Y%d', k)); end
    case 'decoder3'                               % enable E, outputs active high
        in = {'E', 'A2', 'A1', 'A0'};  out = word('Y', 8);
        for k = 0:2, inverter(sprintf('A%d', k), sprintf('N%d', k)); end
        for k = 0:7
            q = toBits(k, 3);  pick = {'A2', 'A1', 'A0'};  neg = {'N2', 'N1', 'N0'};  pick(q == 0) = neg(q == 0);
            add('and', [{'E'}, pick], sprintf('Y%d', k));
        end
    case 'priority4'                              % code of the highest active input, V = valid
        in = word('D', 4);  out = {'A1', 'A0', 'V'};  inverter('D2', 'N2');
        add('or', {'D3', 'D2'}, 'A1');  add('and', {'N2', 'D1'}, 'P');  add('or', {'D3', 'P'}, 'A0');  add('or', in, 'V');
    case 'comparator'                             % A > B, A = B, A < B
        in = [word('A', n) word('B', n)];  out = {'G', 'E', 'L'};  g = {};  e = {};
        for k = n-1:-1:0
            a = sprintf('A%d', k);  c = sprintf('B%d', k);  add('xnor', {a, c}, sprintf('X%d', k));  inverter(c, sprintf('M%d', k));
            add('and', [{a, sprintf('M%d', k)}, e], sprintf('T%d', k));  g{end+1} = sprintf('T%d', k);  e{end+1} = sprintf('X%d', k); %#ok<AGROW>
        end
        add('or', g, 'G');  add('and', e, 'E');  add('nor', {'G', 'E'}, 'L');
    case 'segments'                               % BCD to seven segments a..g, minimised
        in = {'A3', 'A2', 'A1', 'A0'};  out = compose('S%s', 'abcdefg'.').';
        digit = [1 1 1 1 1 1 0; 0 1 1 0 0 0 0; 1 1 0 1 1 0 1; 1 1 1 1 0 0 1; 0 1 1 0 0 1 1; 1 0 1 1 0 1 1; ...
            1 0 1 1 1 1 1; 1 1 1 0 0 0 0; 1 1 1 1 1 1 1; 1 1 1 1 0 1 1];
        for k = 0:3, inverter(sprintf('A%d', k), sprintf('N%d', k)); end
        for j = 1:7, sumOfProducts(minimiseLogic(find(digit(:,j)).' - 1, 10:15, 4).cover, in, {'N3', 'N2', 'N1', 'N0'}, out{j}); end
    case {'ripple', 'addsub'}
        in = [word('A', n) word('B', n) {'C0'}];  out = [sprintf('C%d', n) word('S', n)];
        b_ = 'B';  if strcmp(name, 'addsub'), b_ = 'Z'; end                    % C0 = 1: subtract
        for k = 0:n-1
            a = sprintf('A%d', k);  c = sprintf('%s%d', b_, k);
            if b_ == 'Z', add('xor', {sprintf('B%d', k), 'C0'}, c); end
            add('xor', {a, c}, sprintf('P%d', k));  add('xor', {sprintf('P%d', k), sprintf('C%d', k)}, sprintf('S%d', k));
            add('and', {a, c}, sprintf('G%d', k));  add('and', {sprintf('P%d', k), sprintf('C%d', k)}, sprintf('H%d', k));
            add('or', {sprintf('G%d', k), sprintf('H%d', k)}, sprintf('C%d', k+1));
        end
        if b_ == 'Z', add('xor', {sprintf('C%d', n), sprintf('C%d', n-1)}, 'V');  out = [{'V'} out]; end
    case 'lookahead'
        if mod(n, 4), error('logicBlock:size', 'The look-ahead adder needs a multiple of four bits.'); end
        in = [word('A', n) word('B', n) {'C0'}];  out = [sprintf('C%d', n) word('S', n)];
        for k = 0:n-1
            p = sprintf('P%d', k);  g = sprintf('G%d', k);
            add('xor', {sprintf('A%d', k), sprintf('B%d', k)}, p);  add('and', {sprintf('A%d', k), sprintf('B%d', k)}, g);
            add('xor', {p, sprintf('C%d', k)}, sprintf('S%d', k));
        end
        for base = 0:4:n-1
            for k = base:base+3                   % carry directly from the group input
                terms = {sprintf('G%d', k)};
                for j = k:-1:base
                    chain = compose('P%d', j:k);  source = sprintf('G%d', j-1);  if j == base, source = sprintf('C%d', base); end
                    add('and', [chain, {source}], sprintf('T%d_%d', k, j));  terms{end+1} = sprintf('T%d_%d', k, j); %#ok<AGROW>
                end
                add('or', terms, sprintf('C%d', k+1));
            end
        end
    case 'dff'                                    % 7474 principle: D, CK, Q, QN
        in = {'D', 'CK'};  out = {'Q', 'QN'};
        add('nand', {'n4', 'n2'}, 'n1');  add('nand', {'n1', 'CK'}, 'n2');  add('nand', {'n2', 'CK', 'n4'}, 'n3');
        add('nand', {'n3', 'D'}, 'n4');   add('nand', {'n2', 'QN'}, 'Q');   add('nand', {'n3', 'Q'}, 'QN');
    otherwise, error('logicBlock:name', 'Unknown block "%s".', name);
end
b = struct('net', net, 'inputs', {in}, 'outputs', {out});

    function add(type, inputs, output)
        d = 2;  if strcmp(type, 'not'), d = 1; elseif startsWith(type, 'x'), d = 3; end
        net(end+1) = struct('type', type, 'in', {inputs}, 'out', output, 'delay', d);
    end
    function inverter(a, y), add('not', {a}, y); end
    function sumOfProducts(cover, yes, no, y)
        t = cell(1, size(cover, 1));
        for q = 1:numel(t)
            lit = [yes(cover(q,:) == 1), no(cover(q,:) == 0)];
            if isscalar(lit), t{q} = lit{1};
            else, t{q} = sprintf('%s_%d', y, q);  add('and', lit, t{q}); end
        end
        if isscalar(t), add('buf', t, y); else, add('or', t, y); end
    end
end
