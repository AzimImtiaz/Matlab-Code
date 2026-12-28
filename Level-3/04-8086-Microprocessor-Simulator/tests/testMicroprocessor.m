function tests = testMicroprocessor
%TESTMICROPROCESSOR Level-3 Project 04: assembler, CPU and peripherals.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.examples = fullfile(root, 'examples');
t.TestData.reference = fullfile(root, 'tests', 'reference');
end

function cpu = go(t, name, varargin)
cpu = runProgram(fullfile(t.TestData.examples, [name '.asm']), varargin{:});
end

function v = words(cpu, address, n)
v = arrayfun(@(k) cpu.peek(cpu.seg(4), address + 2*k, 2), 0:n-1);
end

function [cpu, p] = snippet(text)
p = assemble8086(sprintf('org 100h\n%s\nmov ah, 4Ch\nint 21h\n', text));
cpu = Cpu8086();  cpu.load(p);  cpu.run(1e4);
end

% --- Assembler ----------------------------------------------------------------
function testMachineCodeEqualsFasm(t)
% every instruction form of the subset and all example programs, byte by byte
r = readtable(fullfile(t.TestData.reference, 'fasm_bytes.csv'), 'Delimiter', ',', 'TextType', 'char');
verifyEqual(t, height(r), 8);
for k = 1:height(r)
    folder = t.TestData.examples;
    if strcmp(r.program{k}, 'encoding_forms'), folder = t.TestData.reference; end
    p = assemble8086(fullfile(folder, [r.program{k} '.asm']));
    verifyEqual(t, sprintf('%02x', p.bytes), r.bytes{k}, r.program{k});
end
end

function testDisassemblyReassembles(t)
% the text produced by the decoder gives the same bytes when assembled again
p = assemble8086(fullfile(t.TestData.examples, 'sum_array.asm'));
cpu = Cpu8086();  cpu.tracing = true;  cpu.load(p);  cpu.run();
for s = cpu.trace
    text = strrep(strrep(s.text, 'BYTE', 'byte'), 'WORD', 'word');
    if startsWith(text, {'J', 'LOOP'}), continue, end        % relative to the address
    q = assemble8086(regexprep(text, '\[([0-9A-F]{4}h)\]', '[0$1]'));
    verifyEqual(t, q.bytes, s.bytes, text);
end
end

function testAssemblerErrors(t)
bad = {'mov al, bx', 'mov [si], 5', 'mov ax, [ax]', 'shl ax, 4', 'jmp nowhere', 'mov al, 300', ...
    'mov cs, ax', 'vaddps ax, bx', 'pop cs', 'push 5', 'mov [bx], [si]', 'rep mov ax, bx', 'mov ax, [bx+bp]'};
for k = 1:numel(bad)
    verifyError(t, @() assemble8086(bad{k}), 'assemble8086:syntax', bad{k});
end
far_ = ['je away' repmat(sprintf('\nnop'), 1, 200) sprintf('\naway: nop')];
verifyError(t, @() assemble8086(far_), 'assemble8086:syntax');
end

% --- ALU against a real x86 processor -----------------------------------------
function testAluEqualsRealProcessor(t)
r = readtable(fullfile(t.TestData.reference, 'x86_alu_reference.csv'));
verifyEqual(t, height(r), 3000);
wrong = {};
for k = 1:height(r)
    op = r.operation{k};  w = r.width(k);  a = r.a(k);  b = r.b(k);  before = r.flagsBefore(k);
    in = a;
    if any(strcmp(op, {'daa', 'das', 'aam'})), in = mod(a, 256); end
    al = mod(a, 256);
    if strcmp(op, 'aaa') && al > 249, continue, end          % the 80286 changed these cases
    if strcmp(op, 'aas') && al < 6, continue, end
    [y, value, mask] = alu8086(op, in, b, before, w);
    if any(strcmp(op, {'daa', 'das'})), y = y + a - al; end  % AH is not touched
    if any(strcmp(op, {'cmp', 'test'})), y = a; end
    shift_ = any(strcmp(op, {'shl', 'shr', 'sar', 'rol', 'ror', 'rcl', 'rcr'}));
    if shift_ && b ~= 1, mask = double(bitand(mask, 65535 - 2048)); end    % OF undefined
    if any(strcmp(op, {'shl', 'shr'})) && b > 8*w, mask = double(bitand(mask, 65534)); end
    if any(strcmp(op, {'mul', 'imul'})) || (shift_ && b > 0) || any(strcmp(op, {'and', 'or', 'xor', 'test', 'daa', 'das', 'aaa', 'aas', 'aam', 'aad'}))
        keep = 0;                                            % the rest is undefined
    else
        keep = 4053 - mask;                                  % these must not change
    end
    ok = y == r.result(k) && bitand(r.flagsAfter(k), mask) == bitand(value, mask) ...
        && bitand(r.flagsAfter(k), keep) == bitand(before, keep);
    if ~ok, wrong{end+1} = sprintf('%s/%d %X %X', op, w, a, b); end %#ok<AGROW>
