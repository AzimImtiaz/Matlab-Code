function w = simulateGates(net, stimulus, tEnd, initial)
%SIMULATEGATES  Event-driven simulation of a gate network with delays.
%   NET is a struct array with the fields type, in (cell of names), out and
%   delay in ns. STIMULUS is a cell array {name, times, values}. INITIAL is a
%   struct with start values for nodes in feedback loops (others are found by
%   settling the network at t = 0).
%   W.t, W.v hold the changes of every node: W.v.(node) = [time value; ...].
%   Pulses shorter than a gate delay pass (transport delay).
%   Gate types: not, buf, and, or, nand, nor, xor, xnor with any number of inputs.
if nargin < 4, initial = struct(); end
names = unique([{net.out}, stimulus(:,1).', [net.in]]);  N = numel(names);
index = cell2struct(num2cell(1:N), names, 2);
state = zeros(1, N);  G = numel(net);
for f = fieldnames(initial).', state(index.(f{1})) = initial.(f{1}); end
for k = 1:size(stimulus, 1), state(index.(stimulus{k,1})) = stimulus{k,3}(1); end
in = cell(1, G);  out = zeros(1, G);  load_ = cell(1, N);
for g = 1:G
    in{g} = cellfun(@(s) index.(s), net(g).in);  out(g) = index.(net(g).out);
    for i = unique(in{g}), load_{i}(end+1) = g; end
end
for pass = 1:4*G + 4                              % settle without delays
    old = state;
    for g = 1:G, state(out(g)) = gate(net(g).type, state(in{g})); end
    if isequal(old, state), break, end
end
if ~isequal(old, state), error('simulateGates:unstable', 'The network oscillates at t = 0.'); end
history = arrayfun(@(v) [0 v], state, 'UniformOutput', false);
events = zeros(0, 3);                             % time, node, value
for k = 1:size(stimulus, 1)
    events = [events; stimulus{k,2}(2:end).', repmat(index.(stimulus{k,1}), numel(stimulus{k,2}) - 1, 1), stimulus{k,3}(2:end).']; %#ok<AGROW>
end
count = 0;  planned = state(out);                 % last value scheduled for each gate
while ~isempty(events)
    now_ = min(events(:,1));
    if now_ > tEnd, break, end
    i = abs(events(:,1) - now_) < 1e-9;  due = events(i, :);  events(i, :) = [];
    touched = [];
    for e = due.'
        if state(e(2)) ~= e(3), state(e(2)) = e(3);  history{e(2)}(end+1, :) = [now_ e(3)];  touched = [touched load_{e(2)}]; end %#ok<AGROW>
    end
    for g = reshape(unique(touched), 1, [])
        v = gate(net(g).type, state(in{g}));
        if v ~= planned(g), events(end+1, :) = [now_ + net(g).delay, out(g), v];  planned(g) = v; end %#ok<AGROW>
    end
    count = count + 1;
    if count > 1e5, error('simulateGates:events', 'Too many events: the network oscillates.'); end
end
w.t = tEnd;
for k = 1:N, w.v.(names{k}) = history{k}; end
end

function y = gate(type, x)
switch type
    case 'not',  y = 1 - x;
    case 'buf',  y = x;
    case 'and',  y = all(x);
    case 'nand', y = ~all(x);
    case 'or',   y = any(x);
    case 'nor',  y = ~any(x);
    case 'xor',  y = mod(sum(x), 2);
    case 'xnor', y = 1 - mod(sum(x), 2);
    otherwise, error('simulateGates:type', 'Unknown gate "%s".', type);
end
y = double(y);
end
