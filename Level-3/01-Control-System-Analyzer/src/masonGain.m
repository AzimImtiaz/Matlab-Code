function [T, info] = masonGain(edges, source, sink, s)
%MASONGAIN  Gain of a signal flow graph by Mason's rule at the frequencies s.
%   EDGES is a struct array with fields from, to (node numbers) and G
%   (transfer function). T = sum(P_k*Delta_k)/Delta, where
%   Delta = 1 - (loops) + (pairs of non-touching loops) - ...
%   INFO lists the forward paths and loops as rows of node numbers.
arguments
    edges (1,:) struct
    source (1,1) double {mustBeInteger, mustBePositive}
    sink (1,1) double {mustBeInteger, mustBePositive}
    s double
end
n = max([edges.from edges.to]);
W = cell(n);                                    % W{a,b}: branch gain a -> b
for e = edges
    g = evalTf(e.G, s);
    if isempty(W{e.from, e.to}), W{e.from, e.to} = g;
    else, W{e.from, e.to} = W{e.from, e.to} + g; end
end
linked = ~cellfun(@isempty, W);
paths = walk(linked, source, sink);
loops = {};
for a = 1:n                                     % each loop once, from its lowest node
    allowed = linked;  allowed(:, 1:a-1) = false;  allowed(1:a-1, :) = false;
    loops = [loops, walk(allowed, a, a)]; %#ok<AGROW>
end
gainOf = @(nodes) chain(W, nodes);
loopGain = cellfun(gainOf, loops, 'UniformOutput', false);
Delta = determinant(loops, loopGain, 1:numel(loops), s);
T = zeros(size(s));
for k = 1:numel(paths)
    free = find(cellfun(@(q) isempty(intersect(q, paths{k})), loops));
    T = T + gainOf(paths{k}).*determinant(loops, loopGain, free, s);
end
T = T./Delta;
info = struct('paths', {paths}, 'loops', {loops});
end

function D = determinant(loops, g, use, s)
% Recursion over sets of mutually non-touching loops.
D = ones(size(s));
for i = 1:numel(use)
    k = use(i);
    rest = use(i+1:end);
    rest = rest(arrayfun(@(j) isempty(intersect(loops{k}, loops{j})), rest));
    D = D - g{k}.*determinant(loops, g, rest, s);
end
end

function g = chain(W, nodes)
g = 1;
for i = 1:numel(nodes)-1, g = g.*W{nodes(i), nodes(i+1)}; end
end

function found = walk(linked, from, to)
% All routes from FROM to TO that visit no node twice (depth-first search).
found = {};
stack = {from};
while ~isempty(stack)
    route = stack{end};  stack(end) = [];
    for next = find(linked(route(end), :))
        if next == to, found{end+1} = [route next]; %#ok<AGROW>
        elseif ~ismember(next, route), stack{end+1} = [route next]; end %#ok<AGROW>
    end
end
end
