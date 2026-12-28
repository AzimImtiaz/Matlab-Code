function d = designSequential(next, bits, type)
%DESIGNSEQUENTIAL  Synchronous circuit from a state table.
%   NEXT(s+1, x+1) is the next state for state s and input number x; NaN marks
%   unused states. The result holds one minimised equation per flip-flop input:
%   d.cover{k, 1:2} for the most significant bit first (second column for K, R).
%   Variables are the state bits followed by the input bits.
arguments
    next (:,:) double
    bits (1,1) double {mustBeInteger, mustBePositive}
    type (1,:) char
end
m = log2(size(next, 2));
if m ~= round(m) || size(next, 1) > 2^bits, error('designSequential:table', 'The table needs 2^m columns and at most 2^bits rows.'); end
if any(next(:) >= 2^bits), error('designSequential:table', 'A next state does not exist.'); end
next(end+1:2^bits, :) = NaN;
n = bits + m;  rows = toBits(0:2^n - 1, n);
s = fromBits(rows(:, 1:bits));  x = 0*s;  if m > 0, x = fromBits(rows(:, bits+1:end)); end
target = next(sub2ind(size(next), s + 1, x + 1));  free = isnan(target);  target(free) = 0;
T = toBits(target, bits);  d = struct('bits', bits, 'inputs', m, 'type', type, 'cover', {cell(bits, 2)}, 'literals', 0, 'terms', 0);
for k = 1:bits
    [a, b] = excitation(type, rows(:, k), T(:, k));
    column = {a, b};
    for j = 1:2
        v = column{j};  if isempty(v), continue, end
        v(free) = NaN;
        c = minimiseLogic(find(v == 1).' - 1, find(isnan(v)).' - 1, n);
        d.cover{k, j} = c.cover;  d.literals = d.literals + c.literals;  d.terms = d.terms + size(c.cover, 1);
    end
end
end