end
verifyEmpty(t, wrong);
end

function testAluPhysicalMeaning(t)
% flags against exact integer arithmetic for every pair on a grid
for a = [0:17:255 127 128]
    for b = [0:15:255 127 128]
        [r, f] = alu8086('sub', a, b, 0, 1);
        s = @(x) x - 256*(x > 127);
        verifyEqual(t, bitand(f, 1) > 0, a < b);
        verifyEqual(t, bitand(f, 2048) > 0, s(a) - s(b) ~= s(r));
        less = (bitand(f, 128) > 0) ~= (bitand(f, 2048) > 0);
        verifyEqual(t, less, s(a) < s(b));
    end
end
verifyError(t, @() alu8086('fly', 1, 1, 0, 1), 'alu8086:operation');
end

% --- Programs -----------------------------------------------------------------
function testSumArray(t)
[cpu, p] = runProgram(fullfile(t.TestData.examples, 'sum_array.asm'));
x = [120 -45 300 7 -1000 255];
v = [words(cpu, p.symbols('total'), 1), words(cpu, p.symbols('largest'), 1)];
verifyEqual(t, v, [mod(sum(x), 65536), max(x)]);
end

function testFactorial(t)
[cpu, p] = runProgram(fullfile(t.TestData.examples, 'factorial.asm'));
verifyEqual(t, words(cpu, p.symbols('result'), 1), factorial(8));
verifyEqual(t, cpu.reg(5), 65534);                           % the stack is balanced
end

function testWideArithmetic(t)
[cpu, p] = runProgram(fullfile(t.TestData.examples, 'wide_arithmetic.asm'));
long = @(n) words(cpu, p.symbols(n), 2)*[1; 65536];
a = hex2dec('12345678');  b = hex2dec('00FFABCD');
verifyEqual(t, [long('sum') long('diff')], [a + b, a - b]);
verifyEqual(t, dec2hex(words(cpu, p.symbols('bcd'), 1)), '8606');
verifyEqual(t, [words(cpu, p.symbols('quot'), 1) words(cpu, p.symbols('rest'), 1)], [3333 100]);
end

function testBubbleSort(t)
[cpu, p] = runProgram(fullfile(t.TestData.examples, 'bubble_sort.asm'));
x = arrayfun(@(k) cpu.peek(cpu.seg(4), p.symbols('list') + k, 1), 0:9);
verifyEqual(t, x, sort([200 13 77 0 255 42 42 9 128 1]));
end

function testStrings(t)
[cpu, p] = runProgram(fullfile(t.TestData.examples, 'strings.asm'));
verifyEqual(t, cpu.output, 'INTEL 8086, 16 BITS');
verifyEqual(t, words(cpu, p.symbols('length1'), 1), 19);
end

% --- CPU details --------------------------------------------------------------
function testDivisionAgainstMatlab(t)
for q = [1000 7; 65535 255; 40000 200; 5 9].'
    cpu = snippet(sprintf('mov dx, 0\nmov ax, %d\nmov cx, %d\ndiv cx\nmov si, ax', q));
    verifyEqual(t, cpu.reg([7 3]), [floor(q(1)/q(2)) mod(q(1), q(2))]);
end
cpu = snippet(sprintf('mov ax, -1000\ncwd\nmov cx, 7\nidiv cx\nmov si, ax'));
verifyEqual(t, cpu.reg([7 3]), mod([fix(-1000/7) rem(-1000, 7)], 65536));   % remainder has the sign of the dividend
end

function testDivideErrorCallsInterruptZero(t)
code = ['xor ax, ax' newline 'mov es, ax' newline 'mov word [es:0], handler' newline 'mov [es:2], cs' newline ...
    'mov bl, 0' newline 'div bl' newline 'jmp stop' newline 'handler: mov si, 77' newline 'iret' newline 'stop: nop'];
