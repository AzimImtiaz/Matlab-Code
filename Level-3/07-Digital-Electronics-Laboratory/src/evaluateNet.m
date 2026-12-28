function Y = evaluateNet(net, inputs, X, outputs)
%EVALUATENET  Final output values of a network without feedback.
%   X has one row per case and one column per name in INPUTS.
value = struct();
for k = 1:numel(inputs), value.(inputs{k}) = X(:, k) == 1; end
todo = 1:numel(net);
while ~isempty(todo)
    ready = false(size(todo));
    for q = 1:numel(todo)
        g = net(todo(q));
        if ~all(isfield(value, g.in)), continue, end
        x = cellfun(@(s) value.(s), g.in, 'UniformOutput', false);  x = [x{:}];
        switch g.type
            case 'not',  y = ~x;
            case 'buf',  y = x;
            case 'and',  y = all(x, 2);
            case 'nand', y = ~all(x, 2);
            case 'or',   y = any(x, 2);
            case 'nor',  y = ~any(x, 2);
            case 'xor',  y = mod(sum(x, 2), 2) == 1;
            case 'xnor', y = mod(sum(x, 2), 2) == 0;
            otherwise, error('evaluateNet:type', 'Unknown gate "%s".', g.type);
        end
        value.(g.out) = y;  ready(q) = true;
    end
    if ~any(ready), error('evaluateNet:order', 'Missing input or feedback at gate "%s".', net(todo(1)).out); end
    todo(ready) = [];
end
Y = zeros(size(X, 1), numel(outputs));
for k = 1:numel(outputs), Y(:, k) = value.(outputs{k}); end
end
