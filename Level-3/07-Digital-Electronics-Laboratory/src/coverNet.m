function net = coverNet(cover, names, output)
%COVERNET  Two-level AND-OR network of a sum of products, inverters 1 ns.
net = struct('type', {}, 'in', {}, 'out', {}, 'delay', {});
for j = find(any(cover == 0, 1)), net(end+1) = struct('type', 'not', 'in', {{names(j)}}, 'out', ['n' names(j)], 'delay', 1); end %#ok<AGROW>
terms = compose('t%d', 1:size(cover, 1));
for q = 1:size(cover, 1)
    lit = [cellstr(names(cover(q,:) == 1).').', strcat('n', cellstr(names(cover(q,:) == 0).')).'];
    lit = lit(~cellfun(@(s) isempty(s) || strcmp(s, 'n'), lit));
    net(end+1) = struct('type', 'and', 'in', {lit}, 'out', terms{q}, 'delay', 2); %#ok<AGROW>
end
net(end+1) = struct('type', 'or', 'in', {terms}, 'out', output, 'delay', 2);
end