cpu = snippet(code);
verifyEqual(t, cpu.reg(7), 77);
verifyError(t, @() snippet(sprintf('mov bl, 0\ndiv bl')), 'Cpu8086:vector');
end

function testSegmentation(t)
verifyEqual(t, Cpu8086.physical(hex2dec('1234'), hex2dec('0010')), hex2dec('12350'));
verifyEqual(t, Cpu8086.physical(65535, 16), 0);              % wraps at 1 MB
cpu = snippet(sprintf('mov ax, 2000h\nmov es, ax\nmov byte [es:5], 99\nmov bp, 6\nmov al, [bp]\nmov bl, [ds:bp]'));
verifyEqual(t, double(cpu.mem(hex2dec('20005') + 1)), 99);
end

function testStackAndFlagInstructions(t)
cpu = snippet(sprintf('stc\npushf\nclc\npopf\nsbb bx, bx\npush sp\npop cx'));
verifyEqual(t, cpu.reg(4), 65535);
verifyEqual(t, cpu.reg(2), 65532);                           % the 8086 pushes SP - 2
end

function testConditionalJumps(t)
% all 16 conditions against their meaning for signed and unsigned numbers
s = @(x) x - 65536*(x > 32767);
for q = [5 5; 3 9; 9 3; 65535 1; 1 65535; 32768 1].'
    a = q(1);  b = q(2);  d = mod(a - b, 65536);
    c = {'je', a == b; 'jne', a ~= b; 'jb', a < b; 'jae', a >= b; 'jbe', a <= b; 'ja', a > b; ...
        'jl', s(a) < s(b); 'jge', s(a) >= s(b); 'jle', s(a) <= s(b); 'jg', s(a) > s(b); ...
        'js', d > 32767; 'jns', d <= 32767; 'jo', s(d) ~= s(a) - s(b); 'jno', s(d) == s(a) - s(b); ...
        'jp', mod(sum(bitget(d, 1:8)), 2) == 0; 'jnp', mod(sum(bitget(d, 1:8)), 2) == 1};
    for k = 1:16
        cpu = snippet(sprintf('mov ax, %d\nmov bx, %d\nmov si, 1\ncmp ax, bx\n%s yes\nmov si, 0\nyes: nop', a, b, c{k,1}));
        verifyEqual(t, cpu.reg(7) == 1, c{k,2}, sprintf('%s %d %d', c{k,1}, a, b));
    end
end
end

function testStringDirectionAndRepeat(t)
cpu = snippet(sprintf(['std\nmov si, d+3\nmov di, d+4\nmov cx, 4\nrep movsb\ncld\nmov di, d\nmov al, 3\nmov cx, 5\n' ...
    'repne scasb\njmp e\nd db 1,2,3,4,0\ne: nop']));
verifyEqual(t, cpu.reg(2), 1);                               % 1 1 2 3 4: found at the fourth byte
end

function testUnsupportedAndEndless(t)
cpu = Cpu8086();  cpu.load(struct('origin', 256, 'bytes', [15 162]));      % CPUID of later CPUs
verifyError(t, @() cpu.run(), 'Cpu8086:opcode');
cpu.load(assemble8086('again: jmp again'));
verifyError(t, @() cpu.run(500), 'Cpu8086:limit');
cpu.load(assemble8086('in al, 5'));
verifyError(t, @() cpu.run(), 'Cpu8086:port');
end

% --- Interfacing --------------------------------------------------------------
function testAddressDecoder(t)
d = decodeAddress(hex2dec('FFFF0'));                         % reset address must be ROM
verifyEqual(t, {d.chip d.banks}, {'ROM' 'even'});
verifyEqual(t, decodeAddress(262143).chip, 'RAM');
verifyEqual(t, decodeAddress(262144).chip, 'unused');
c = [decodeAddress(100, 2) decodeAddress(101, 2) decodeAddress(101, 1)];
verifyEqual(t, [c.cycles; c.A0; c.BHE], [1 2 1; 0 1 1; 0 0 0]);
verifyError(t, @() decodeAddress(2^20), 'MATLAB:validators:mustBeInRange');
end

