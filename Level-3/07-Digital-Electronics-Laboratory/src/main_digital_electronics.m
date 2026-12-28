%MAIN_DIGITAL_ELECTRONICS Level-3 Project 07: logic design and verification.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'digital_electronics_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];
fprintf('LEVEL-3 PROJECT 07: DIGITAL ELECTRONICS LABORATORY\n');

%% 1. Number systems and binary arithmetic
fprintf('\n--- 1. Number systems ---\n');
for c = {{'2026.625', 10, 2}, {'11111101010.101', 2, 16}, {'7EA.A', 16, 8}, {'0.1', 10, 2}}
    fprintf('%s (base %d) = %s (base %d)\n', c{1}{1}, c{1}{2}, convertBase(c{1}{:}, 16), c{1}{3});
end
for p = [90 60; -70 -80; 100 -28].'
    [s, f] = addBits(toBits(p(1), 8), toBits(p(2), 8));
    fprintf('%4d + %4d = %4d in 8 bits (%s), carry %d, overflow %d\n', p, fromBits(s, true), char('0' + s), f.carry, f.overflow);
end
[d, c] = addBcd([5 8 3 9], [2 7 6 7]);  fprintf('BCD 5839 + 2767 = %s, carry %d\n', sprintf('%d', d));
g = grayCode(toBits(0:15, 4));  fprintf('Gray code 0-15: %s\n', strjoin(cellstr(char('0' + g)).', ' '));

%% 2. Logic minimisation
fprintf('\n--- 2. Minimisation (Quine-McCluskey) ---\n');
X = toBits(0:15, 4);
raw = 'A''B''C''D'' + A''B''CD'' + A''BC''D + A''BCD + AB''C''D'' + AB''CD'' + ABC''D + ABCD + A''BCD''';
ones1 = find(evaluateLogic(raw, 'ABCD', X)).' - 1;
cases = {'given expression', ones1, []; 'prime number 0-15', [2 3 5 7 11 13], []; 'BCD digit, segment e', [0 2 6 8], 10:15; 'cyclic map', [0 1 5 7 8 10 14 15], []};
fig = newFigure('K-maps', [1000 860]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
fprintf('given expression: %s\n', raw);
for k = 1:4
    c = minimiseLogic(cases{k,2}, cases{k,3}, 4);  text_ = coverText(c.cover, 'ABCD');
    ok = evaluateCover(c.cover, X);  care = setdiff(0:15, cases{k,3}) + 1;  want = ismember(0:15, cases{k,2}).';
    fprintf('%-22s F = %-32s %d primes, %d essential, %2d literals, truth table %s\n', cases{k,1}, text_, ...
        size(c.primes, 1), numel(c.essential), c.literals, equal(isequal(ok(care), double(want(care)))));
    ax = nexttile;  drawKmap(ax, cases{k,2}, cases{k,3}, c.cover, 'ABCD');  title(ax, {[cases{k,1} ':'], ['F = ' text_]});
end
exportFigure(fig, root, '01_kmaps.png');

%% 3. Hazard
fprintf('\n--- 3. Static hazard of F = AB + A''C ---\n');
c = minimiseLogic([1 3 6 7], [], 3);  safe = c.primes;
clock_ = {'A', [0 10 25], [1 0 1]; 'B', 0, 1; 'C', 0, 1};
w1 = simulateGates(coverNet(c.cover, 'ABC', 'F'), clock_, 40);  w2 = simulateGates(coverNet(safe, 'ABC', 'F'), clock_, 40);
fprintf('Minimal cover %s: %d changes of F for B = C = 1\n', coverText(c.cover, 'ABC'), size(w1.v.F, 1) - 1);
fprintf('All primes    %s: %d changes of F\n', coverText(safe, 'ABC'), size(w2.v.F, 1) - 1);
fig = newFigure('Hazard', [1100 420]);  ax = axes(fig);
drawTiming(ax, {w1.v.A, w1.v.nA, w1.v.t1, w1.v.t2, w1.v.F, w2.v.F}, {'A', 'A'' (1 ns)', 'first AND', 'second AND', 'F, minimal', 'F, with BC'}, 40, 'ns');
title(ax, 'Static-1 hazard: F should stay at 1 (B = C = 1)');
exportFigure(fig, root, '02_hazard.png');

%% 4. Combinational circuits
fprintf('\n--- 4. Gate networks checked with all input combinations ---\n');
blocks = {'mux4', 4; 'demux4', 4; 'decoder3', 4; 'priority4', 4; 'comparator', 4; 'segments', 4; 'ripple', 4; 'lookahead', 4; 'addsub', 4};
for k = 1:size(blocks, 1)
    b = logicBlock(blocks{k,1}, blocks{k,2});  n = numel(b.inputs);
    fprintf('%-11s %2d inputs %2d outputs %3d gates\n', blocks{k,1}, n, numel(b.outputs), numel(b.net));
end
fprintf('The comparison with the truth tables is part of the tests.\n');
sizes = 4:4:24;  delay = zeros(2, numel(sizes));  gates = delay;  kinds = {'ripple', 'lookahead'};
for k = 1:numel(sizes)
    n = sizes(k);
    for m = 1:2
        b = logicBlock(kinds{m}, n);  stim = [compose('A%d', (0:n-1).'), repmat({0}, n, 1), repmat({1}, n, 1); ...
            compose('B%d', (0:n-1).'), repmat({0}, n, 1), repmat({0}, n, 1); {'C0', [0 10], [0 1]}];
        w = simulateGates(b.net, stim, 500);
        last = max(cellfun(@(s) w.v.(s)(end, 1), b.outputs));  delay(m,k) = last - 10;  gates(m,k) = numel(b.net);
    end
    fprintf('%2d-bit adder: ripple %3d ns (%3d gates), 4-bit look-ahead groups %3d ns (%3d gates)\n', n, [delay(:,k) gates(:,k)].');
end
fig = newFigure('Adders', [1200 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  b = logicBlock('ripple', 4);
w = simulateGates(b.net, [compose('A%d', (0:3).'), repmat({0}, 4, 1), repmat({1}, 4, 1); compose('B%d', (0:3).'), repmat({0}, 4, 1), repmat({0}, 4, 1); {'C0', [0 5], [0 1]}], 35);
drawTiming(ax, {w.v.C0, w.v.C1, w.v.C2, w.v.C3, w.v.C4, w.v.S3}, {'C0', 'C1', 'C2', 'C3', 'C4', 'S3'}, 35, 'ns');  title(ax, '1111 + 0000: the carry ripples');
nexttile;  plot(sizes, delay(1,:), 'o-', 'Color', hue(2,:), 'DisplayName', 'ripple carry');  plot(sizes, delay(2,:), 'o-', 'Color', hue(1,:), 'DisplayName', '4-bit look-ahead groups');
xticks(sizes);  xlabel('Word length (bits)');  ylabel('Longest carry delay (ns)');  title('Adder delay from event simulation');  legend('Location', 'northwest');
exportFigure(fig, root, '03_adders.png');
b = logicBlock('segments');  Y = evaluateNet(b.net, b.inputs, toBits(0:15, 4), b.outputs);
fig = newFigure('Seven segments', [1200 260]);  ax = axes(fig);  hold(ax, 'on');  axis(ax, 'equal', 'off');
line_ = [0 2 1 2; 1 2 1 1; 1 1 1 0; 0 0 1 0; 0 0 0 1; 0 1 0 2; 0 1 1 1];
for d = 0:15
    for k = 1:7
        colour = 0.9*[1 1 1];  if Y(d+1,k), colour = hue(1 + (d > 9),:); end
        plot(ax, 1.8*d + line_(k,[1 3]), line_(k,[2 4]), 'Color', colour, 'LineWidth', 5);
    end
    text(ax, 1.8*d + 0.5, -0.5, sprintf('%d', d), 'HorizontalAlignment', 'center');
end
title(ax, 'Minimised BCD to seven-segment decoder; codes 10-15 are don''t-cares and show no digit');
exportFigure(fig, root, '04_seven_segments.png');

%% 5. Flip-flops and counters at gate level
fprintf('\n--- 5. Edge-triggered flip-flop from six NAND gates ---\n');
b = logicBlock('dff');  edges_ = 0:20:200;  ck = mod(0:10, 2);
stim = {'CK', edges_, ck; 'D', [0 13 26 34 55 90 94 131], [0 1 0 1 0 1 0 1]};
w = simulateGates(b.net, stim, 200);
rise = edges_(ck == 1);  want = sampleWave([stim{2,2}; stim{2,3}].', rise);  got = sampleWave(w.v.Q, rise + 8);
fprintf('Q after 5 rising edges: %s, D at the edges: %s\n', num2str(got), num2str(want));
low = min(edgeDelay(w.v.Q, rise));  high = max(edgeDelay(w.v.Q, rise));
fprintf('Clock-to-output delay %d to %d ns (gates: 2 ns)\n', low, high);
fig = newFigure('Flip-flop and counters', [1200 820]);
tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  drawTiming(ax, {w.v.CK, w.v.D, w.v.Q}, {'CK', 'D', 'Q'}, 200, 'ns');  title(ax, 'D flip-flop: only the rising edge counts');
for kind = {'ripple', 'synchronous'}
    b = counterNet(kind{1});  t = 0:20:360;
    w = simulateGates(b.net, {'CK', t, mod(0:numel(t)-1, 2)}, 360, b.initial);
    y = w.v.Y;  up = y(y(:,2) == 1, 1);  down = y(y(:,2) == 0 & y(:,1) > 0, 1);  width = down(1:numel(up)) - up;
    false_ = width(width < 20);
    change = sort([w.v.Q_0(2:end,1); w.v.Q_1(2:end,1); w.v.Q_2(2:end,1)]);  settle = max(mod(change - 20, 40));
    states = 4*sampleWave(w.v.Q_2, t(2:2:end) + 18) + 2*sampleWave(w.v.Q_1, t(2:2:end) + 18) + sampleWave(w.v.Q_0, t(2:2:end) + 18);
    fprintf('%-12s counter: %s; settles within %.1f ns; decoder "count = 4": %d false pulse(s), longest %.1f ns\n', kind{1}, num2str(states), settle, numel(false_), max([false_; 0]));
    ax = nexttile;  drawTiming(ax, {w.v.CK, w.v.Q_0, w.v.Q_1, w.v.Q_2, w.v.Y}, {'CK', 'Q0', 'Q1', 'Q2', 'count = 4'}, 360, 'ns');
    title(ax, sprintf('Three-bit %s counter: decoder with %d false pulse(s)', kind{1}, numel(false_)));
end
exportFigure(fig, root, '05_flipflop_counters.png');

%% 6. Synchronous design
fprintf('\n--- 6. Decade counter with three flip-flop types ---\n');
next = mod((0:9).' + 1, 10);
for type = {'D', 'T', 'JK'}
    d = designSequential(next, 4, type{1});  s = (0:15).';  for k = 1:3, s = stepSequential(d, s, []); end
    fprintf('%-2s flip-flops: %2d literals in %2d terms, unused states reach the cycle: %s\n', type{1}, d.literals, d.terms, yesNo(all(s < 10)));
end
names = 'ABCD';
for k = 1:4, fprintf('   J%s = %-14s K%s = %s\n', names(k), coverText(d.cover{k,1}, names), names(k), coverText(d.cover{k,2}, names)); end
detector = [0 1; 2 1; 0 3; 2 4; 2 1];                        % Moore detector of 1011, state 4 = found
dd = designSequential(detector, 3, 'D');
bits = [1 0 1 1 0 1 1 1 0 1 0 1 1 0];  s = 0;  found = zeros(size(bits));
for k = 1:numel(bits), s = stepSequential(dd, s, bits(k));  found(k) = s == 4; end
fprintf('Sequence 1011 in %s: found at %s\n', char('0' + bits), num2str(find(found)));

%% 7. Registers
fprintf('\n--- 7. Shift registers ---\n');
modes = {'ring', [1 0 0 0], []; 'johnson', [0 0 0 0], []; 'lfsr', [0 0 0 1], [4 3]};
fig = newFigure('Registers', [1200 360]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:3
    q = modes{k,2};  H = q;
    for j = 1:16, q = shiftRegister(q, modes{k,1}, modes{k,3});  H(end+1,:) = q; end %#ok<SAGROW>
    period = find(all(H(2:end,:) == H(1,:), 2), 1);  fprintf('%-8s period %d\n', modes{k,1}, period);
    ax = nexttile;  imagesc(ax, 0:16, 1:4, H.', [0 1]);  colormap(ax, [0.93 0.93 0.93; hue(1,:)]);  axis(ax, 'tight');  ax.YDir = 'reverse';
    yticks(ax, 1:4);  xlabel(ax, 'Clock');  ylabel(ax, 'Flip-flop');  title(ax, sprintf('%s, period %d', modes{k,1}, period));
end
exportFigure(fig, root, '06_registers.png');

%% 8. Traffic light controller
fprintf('\n--- 8. Traffic light controller ---\n');
c = trafficData();  d = designSequential(c.next, 3, 'D');
for k = 1:3, fprintf('D%d = %s\n', 3 - k, coverText(d.cover{k,1}, 'XYZDMCP')); end
fprintf('(state bits X Y Z, D minimum time over, M maximum time over, C car waiting, P pedestrian)\n');
[s, x] = ndgrid(0:7, 0:15);
fprintf('Equations against the state table: %s for all 128 combinations\n', equal(isequal(stepSequential(d, s(:), x(:)), c.next(:))));
go = [c.output(:,2) | c.output(:,3), c.output(:,5) | c.output(:,6), c.output(:,7)];
fprintf('States in which two streams may move: %d of 8\n', nnz(sum(go, 2) > 1));
fprintf('Longest possible wait: car on the side road %d s, pedestrian %d s\n', trafficWorstCase(3), trafficWorstCase(6));
stream = RandStream('mt19937ar', 'Seed', 7);  T = 7200;
cars = cumsum(-12*log(rand(stream, 1, 800)));  asks = cumsum(-60*log(rand(stream, 1, 300)));
r = simulateTraffic(d, cars, asks, T);
share = arrayfun(@(k) mean(r.state == k), 0:7);
fprintf('2 h simulation, one car per 12 s, one request per 60 s:\n');
fprintf('  side road: %d cars, mean wait %.1f s, longest %.1f s; pedestrians: %d, mean %.1f s, longest %.1f s\n', ...
    numel(r.wait), mean(r.wait), max(r.wait), numel(r.pedestrian), mean(r.pedestrian), max(r.pedestrian));
fprintf('  main road green %.1f %%, side road green %.1f %%, walk %.1f %% of the time\n', 100*share([1 4 7]));
fig = newFigure('Traffic light', [1200 820]);
tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(1);  G = digraph([1 2 3 3 3 4 5 6 7 8 8], [2 3 4 7 1 5 6 1 8 4 1]);
label = {'C or P', '', 'C, no P', 'P', 'none', 'no C or max.', '', '', '', 'C', 'no C'};
place = [0 1 2 5 6 7 3 4];  angle = pi/2 - place*pi/4;
H = plot(ax, G, 'XData', cos(angle), 'YData', sin(angle), 'NodeLabel', {}, 'MarkerSize', 13, 'ArrowSize', 11, 'LineWidth', 1.3, 'EdgeColor', grey, 'NodeColor', hue(1,:));
[~, order] = sortrows([1 2 3 3 3 4 5 6 7 8 8; 2 3 4 7 1 5 6 1 8 4 1].');  labeledge(H, 1:11, label(order));
for k = 1:8, text(ax, 1.42*cos(angle(k)), 1.22*sin(angle(k)), sprintf('%s\n%s', dec2bin(k-1, 3), c.name{k}), 'HorizontalAlignment', 'center', 'FontSize', 9); end
axis(ax, 'off');  xlim(ax, [-1.9 1.9]);  ylim(ax, [-1.45 1.5]);  title(ax, 'State diagram (every change also needs the minimum time)');
ax = nexttile(2);  histogram(ax, r.wait, 0:4:60, 'FaceColor', hue(1,:), 'DisplayName', 'cars, side road');  histogram(ax, r.pedestrian, 0:4:60, 'FaceColor', hue(2,:), 'DisplayName', 'pedestrians');
xlabel(ax, 'Waiting time (s)');  ylabel(ax, 'Number');  title(ax, 'Waiting times in 2 h');  legend(ax, 'Location', 'northeast');
ax = nexttile(3, [1 2]);  t = 0:179;  o = c.output(r.state(1:180) + 1, :);  lane = {'main road', 'side road', 'pedestrians'};
colours = {[0.85 0.2 0.2], [0.95 0.75 0.1], [0.1 0.65 0.3]};
for m = 1:3
    if m < 3, v = o(:, 3*m-2:3*m)*[1; 2; 3]; else, v = 1 + 2*o(:,7); end
    from = [1; find(diff(v)) + 1; 181];
    for k = 1:numel(from)-1
        rectangle(ax, 'Position', [t(from(k)), 3 - m, from(k+1) - from(k), 0.7], 'FaceColor', colours{v(from(k))}, 'EdgeColor', 'none');
    end
end
plot(ax, cars(cars < 180), 1.85*ones(1, nnz(cars < 180)), 'kv', 'MarkerSize', 4, 'MarkerFaceColor', 'k', 'DisplayName', 'arrival');
plot(ax, asks(asks < 180), 0.85*ones(1, nnz(asks < 180)), 'kv', 'MarkerSize', 4, 'MarkerFaceColor', 'k');
yticks(ax, (0:2) + 0.35);  yticklabels(ax, fliplr(lane));  ylim(ax, [-0.1 2.9]);  xlim(ax, [0 180]);  ax.YGrid = 'off';
xlabel(ax, 'Time (s)');  title(ax, 'First three minutes; triangles mark arriving cars and button presses');
exportFigure(fig, root, '07_traffic_light.png');
clear logCleaner

function s = equal(ok), if ok, s = 'equal'; else, s = 'DIFFERENT'; end, end
function s = yesNo(ok), if ok, s = 'yes'; else, s = 'NO'; end, end
function d = edgeDelay(wave, rise)
d = arrayfun(@(t) t - max(rise(rise <= t)), wave(2:end, 1));
end
