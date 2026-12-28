function tests = testDigitalElectronics
%TESTDIGITALELECTRONICS Level-3 Project 07: logic checked with truth tables.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
end

function [Y, X, b] = table_(name, n)
b = logicBlock(name, n);  k = numel(b.inputs);
X = toBits(0:2^k - 1, k);  Y = evaluateNet(b.net, b.inputs, X, b.outputs);
end

% --- Numbers ------------------------------------------------------------------
function testConversionAgainstMatlab(t)
rng(2);
for v = [0 1 255 randi(2^40, 1, 30)]
    for base = [2 8 16 36]
        verifyEqual(t, convertBase(sprintf('%d', v), 10, base), dec2base(v, base));
        verifyEqual(t, convertBase(dec2base(v, base), base, 10), sprintf('%d', v));
    end
end
verifyEqual(t, convertBase('-1A.8', 16, 2), '-11010.1');
verifyEqual(t, convertBase('0.1', 10, 2, 8), '0.00011001');
for bad = {{'129', 8, 2}, {'1.2.3', 10, 2}, {'', 10, 2}}
    verifyError(t, @() convertBase(bad{1}{:}), 'convertBase:digits');
end
end

function testTwosComplementExhaustive(t)
v = -128:127;
verifyEqual(t, fromBits(toBits(v, 8), true).', v);
verifyEqual(t, char('0' + toBits(200, 8)), dec2bin(200, 8));
verifyError(t, @() toBits(256, 8), 'toBits:range');
end

function testBinaryAdditionExhaustive(t)
for a = -8:7
    for b = -8:7
        for c = 0:1
            [s, f] = addBits(toBits(a, 4), toBits(b, 4), c);  y = a + b + c;
            verifyEqual(t, f.overflow, double(y > 7 || y < -8));
            verifyEqual(t, f.carry, double(mod(a, 16) + mod(b, 16) + c > 15));
            if ~f.overflow, verifyEqual(t, fromBits(s, true), y); end
        end
    end
end
end

function testBcdAndGray(t)
rng(4);
for k = 1:200
    x = randi([0 9999]);  y = randi([0 9999]);  d = @(v) sprintf('%04d', v) - '0';
    [s, c] = addBcd(d(x), d(y));  verifyEqual(t, 1e4*c + s*[1000; 100; 10; 1], x + y);
end
verifyError(t, @() addBcd(10, 1), 'addBcd:digits');
g = grayCode(toBits(0:63, 6));
verifyEqual(t, sum(xor(g, circshift(g, 1)), 2), ones(64, 1));               % one change per step, also at the end
verifyEqual(t, grayCode(g, 'decode'), toBits(0:63, 6));
end

% --- Boolean algebra ----------------------------------------------------------
function testExpressionParser(t)
X = toBits(0:15, 4) == 1;  A = X(:,1);  B = X(:,2);  C = X(:,3);  D = X(:,4);
list = {'A''B + C(D + A)''', (~A & B) | (C & ~(D | A)); 'A^B*C', xor(A, B & C); '(AB)'' + 0', ~(A & B); ...
    '((A+B)(C+D))''''', (A | B) & (C | D); '1', true(16, 1)};
for k = 1:size(list, 1), verifyEqual(t, evaluateLogic(list{k,1}, 'ABCD', double(X)), double(list{k,2}), list{k,1}); end
for bad = {'A+', '(A', 'AB)', 'A?B', ''}
    verifyError(t, @() evaluateLogic(bad{1}, 'AB', [0 1]), 'evaluateLogic:syntax');
end
end

function testBooleanIdentities(t)
X = toBits(0:7, 3);  e = @(s) evaluateLogic(s, 'ABC', X);
pairs = {'(A+B)''', 'A''B'''; '(AB)''', 'A''+B'''; 'A+AB', 'A'; 'A+A''B', 'A+B'; 'AB+A''C+BC', 'AB+A''C'; 'A(B+C)', 'AB+AC'};
for p = pairs.', verifyEqual(t, e(p{1}), e(p{2}), p{1}); end
end

function testMinimiserAllThreeVariableFunctions(t)
% all 256 functions: equal truth table and smallest size by brute force
X = toBits(0:7, 3);  cubes = toBase3(0:26, 3);  V = zeros(8, 27);
for k = 1:27, V(:,k) = evaluateCover(cubes(k,:), X); end
for f = 0:255
    want = toBits(f, 8).';  c = minimiseLogic(find(want).' - 1, [], 3);
    verifyEqual(t, evaluateCover(c.cover, X), want);
    inside = find(all(V <= want, 1));             % implicants of the function
    size_ = 0;
    if any(want)
        for size_ = 1:4
            sets = nchoosek(inside, min(size_, numel(inside)));
            if size(sets, 2) < size_, sets = inside; end
            if any(arrayfun(@(r) all(any(V(:, sets(r,:)), 2) == want), 1:size(sets, 1))), break, end
        end
    end
    verifyEqual(t, size(c.cover, 1), size_);
