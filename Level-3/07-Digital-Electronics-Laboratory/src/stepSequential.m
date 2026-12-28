function s = stepSequential(d, s, x)
%STEPSEQUENTIAL  Next state of a designed circuit from its gate equations.
%   S and X are column vectors, so all states can be checked at once.
q = toBits(s, d.bits);  v = q;
if d.inputs > 0, v = [q toBits(x, d.inputs)]; end
y = zeros(size(q));
for k = 1:d.bits
    a = evaluateCover(d.cover{k,1}, v);  b = [];
    if any(strcmpi(d.type, {'jk', 'sr'})), b = evaluateCover(d.cover{k,2}, v); end
    y(:, k) = flipFlop(d.type, q(:, k), a, b);
end
s = fromBits(y);
end