function testPpi(t)
p = Ppi8255();
verifyEqual(t, p.in(0), 255);                                % inputs after reset
p.out(3, bin2dec('10000010'));  p.inputs(2) = 90;  p.out(0, 165);
verifyEqual(t, [p.pins(0) p.in(1) p.in(0)], [165 90 165]);
p.out(3, 2*5 + 1);  verifyEqual(t, p.pins(2), 32);           % set bit C5
p.out(3, 2*5);      verifyEqual(t, p.pins(2), 0);
verifyError(t, @() p.out(3, bin2dec('10100000')), 'Ppi8255:mode');
end

function testKeypadProgram(t)
keys = [0 7 15 9];
[cpu, p] = keypadRun(t, keys);
found = arrayfun(@(k) cpu.peek(cpu.seg(4), p.symbols('keys') + k, 1), 0:3);
verifyEqual(t, found, keys);
[~, digit] = sevenSegment(cpu.output, 'decode');
verifyEqual(t, digit, keys);
end

function [cpu, p] = keypadRun(t, keys)
p = assemble8086(fullfile(t.TestData.examples, 'keypad_display.asm'));
cpu = Cpu8086();  cpu.load(p);
ppi = keypadDisplay(keys);  shown = [];
cpu.connect(96:99, ppi);
while ~cpu.halted
    old = ppi.latch(2);  cpu.step();
    if ppi.latch(2) ~= old, shown(end+1) = ppi.latch(2); end %#ok<AGROW>
end
cpu.output = shown;
end

function testInterruptPriority(t)
p = Pic8259();
p.out(0, 19);  p.out(1, 32);  p.out(1, 1);  p.out(1, 0);
p.raise(5);  p.raise(2);
verifyEqual(t, p.acknowledge(), 34);                         % IRQ2 before IRQ5
verifyEmpty(t, p.acknowledge());                             % IRQ5 waits
p.raise(1);  verifyEqual(t, p.acknowledge(), 33);            % higher level interrupts IRQ2
p.out(0, 32);  p.out(0, 32);  verifyEqual(t, p.acknowledge(), 37);
p.out(0, 32);  p.out(1, 255);  p.raise(0);  verifyEmpty(t, p.acknowledge());
end

function testTimerModes(t)
p = Pit8253();
p.out(3, bin2dec('00110110'));  p.out(0, 10);  p.out(0, 0);  % mode 3, count 10
p.out(3, bin2dec('01010100'));  p.out(1, 7);                 % counter 1: mode 2, count 7
p.out(3, bin2dec('10010000'));  p.out(2, 5);                 % counter 2: mode 0, count 5
y = zeros(70, 3);
for k = 1:70, p.tick();  y(k,:) = p.output; end
verifyEqual(t, sum(diff(y(:,1)) == 1), 7);                   % 70 clocks: rising edges at 10, 20, ... 70
verifyEqual(t, mean(y(1:70,1)), 0.5);
verifyEqual(t, sum(y(:,2) == 0), 10);
verifyEqual(t, find(y(:,3), 1), 5);
verifyError(t, @() p.out(3, bin2dec('00110010')), 'Pit8253:mode');
end

function testTimerInterruptProgram(t)
p = assemble8086(fullfile(t.TestData.examples, 'timer_interrupt.asm'));
cpu = Cpu8086();  cpu.load(p);
pic = Pic8259();  pit = Pit8253();  pit.pic = pic;
cpu.pic = pic;  cpu.clocked = {pit};
cpu.connect(32:33, pic);  cpu.connect(64:67, pit);
n = cpu.run(5000);
verifyEqual(t, cpu.peek(cpu.seg(4), p.symbols('ticks'), 1), 5);
verifyEqual(t, n, 530, 'AbsTol', 30);                        % 5 x 100 clocks plus set-up
verifyEqual(t, cpu.reg(5), 65534);
end

function testUart(t)
for data = 0:17:255
    for parity = {'none', 'even', 'odd'}
        [r, bits, s] = uartFrame(data, parity{1});
        verifyEqual(t, r, data);  verifyFalse(t, s.framing || s.parity);
        verifyEqual(t, numel(bits), 10 + ~strcmp(parity{1}, 'none'));
    end
end
verifyEqual(t, uartFrame(85, 'none', 0.05), 85);             % limit is 0.5/9.5 = 5.26 %
[r, ~, s] = uartFrame(85, 'none', -0.06);
verifyTrue(t, r ~= 85 || s.framing);
end

function testReproducible(t)
a = go(t, 'bubble_sort', true);  b = go(t, 'bubble_sort', true);
verifyEqual(t, a.trace, b.trace);
end