end
end

function b = toBase3(v, n), b = mod(floor(v(:)./3.^(n-1:-1:0)), 3); end

function testMinimiserWithDontCares(t)
rng(6);
for n = [4 5 6]
    for trial = 1:15
        r = rand(1, 2^n);  one = find(r < 0.4) - 1;  free = find(r > 0.8) - 1;
        c = minimiseLogic(one, free, n);  y = evaluateCover(c.cover, toBits(0:2^n - 1, n)).';
        verifyTrue(t, all(y(one + 1)) && ~any(y(setdiff(0:2^n - 1, [one free]) + 1)));
    end
end
c = minimiseLogic([4 8 10 11 12 15], [9 14], 4);                             % textbook example
verifyEqual(t, [size(c.cover, 1) numel(c.essential)], [3 2]);
verifyEqual(t, coverText(minimiseLogic(0:7, [], 3).cover, 'ABC'), '1');
verifyEqual(t, coverText(minimiseLogic([], [], 3).cover, 'ABC'), '0');
verifyError(t, @() minimiseLogic(8, [], 3), 'minimiseLogic:minterms');
verifyError(t, @() minimiseLogic(1, 1, 3), 'minimiseLogic:minterms');
end

% --- Combinational circuits: all input combinations ---------------------------
function testSelectors(t)
[Y, X] = table_('mux4', 2);  s = fromBits(X(:,1:2));  d = fliplr(X(:,3:6));
verifyEqual(t, Y, d(sub2ind(size(d), (1:64).', s + 1)));
[Y, X] = table_('demux4', 2);  want = zeros(8, 4);
for k = 1:8, want(k, 4 - fromBits(X(k,1:2))) = X(k,3); end
verifyEqual(t, Y, want);
[Y, X] = table_('decoder3', 3);  want = zeros(16, 8);
for k = 1:16, want(k, 8 - fromBits(X(k,2:4))) = X(k,1); end
verifyEqual(t, Y, want);
end

function testPriorityEncoderAndComparator(t)
[Y, X] = table_('priority4', 4);
for k = 1:16
    first = find(X(k,:), 1);  want = [0 0 0];  if ~isempty(first), want = [toBits(4 - first, 2) 1]; end
    verifyEqual(t, Y(k,:), want);
end
[Y, X] = table_('comparator', 4);  a = fromBits(X(:,1:4));  b = fromBits(X(:,5:8));
verifyEqual(t, Y, double([a > b, a == b, a < b]));
end

function testAdders(t)
for name = {'ripple', 'lookahead'}
    [Y, X] = table_(name{1}, 4);
    verifyEqual(t, fromBits(Y), fromBits(X(:,1:4)) + fromBits(X(:,5:8)) + X(:,9), name{1});
end
rng(1);  b = logicBlock('lookahead', 16);  X = randi([0 1], 500, 33);
verifyEqual(t, fromBits(evaluateNet(b.net, b.inputs, X, b.outputs)), fromBits(X(:,1:16)) + fromBits(X(:,17:32)) + X(:,33));
[Y, X] = table_('addsub', 4);  a = fromBits(X(:,1:4), true);  c = fromBits(X(:,5:8), true);
exact = a + (1 - 2*X(:,9)).*c;  ok = Y(:,1) == 0;
verifyEqual(t, Y(:,1), double(exact > 7 | exact < -8));  verifyEqual(t, fromBits(Y(ok,3:6), true), exact(ok));
verifyError(t, @() logicBlock('lookahead', 6), 'logicBlock:size');
verifyError(t, @() logicBlock('toaster'), 'logicBlock:name');
end

% --- Event simulation ---------------------------------------------------------
function testEventSimulationSettlesToTruthTable(t)
b = logicBlock('ripple', 3);  rng(3);
for trial = 1:25
    v = randi([0 1], 2, 7);
    stim = [b.inputs.', repmat({[0 5]}, 7, 1), num2cell(v.', 2)];
    w = simulateGates(b.net, stim, 200);
    y = cellfun(@(s) w.v.(s)(end, 2), b.outputs);
    verifyEqual(t, y, evaluateNet(b.net, b.inputs, v(2,:), b.outputs));
end
end

function testRippleDelayFormula(t)
% carry: 2 ns AND + 2 ns OR per stage; the last sum needs one XOR (3 ns) instead
for n = [4 8 16]
    b = logicBlock('ripple', n);
    stim = [compose('A%d', (0:n-1).'), repmat({0}, n, 1), repmat({1}, n, 1); compose('B%d', (0:n-1).'), repmat({0}, n, 1), repmat({0}, n, 1); {'C0', [0 10], [0 1]}];
    w = simulateGates(b.net, stim, 300);
    verifyEqual(t, w.v.(sprintf('C%d', n))(end, 1) - 10, 4*n);
end
end

function testHazard(t)
stim = {'A', [0 10], [1 0]; 'B', 0, 1; 'C', 0, 1};
c = minimiseLogic([1 3 6 7], [], 3);
w = simulateGates(coverNet(c.cover, 'ABC', 'F'), stim, 50);
verifyEqual(t, size(w.v.F, 1), 3);  verifyEqual(t, diff(w.v.F(2:3, 1)), 1);  % pulse as wide as the inverter delay
w = simulateGates(coverNet(c.primes, 'ABC', 'F'), stim, 50);
verifyEqual(t, size(w.v.F, 1), 1);
ring = struct('type', 'not', 'in', {{'a'}}, 'out', 'a', 'delay', 1);
verifyError(t, @() simulateGates(ring, cell(0, 3), 10), 'simulateGates:unstable');
end

function testGateLevelFlipFlop(t)
rng(8);  b = logicBlock('dff');  ck = 0:20:800;  change = sort(randi([1 799], 1, 60));
change = unique(change(mod(change, 40) < 13 | mod(change, 40) > 23));        % set-up and hold time respected
stim = {'CK', ck, mod(0:numel(ck)-1, 2); 'D', [0 change], mod(0:numel(change), 2)};
w = simulateGates(b.net, stim, 800);  rise = 20:40:780;
verifyEqual(t, sampleWave(w.v.Q, rise + 10), sampleWave([stim{2,2}; stim{2,3}].', rise));
for q = w.v.Q(2:end, 1).', verifyLessThanOrEqual(t, q - max(rise(rise <= q)), 6); end   % changes only after a rising edge
end

function testGateLevelCounters(t)
ck = 0:20:400;
for kind = {'ripple', 'synchronous'}
    b = counterNet(kind{1});  w = simulateGates(b.net, {'CK', ck, mod(0:numel(ck)-1, 2)}, 400, b.initial);
    at = 38:40:400;  v = 4*sampleWave(w.v.Q_2, at) + 2*sampleWave(w.v.Q_1, at) + sampleWave(w.v.Q_0, at);
    verifyEqual(t, v, mod(1:numel(at), 8), kind{1});
end
end

% --- Sequential design --------------------------------------------------------
function testFlipFlopTables(t)
q = [0 0 0 0 1 1 1 1];  a = [0 0 1 1 0 0 1 1];  b = [0 1 0 1 0 1 0 1];
verifyEqual(t, flipFlop('jk', q, a, b), [0 0 1 1 1 0 1 0]);
verifyEqual(t, flipFlop('sr', q, a, b), [0 0 1 NaN 1 0 1 NaN]);
verifyEqual(t, flipFlop('t', q, a), double(xor(q, a)));  verifyEqual(t, flipFlop('d', q, a), a);
for type = {'d', 't', 'jk', 'sr'}                 % excitation inverts the characteristic table
    for now_ = 0:1
        for next = 0:1
            [x, y] = excitation(type{1}, now_, next);  if isempty(y), y = 0; end
            for i = options(x), for j = options(y), verifyEqual(t, flipFlop(type{1}, now_, i, j), next); end, end %#ok<ALIGN>
        end
    end
end
end

function v = options(x), if isnan(x), v = [0 1]; else, v = x; end, end

function testCountersAllTypes(t)
for type = {'D', 'T', 'JK', 'SR'}
    for m = [6 10 13]
        d = designSequential(mod((0:m-1).' + 1, m), 4, type{1});  s = (0:m-1).';
        verifyEqual(t, stepSequential(d, s, []), mod(s + 1, m));
    end
end
verifyError(t, @() designSequential([0; 9], 2, 'D'), 'designSequential:table');
end

function testSequenceDetector(t)
rng(9);  d = designSequential([0 1; 2 1; 0 3; 2 4; 2 1], 3, 'JK');  x = randi([0 1], 1, 400);  s = 0;  y = zeros(1, 400);
for k = 1:400, s = stepSequential(d, s, x(k));  y(k) = s == 4; end
verifyEqual(t, find(y), strfind(x, [1 0 1 1]) + 3);                          % overlapping sequences too
end

function testRegisters(t)
q = [1 0 1 1];
verifyEqual(t, shiftRegister(q, 'right', 0), [0 1 0 1]);  verifyEqual(t, shiftRegister(q, 'left', 0), [0 1 1 0]);
verifyEqual(t, shiftRegister(q, 'load', [0 0 1 1]), [0 0 1 1]);  verifyEqual(t, shiftRegister(q, 'hold', []), q);
s = [0 0 0 1];  seen = [];
for k = 1:15, s = shiftRegister(s, 'lfsr', [4 3]);  seen(end+1) = fromBits(s); end %#ok<AGROW>
verifyEqual(t, sort(seen), 1:15);                                            % maximal length
verifyError(t, @() shiftRegister(q, 'load', [1 1]), 'shiftRegister:load');
end

% --- Traffic light ------------------------------------------------------------
function testTrafficEquations(t)
c = trafficData();  d = designSequential(c.next, 3, 'D');  [s, x] = ndgrid(0:7, 0:15);
verifyEqual(t, stepSequential(d, s(:), x(:)), c.next(:));
end

function testTrafficSafety(t)
c = trafficData();  o = c.output;
verifyEqual(t, [sum(o(:,1:3), 2), sum(o(:,4:6), 2)], ones(8, 2));             % exactly one lamp per road
go = [~o(:,1), ~o(:,4), o(:,7) == 1];
verifyLessThanOrEqual(t, sum(go, 2), 1);                                    % never two streams
verifyTrue(t, all(all(c.next(:, 1:8) == (0:7).')));                          % no change before the minimum time
for s = 0:7                                       % a green state is left only through yellow, walk through clearance
    n = setdiff(c.next(s+1, :), s);
    if o(s+1, 3) || o(s+1, 6) || o(s+1, 7), verifyEqual(t, n, s + 1); end
    if o(s+1, 2) || o(s+1, 5), verifyEqual(t, sum(go(n+1, :)), 0); end        % yellow is followed by all red
end
end

function testTrafficServesEverybody(t)
limit = [trafficWorstCase(3) trafficWorstCase(6)];
verifyTrue(t, all(isfinite(limit)));
c = trafficData();  d = designSequential(c.next, 3, 'D');  rng(11);
r = simulateTraffic(d, sort(3000*rand(1, 60)), sort(3000*rand(1, 60)), 3000);
verifyLessThanOrEqual(t, max(r.pedestrian), limit(2) + 1);
r = simulateTraffic(d, zeros(1, 0), zeros(1, 0), 100);
verifyEqual(t, r.state, zeros(1, 100));                                      % rests at main green
end
