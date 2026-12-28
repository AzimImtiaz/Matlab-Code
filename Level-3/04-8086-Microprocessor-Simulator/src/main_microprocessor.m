%MAIN_MICROPROCESSOR Level-3 Project 04: 8086 subset simulator and interfacing.
clear; close all; clc;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'), fullfile(root, '..', '..', 'Level-1', 'common'));
logCleaner = startLog(root, 'microprocessor_results.txt');
hue = portfolioColours();  grey = 0.5*[1 1 1];
example = @(name) fullfile(root, 'examples', [name '.asm']);
fprintf('LEVEL-3 PROJECT 04: 8086 INSTRUCTION-SUBSET SIMULATOR\n');
fprintf('Educational subset, functional model: not cycle accurate.\n');

%% 1. Assemble and trace a program
fprintf('\n--- 1. sum_array.asm: listing and first executed instructions ---\n');
[cpu, p] = runProgram(example('sum_array'), true);
for L = p.listing
    fprintf('%04X  %-24s %s\n', L.address, strjoin(compose('%02X', L.bytes), ' '), L.text);
end
fprintf('\n');  printTrace(cpu, 1:12);
word_ = @(c, q, name) c.peek(c.seg(4), q.symbols(name), 2);
fprintf('%d instructions; sum = %d (expected -363), largest = %d (expected 300)\n', cpu.steps, ...
    word_(cpu, p, 'total') - 65536, word_(cpu, p, 'largest'));
r = vertcat(cpu.trace.reg);  a = vertcat(cpu.trace.address);  s16 = @(x) x - 65536*(x > 32767);
fig = newFigure('Program trace', [1100 650]);
tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');
stairs(ax, a(:,2), 'Color', hue(1,:));  plot(ax, a(:,2), '.', 'Color', hue(1,:), 'MarkerSize', 10);
ylabel(ax, 'Offset of instruction');  title(ax, 'sum\_array.asm: instruction pointer');
yticks(ax, 256:8:304);  yticklabels(ax, compose('%03Xh', 256:8:304));
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');
r = r(1:end-2,:);                                              % the last two only end the program
stairs(ax, s16(r(:,1)), 'Color', hue(1,:), 'DisplayName', 'AX (sum)');
stairs(ax, s16(r(:,4)), 'Color', hue(2,:), 'DisplayName', 'BX (largest)');
stairs(ax, 100*r(:,2), '--', 'Color', grey, 'DisplayName', '100 \times CX (loop counter)');
xlabel(ax, 'Executed instruction');  ylabel(ax, 'Signed value');  title(ax, 'Registers after each instruction');
legend(ax, 'Location', 'southwest');
exportFigure(fig, root, '01_program_trace.png');

%% 2. All example programs
fprintf('\n--- 2. Example programs ---\n');
[f, q] = runProgram(example('factorial'), true);
fprintf('factorial        8! = %d (MATLAB: %d), %d instructions, stack depth %d bytes\n', ...
    word_(f, q, 'result'), factorial(8), f.steps, 65534 - min(arrayfun(@(x) x.reg(5), f.trace)));
[c, q] = runProgram(example('wide_arithmetic'));
long = @(name) c.peek(c.seg(4), q.symbols(name), 2) + 65536*c.peek(c.seg(4), q.symbols(name) + 2, 2);
fprintf('wide_arithmetic  12345678h + 00FFABCDh = %08Xh (MATLAB: %08Xh)\n', long('sum'), hex2dec('12345678') + hex2dec('00FFABCD'));
fprintf('                 12345678h - 00FFABCDh = %08Xh (MATLAB: %08Xh)\n', long('diff'), hex2dec('12345678') - hex2dec('00FFABCD'));
fprintf('                 BCD 5839 + 2767 = %04X;  1000000/300 = %d remainder %d\n', ...
    word_(c, q, 'bcd'), word_(c, q, 'quot'), word_(c, q, 'rest'));
[c, q] = runProgram(example('strings'));
fprintf('strings          length %d, output "%s"\n', word_(c, q, 'length1'), c.output);

p = assemble8086(example('bubble_sort'));                    % record the list after every write
b = Cpu8086();  b.load(p);  where = Cpu8086.physical(b.seg(4), p.symbols('list')) + (1:10);
lists = double(b.mem(where)).';
while ~b.halted
    b.step();  now_ = double(b.mem(where)).';
    if any(now_ ~= lists(:,end)), lists(:,end+1) = now_; end %#ok<SAGROW>
