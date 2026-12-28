function c = minimiseLogic(ones_, dontCare, n)
%MINIMISELOGIC  Smallest sum of products (Quine-McCluskey, exact cover).
%   ONES_ and DONTCARE are lists of input numbers, N the number of variables.
%   c.primes   all prime implicants, one row each: 0, 1 or 2 (variable absent)
%   c.cover    chosen implicants        c.essential  rows of c.primes that
%   c.literals number of literals       alone cover some minterm
%   The cover has the fewest terms and, among these, the fewest literals. A
%   branch-and-bound search guarantees this.
arguments
    ones_ (1,:) double
    dontCare (1,:) double
    n (1,1) double {mustBeInteger, mustBeInRange(n, 1, 10)}
end
if any([ones_ dontCare] < 0 | [ones_ dontCare] >= 2^n) || ~isempty(intersect(ones_, dontCare))
    error('minimiseLogic:minterms', 'Minterms must lie in 0..%d and must not be don''t-cares.', 2^n - 1);
end
ones_ = unique(ones_);  cubes = toBitsRow(unique([ones_ dontCare]), n);  primes = zeros(0, n);
while ~isempty(cubes)                             % combine cubes that differ in one variable
    used = false(size(cubes, 1), 1);  next = zeros(0, n);
    for k = 1:size(cubes, 1)
        d = cubes ~= cubes(k, :);
        i = find(sum(d, 2) == 1 & ~any(d & (cubes == 2 | cubes(k, :) == 2), 2));
        used(i) = true;  if ~isempty(i), used(k) = true; end
        i = i(i > k);  m = repmat(cubes(k, :), numel(i), 1);  m(d(i, :)) = 2;  next = [next; m]; %#ok<AGROW>
    end
    primes = [primes; cubes(~used, :)]; %#ok<AGROW>
    cubes = unique(next, 'rows');
end
c.primes = primes;  c.essential = zeros(1, 0);
if isempty(ones_), c.cover = zeros(0, n);  c.literals = 0;  return, end
X = toBitsRow(ones_, n);  T = false(size(primes, 1), numel(ones_));           % prime implicant table
for k = 1:size(primes, 1), T(k, :) = all(X == primes(k, :) | primes(k, :) == 2, 2).'; end
c.essential = find(any(T & sum(T, 1) == 1, 2)).';
literals = sum(primes ~= 2, 2);
best = struct('set', [], 'cost', Inf);
search(c.essential);
c.cover = primes(best.set, :);  c.literals = sum(literals(best.set));

    function search(set)
        cost = 1000*numel(set) + sum(literals(set));
        open_ = find(~any(T(set, :), 1));
        if isempty(open_)
            if cost < best.cost, best = struct('set', set, 'cost', cost); end
            return
        end
        reach = max(sum(T(:, open_), 2));         % bound: terms still needed at least
        if cost + 1000*ceil(numel(open_)/reach) >= best.cost, return, end
        [~, j] = min(sum(T(:, open_), 1));        % the minterm with the fewest choices
        choice = find(T(:, open_(j))).';
        [~, o] = sort(sum(T(choice, open_), 2), 'descend');
        for k_ = choice(o), search([set k_]); end
    end
end

function b = toBitsRow(v, n), b = mod(floor(v(:)./2.^(n-1:-1:0)), 2); end