end
fprintf('bubble_sort      [%s]\n              -> [%s], %d instructions\n', num2str(lists(:,1).'), num2str(lists(:,end).'), b.steps);

fig = newFigure('Stack and sort', [1100 460]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');
sp = arrayfun(@(x) x.reg(5), f.trace);
stairs(ax, 65534 - sp, 'Color', hue(1,:));
isMul = startsWith({f.trace.text}, 'MUL');
plot(ax, find(isMul), 65534 - sp(isMul), 'o', 'Color', hue(2,:), 'MarkerFaceColor', hue(2,:), 'DisplayName', 'MUL');
xlabel(ax, 'Executed instruction');  ylabel(ax, 'Stack in use (bytes)');
title(ax, 'factorial.asm: 8 nested calls');
legend(ax, {'stack depth', 'MUL on the way back'}, 'Location', 'northwest');
ax = nexttile;  imagesc(ax, lists);  colormap(ax, parula);  axis(ax, 'tight');  ax.YDir = 'reverse';  grid(ax, 'off');
h = colorbar(ax);  h.Label.String = 'Value of the byte';
xlabel(ax, 'Number of memory changes');  ylabel(ax, 'Position in the list');  title(ax, 'bubble\_sort.asm: list in memory');
exportFigure(fig, root, '02_stack_and_sort.png');

%% 3. Flags and reference checks
fprintf('\n--- 3. Checks against independent references ---\n');
v = 0:4:255;  [cf, of, less] = deal(false(numel(v)));
for i = 1:numel(v)
    for j = 1:numel(v)
        [~, y] = alu8086('add', v(i), v(j), 0, 1);
        cf(i,j) = bitand(y, 1) > 0;  of(i,j) = bitand(y, 2048) > 0;
        [~, y] = alu8086('cmp', v(i), v(j), 0, 1);
        less(i,j) = (bitand(y, 128) > 0) ~= (bitand(y, 2048) > 0);
    end
end
fig = newFigure('Flags', [1200 420]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
data = {cf, of, less};
names = {'ADD: CF = 1 (unsigned overflow)', 'ADD: OF = 1 (signed overflow)', 'CMP: SF \neq OF (JL jumps, a < b signed)'};
for k = 1:3
    ax = nexttile;  imagesc(ax, v, v, data{k});  colormap(ax, [0.93 0.93 0.93; hue(1,:)]);
    ax.YDir = 'normal';  axis(ax, 'tight', 'square');  grid(ax, 'off');  xticks(ax, 0:64:256);  yticks(ax, 0:64:256);
    xlabel(ax, 'Operand b (unsigned byte)');  ylabel(ax, 'Operand a (unsigned byte)');  title(ax, names{k});
end
exportFigure(fig, root, '03_flag_regions.png');
ref = fullfile(root, 'tests', 'reference');
list = readtable(fullfile(ref, 'fasm_bytes.csv'), 'Delimiter', ',', 'TextType', 'char');
same = 0;  total = 0;
for k = 1:height(list)
    file = example(list.program{k});
    if ~isfile(file), file = fullfile(ref, [list.program{k} '.asm']); end
    q = assemble8086(file);  total = total + numel(q.bytes);
    same = same + sum(sprintf('%02x', q.bytes) == list.bytes{k})/2;
end
fprintf('Assembler: %g of %d bytes equal to FASM 1.64 (%d programs)\n', same, total, height(list));
fprintf('ALU: %d results recorded on a real x86 CPU are compared in the tests\n', ...
    height(readtable(fullfile(ref, 'x86_alu_reference.csv'))));

%% 4. Memory interfacing
fprintf('\n--- 4. Address decoding (word accesses) ---\n');
fprintf('%-8s %-7s %-9s %-3s %-4s %-7s %s\n', 'Address', 'Chip', 'Banks', 'A0', 'BHE', 'Cycles', 'Chip address');
for x = hex2dec({'00000', '00101', '3FFFE', '40000', 'C0000', 'FFFF0'}).'
    d = decodeAddress(x, 2);
    fprintf('%05X    %-7s %-9s %d   %d    %d       %05X\n', x, d.chip, d.banks, d.A0, d.BHE, d.cycles, d.chipAddress);
end
fig = newFigure('Memory system', [1200 620]);
tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  hold(ax, 'on');  axis(ax, 'off');
blocks = {0, 256, 'RAM', hue(1,:); 256, 768, 'unused', [0.85 0.85 0.85]; 768, 1024, 'ROM', hue(2,:)};
for k = 1:3
    y = [blocks{k,1:2}];
    patch(ax, [0 1 1 0], y([1 1 2 2]), blocks{k,4}, 'FaceAlpha', 0.45);
    text(ax, 0.5, mean(y), sprintf('%s  %d KB', blocks{k,3}, diff(y)), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    text(ax, -0.05, y(1) + 12, sprintf('%05Xh', y(1)*1024), 'HorizontalAlignment', 'right');
    text(ax, -0.05, y(2) - 12, sprintf('%05Xh', y(2)*1024 - 1), 'HorizontalAlignment', 'right');
end
notes = {1, 'interrupt vectors 00000h'; 28 + 0.25, 'program 07100h'; 1023, 'reset FFFF0h'};
for k = 1:3, text(ax, 1.05, notes{k,1}, ['\leftarrow ' notes{k,2}], 'FontSize', 9); end
xlim(ax, [-0.5 1.9]);  ylim(ax, [-10 1034]);  title(ax, 'Memory map');
drawBusCycle(nexttile, 'read', 0);
drawBusCycle(nexttile, 'write', 1);
exportFigure(fig, root, '04_memory_and_bus.png');

%% 5. 8255 with keypad and seven-segment digit
fprintf('\n--- 5. Keypad and seven-segment display through the 8255 ---\n');
keys = [0 7 15 9];
p = assemble8086(example('keypad_display'));
c = Cpu8086();  c.load(p);  ppi = keypadDisplay(keys);  c.connect(96:99, ppi);
log_ = zeros(0, 3);
while ~c.halted, c.step();  log_(end+1,:) = [ppi.pins(0) ppi.in(2) ppi.latch(2)]; end %#ok<SAGROW>
[~, shown] = sevenSegment(log_(:,3).', 'decode');  changes = shown(~isnan(shown));
changes = changes([true diff(changes) ~= 0]);
fprintf('Pressed: %s   displayed: %s   instructions: %d\n', sprintf('%X ', keys), sprintf('%X ', changes), c.steps);
fig = newFigure('Keypad', [1200 620]);
ax = axes(fig);  hold(ax, 'on');  grid(ax, 'on');
for k = 1:4, stairs(ax, 0.7*bitget(log_(:,1), k) + 9 - k, 'Color', hue(1,:)); end
for k = 1:4, stairs(ax, 0.7*bitget(log_(:,2), k) + 4.8 - k, 'Color', hue(2,:)); end
yticks(ax, [0.8:3.8, 5:8] + 0.35);
yticklabels(ax, {'column 3 (PC3)', 'column 2 (PC2)', 'column 1 (PC1)', 'column 0 (PC0)', 'row 3 (PA3)', 'row 2 (PA2)', 'row 1 (PA1)', 'row 0 (PA0)'});
ylim(ax, [0.4 10.3]);  xlim(ax, [0 size(log_, 1)]);
at = find([true, diff(log_(:,3).') ~= 0]);
for k = at(~isnan(shown(at)))
    xline(ax, k, ':', 'Color', grey);  drawDigit(ax, k + 6, 9.05, log_(k,3), hue(3,:), size(log_, 1)/90);
end
xlabel(ax, 'Executed instruction');  title(ax, 'keypad\_display.asm: scanned rows, columns read back and digit shown');
exportFigure(fig, root, '05_keypad_display.png');

%% 6. Timer interrupt
fprintf('\n--- 6. 8253 timer, 8259 interrupt controller ---\n');
p = assemble8086(example('timer_interrupt'));
c = Cpu8086();  c.load(p);  pic = Pic8259();  pit = Pit8253();  pit.pic = pic;
c.pic = pic;  c.clocked = {pit};  c.connect(32:33, pic);  c.connect(64:67, pit);
h = zeros(0, 4);
while true
    c.step();
    h(end+1,:) = [pit.count(1), bitget(pic.service, 1), c.halted, c.peek(c.seg(4), p.symbols('ticks'), 1)]; %#ok<SAGROW>
    if c.halted && ~c.flag('IF'), break, end
end
starts = find(diff([0; h(:,2)]) == 1);
fprintf('Ticks counted: %d; service routine starts at clocks %s\n', h(end,4), num2str(starts.'));
fprintf('Period: %s clocks; CPU halted %.1f %% of the time\n', num2str(diff(starts).'), 100*mean(h(:,3)));
fig = newFigure('Timer interrupt', [1100 640]);
tiledlayout(fig, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');  plot(ax, h(:,1), 'Color', hue(1,:));  ylabel(ax, 'Count');
title(ax, '8253 counter 0 (mode 2, reload value 100)');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');
stairs(ax, h(:,2), 'Color', hue(2,:), 'DisplayName', 'in service (ISR bit 0)');
stairs(ax, h(:,3) - 1.5, 'Color', hue(1,:), 'DisplayName', 'CPU halted');
yticks(ax, [-1.5 -0.5 0 1]);  yticklabels(ax, {'0', '1', '0', '1'});  ylim(ax, [-1.7 1.3]);
ylabel(ax, 'Logic level');  legend(ax, 'Location', 'northeastoutside');  title(ax, 'Interrupt service and HLT');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');  stairs(ax, h(:,4), 'Color', hue(3,:));
xlabel(ax, 'Clock (one per instruction in this model)');  ylabel(ax, 'Ticks');  title(ax, 'Variable "ticks" in memory');
exportFigure(fig, root, '06_timer_interrupt.png');

%% 7. Serial communication
fprintf('\n--- 7. Asynchronous serial frame ---\n');
[~, bits] = uartFrame(double('K'), 'even');
fprintf('"K" = 4Bh, even parity: frame %s\n', sprintf('%d', bits));
e = linspace(-0.1, 0.1, 401);  bad = zeros(size(e));
for k = 1:numel(e)
    for d = 0:255
        [y, ~, s] = uartFrame(d, 'none', e(k));  bad(k) = bad(k) + (y ~= d || s.framing);
    end
end
good = e(bad == 0);
fprintf('Error-free for clock errors from %.2f %% to %.2f %% (8 data bits, no parity)\n', 100*min(good), 100*max(good));
fprintf('Theory: -%.2f %% (stop bit, 0.5/9.5) and +%.2f %% (last data bit, 0.5/8.5, line idle afterwards)\n', 50/9.5, 50/8.5);
fig = newFigure('UART', [1100 420]);
tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');
stairs(ax, -1:numel(bits)+1, [1 bits 1 1], 'Color', hue(1,:));
plot(ax, (1:numel(bits)) - 0.5, bits, 'o', 'Color', hue(2,:));
names = [{'start'}, compose('D%d', 0:7), {'par', 'stop'}];
for k = 1:11, text(ax, k - 0.5, 1.15, names{k}, 'HorizontalAlignment', 'center', 'FontSize', 9); end
ylim(ax, [-0.2 1.3]);  xlabel(ax, 'Time (bit periods)');  ylabel(ax, 'Line level');  title(ax, 'Frame of "K", sampling instants');
ax = nexttile;  hold(ax, 'on');  grid(ax, 'on');  plot(ax, 100*e, 100*bad/256, 'Color', hue(1,:));
xline(ax, 50*[-1/9.5 1/8.5], '--', 'Color', grey);
xlabel(ax, 'Clock error of the receiver (%)');  ylabel(ax, 'Wrong bytes (%)');  title(ax, 'All 256 bytes, no parity');
exportFigure(fig, root, '07_serial_frame.png');
clear logCleaner

function drawDigit(ax, x, y, pattern, colour, w)
% Seven segments: a top, b, c right, d bottom, e, f left, g middle.
q = [0 2 1 2; 1 2 1 1; 1 1 1 0; 0 0 1 0; 0 0 0 1; 0 1 0 2; 0 1 1 1];
for k = 1:7
    c = [0.88 0.88 0.88];  if bitget(pattern, k), c = colour; end
    plot(ax, x + 2*w*q(k,[1 3]), y + 0.45*q(k,[2 4]), 'Color', c, 'LineWidth', 4);
end
end
