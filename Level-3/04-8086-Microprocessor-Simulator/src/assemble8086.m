function p = assemble8086(source)
%ASSEMBLE8086  Assembler for the instruction subset of this project.
%   P = ASSEMBLE8086(SOURCE) takes a file name (*.asm) or program text and
%   returns the machine code as bytes. Syntax follows FASM: "org 100h",
%   "label:", "name db 1, 2, 'text'", "mov ax, [bx+si+5]", "byte [si]".
%   P.origin  start offset      P.bytes    machine code
%   P.symbols labels            P.listing  address, bytes and source per line
%   The passes are repeated until no label moves, because the length of a
%   jump depends on the distance and the distance on the lengths.
arguments
    source (1,:) char
end
if endsWith(source, '.asm', 'IgnoreCase', true), source = fileread(source); end
lines = regexp(source, '\r?\n', 'split');
symbols = containers.Map('KeyType', 'char', 'ValueType', 'double');
for pass = 1:30
    old = symbols.values;
    [bytes, listing, origin, unknown] = onePass(lines, symbols);
    if pass > 1 && isequal(old, symbols.values)
        if ~isempty(unknown), fail(unknown{1}, 'undefined symbol "%s"', unknown{2}); end
        p = struct('origin', origin, 'bytes', bytes, 'symbols', symbols, 'listing', listing);
        return
    end
end
error('assemble8086:unstable', 'The label addresses do not settle.');
end

function [bytes, listing, origin, unknown] = onePass(lines, symbols)
bytes = [];  origin = 0;  at = 0;  unknown = {};
listing = struct('address', {}, 'bytes', {}, 'text', {});
for n = 1:numel(lines)
    text = strtrim(regexprep(lines{n}, ';(?=([^'']*''[^'']*'')*[^'']*$).*$', ''));
    if isempty(text), continue, end
    c = struct('line', n, 'at', at, 'symbols', symbols);
    code = [];
    label = regexp(text, '^([A-Za-z_]\w*)\s*:\s*(.*)$', 'tokens', 'once');
    if ~isempty(label), symbols(lower(label{1})) = at;  text = label{2}; end
    data = regexp(text, '^((?:[A-Za-z_]\w*\s+)?)(db|dw)\s+(.*)$', 'tokens', 'once', 'ignorecase');
    org = regexp(text, '^org\s+(.*)$', 'tokens', 'once', 'ignorecase');
    if ~isempty(org)
        origin = expression(org{1}, c);  at = origin;
    elseif ~isempty(data)
        if ~isempty(data{1}), symbols(lower(strtrim(data{1}))) = at; end
        code = dataBytes(lower(data{2}), data{3}, c);
    elseif ~isempty(text)
        [code, missing] = instruction(text, c);
        if ~isempty(missing) && isempty(unknown), unknown = {n, missing}; end
    end
    if ~isempty(code) || ~isempty(label)
        listing(end+1) = struct('address', at, 'bytes', code, 'text', strtrim(lines{n})); %#ok<AGROW>
    end
    bytes = [bytes code]; %#ok<AGROW>
    at = at + numel(code);
end
end

function code = dataBytes(kind, text, c)
code = [];
for item = splitOperands(text)
    s = item{1};
    if s(1) == '''' && numel(s) > 3 && strcmp(kind, 'db')
        code = [code double(s(2:end-1))]; %#ok<AGROW>
    else
        v = expression(s, c);
        if strcmp(kind, 'db'), code = [code low8(v, c)]; else, code = [code word(v)]; end %#ok<AGROW>
    end
end
end

function [code, missing] = instruction(text, c)
% Encode one instruction. MISSING names a symbol that is not known yet.
missing = '';  prefix = [];
part = regexp(text, '^(\S+)\s*(.*)$', 'tokens', 'once');
m = lower(part{1});
if any(strcmp(m, {'rep', 'repe', 'repz', 'repne', 'repnz'}))
    prefix = 243 - startsWith(m, 'repn');
    part = regexp(part{2}, '^(\S+)\s*(.*)$', 'tokens', 'once');  m = lower(part{1});
end
simple = struct('nop', 144, 'hlt', 244, 'cbw', 152, 'cwd', 153, 'pushf', 156, 'popf', 157, ...
    'sahf', 158, 'lahf', 159, 'daa', 39, 'das', 47, 'aaa', 55, 'aas', 63, 'aam', [212 10], ...
    'aad', [213 10], 'xlatb', 215, 'clc', 248, 'stc', 249, 'cli', 250, 'sti', 251, 'cld', 252, ...
    'std', 253, 'cmc', 245, 'into', 206, 'iret', 207, 'movsb', 164, 'movsw', 165, 'cmpsb', 166, ...
    'cmpsw', 167, 'stosb', 170, 'stosw', 171, 'lodsb', 172, 'lodsw', 173, 'scasb', 174, 'scasw', 175);
if isfield(simple, m)
    if ~isempty(part{2}), fail(c.line, '"%s" takes no operand', m); end
    code = [prefix simple.(m)];  return
end
if ~isempty(prefix), fail(c.line, 'rep needs a string instruction, not "%s"', m); end
o = cellfun(@(s) operand(s, c), splitOperands(part{2}), 'UniformOutput', false);
for k = 1:numel(o)
    if ~isempty(o{k}.missing), missing = o{k}.missing; end
end
o = [o{:}];
kinds = '';
if ~isempty(o), kinds = strjoin({o.kind}, ','); end
w = operandWidth(o, m, c);
switch m
    case {'add', 'or', 'adc', 'sbb', 'and', 'sub', 'xor', 'cmp'}
        i = find(strcmp(m, {'add', 'or', 'adc', 'sbb', 'and', 'sub', 'xor', 'cmp'})) - 1;
        need(numel(o) == 2, c);
        if strcmp(o(2).kind, 'imm')
            short = o(2).value >= -128 && o(2).value <= 127;
            if w == 1 && isAcc(o(1)), code = [4 + 8*i, low8(o(2).value, c)];
            elseif w == 1, code = [128, modrm(i, o(1)), low8(o(2).value, c)];
            elseif short, code = [131, modrm(i, o(1)), low8(o(2).value, c)];
            elseif isAcc(o(1)), code = [5 + 8*i, word(o(2).value)];
            else, code = [129, modrm(i, o(1)), word(o(2).value)]; end
        else, code = twoOperands(8*i, w, o, kinds, c); end
    case 'mov'
        need(numel(o) == 2, c);
        if strcmp(o(2).kind, 'imm') && strcmp(o(1).kind, 'reg')
            if w == 1, code = [176 + o(1).index, low8(o(2).value, c)];
            else, code = [184 + o(1).index, word(o(2).value)]; end
        elseif strcmp(o(2).kind, 'imm')
            need(strcmp(o(1).kind, 'mem'), c);
            code = [198 + (w == 2), modrm(0, o(1))];
            if w == 1, code = [code low8(o(2).value, c)]; else, code = [code word(o(2).value)]; end
        elseif strcmp(o(1).kind, 'seg'), need(o(1).index ~= 1, c);  code = [142, modrm(o(1).index, o(2))];
        elseif strcmp(o(2).kind, 'seg'), code = [140, modrm(o(2).index, o(1))];
        elseif isAcc(o(1)) && isDirect(o(2)), code = [160 + (w == 2), word(o(2).disp)];
        elseif isAcc(o(2)) && isDirect(o(1)), code = [162 + (w == 2), word(o(1).disp)];
        else, code = twoOperands(136, w, o, kinds, c); end
    case 'test'
        need(numel(o) == 2, c);
        if strcmp(o(2).kind, 'imm')
            if isAcc(o(1)), code = 168 + (w == 2); else, code = [246 + (w == 2), modrm(0, o(1))]; end
            if w == 1, code = [code low8(o(2).value, c)]; else, code = [code word(o(2).value)]; end
        else
            if strcmp(o(2).kind, 'mem'), o = o([2 1]); end
            need(strcmp(o(2).kind, 'reg'), c);  code = [132 + (w == 2), modrm(o(2).index, o(1))];
        end
    case 'xchg'
        need(numel(o) == 2, c);
        if strcmp(kinds, 'reg,reg') && w == 2 && any([o.index] == 0), code = 144 + max([o.index]);
        else
            if strcmp(o(1).kind, 'mem'), o = o([2 1]); end
            need(strcmp(o(1).kind, 'reg'), c);  code = [134 + (w == 2), modrm(o(1).index, o(2))];
        end
    case 'lea'
        need(strcmp(kinds, 'reg,mem') && o(1).width == 2, c);  code = [141, modrm(o(1).index, o(2))];
    case {'push', 'pop'}
        need(numel(o) == 1 && ~strcmp(kinds, 'imm') && w == 2, c);  pop = strcmp(m, 'pop');
        switch o.kind
            case 'reg', code = 80 + 8*pop + o.index;
            case 'seg', need(~(pop && o.index == 1), c);  code = 6 + pop + 8*o.index;
            case 'mem', if pop, code = [143, modrm(0, o)]; else, code = [255, modrm(6, o)]; end
        end
    case {'inc', 'dec'}
        d = strcmp(m, 'dec');  need(numel(o) == 1 && ~strcmp(kinds, 'imm'), c);
        if strcmp(o.kind, 'reg') && w == 2, code = 64 + 8*d + o.index;
        else, code = [254 + (w == 2), modrm(double(d), o)]; end
    case {'not', 'neg', 'mul', 'imul', 'div', 'idiv'}
        i = 1 + find(strcmp(m, {'not', 'neg', 'mul', 'imul', 'div', 'idiv'}));
        need(numel(o) == 1 && ~strcmp(kinds, 'imm'), c);  code = [246 + (w == 2), modrm(i, o)];
    case {'rol', 'ror', 'rcl', 'rcr', 'shl', 'sal', 'shr', 'sar'}
        i = struct('rol', 0, 'ror', 1, 'rcl', 2, 'rcr', 3, 'shl', 4, 'sal', 4, 'shr', 5, 'sar', 7).(m);
        need(numel(o) == 2, c);
        byCl = strcmp(o(2).kind, 'reg') && o(2).width == 1 && o(2).index == 1;
        if ~byCl && ~(strcmp(o(2).kind, 'imm') && o(2).value == 1)
            fail(c.line, 'the 8086 shifts only by 1 or by CL%s', '');
        end
        code = [208 + (w == 2) + 2*byCl, modrm(i, o(1))];
    case 'in'
        need(numel(o) == 2 && isAcc(o(1)), c);  code = portCode(228, o(1).width, o(2), c);
    case 'out'
        need(numel(o) == 2 && isAcc(o(2)), c);  code = portCode(230, o(2).width, o(1), c);
    case 'int'
        need(strcmp(kinds, 'imm'), c);  code = [205 low8(o.value, c)];
    case 'ret'
        if isempty(o), code = 195; else, code = [194 word(o.value)]; end
    case 'call'
        if strcmp(kinds, 'imm'), code = [232 word(o.value - (c.at + 3))];
        else, need(numel(o) == 1 && w == 2, c);  code = [255, modrm(2, o)]; end
    case 'jmp'
        need(numel(o) == 1, c);
        if strcmp(kinds, 'imm')
            d = o.value - (c.at + 2);
            if d >= -128 && d <= 127, code = [235 mod(d, 256)]; else, code = [233 word(d - 1)]; end
        else, code = [255, modrm(4, o)]; end
    otherwise
        code = shortJump(m, o, kinds, c);
end
if ~isempty(o)
    s = [o(strcmp({o.kind}, 'mem')).override];
    if ~isempty(s), code = [38 + 8*s(1), code]; end
end
end

function code = shortJump(m, o, kinds, c)
names = {'jo', 'jno', 'jb jc jnae', 'jae jnc jnb', 'je jz', 'jne jnz', 'jbe jna', 'ja jnbe', 'js', ...
    'jns', 'jp jpe', 'jnp jpo', 'jl jnge', 'jge jnl', 'jle jng', 'jg jnle'};
i = find(cellfun(@(s) any(strcmp(m, strsplit(s))), names));
if ~isempty(i), op = 111 + i;
else
    i = find(strcmp(m, {'loopne', 'loope', 'loop', 'jcxz'}));
    if isempty(i), fail(c.line, 'instruction "%s" is not in the implemented subset', m); end
    op = 223 + i;
end
need(strcmp(kinds, 'imm'), c);
d = o.value - (c.at + 2);
if d < -128 || d > 127, fail(c.line, 'conditional jump out of range (%s bytes)', num2str(d)); end
code = [op mod(d, 256)];
end

function code = twoOperands(base, w, o, kinds, c)       % r/m,reg or reg,mem
if endsWith(kinds, 'reg'), code = [base + (w == 2), modrm(o(2).index, o(1))];
else, need(strcmp(kinds, 'reg,mem'), c);  code = [base + 2 + (w == 2), modrm(o(1).index, o(2))]; end
end

function code = portCode(base, w, port, c)
if strcmp(port.kind, 'imm'), code = [base + (w == 2), low8(port.value, c)];
else, need(strcmp(port.kind, 'reg') && port.width == 2 && port.index == 2, c);  code = base + 8 + (w == 2); end
end

function b = modrm(reg, o)
if strcmp(o.kind, 'reg'), b = 192 + 8*reg + o.index;  return, end
if ~strcmp(o.kind, 'mem'), error('assemble8086:operand', 'A register or memory operand is required.'); end
if isDirect(o), b = [6 + 8*reg, word(o.disp)];
elseif o.disp == 0 && o.index ~= 6, b = 8*reg + o.index;
elseif o.disp >= -128 && o.disp <= 127, b = [64 + 8*reg + o.index, mod(o.disp, 256)];
else, b = [128 + 8*reg + o.index, word(o.disp)]; end
end

function o = operand(s, c)
o = struct('kind', '', 'index', NaN, 'width', NaN, 'value', NaN, 'disp', 0, 'override', [], 'missing', '');
size_ = regexp(s, '^(byte|word)\s*(?=\[)', 'match', 'once', 'ignorecase');
if ~isempty(size_), o.width = 1 + strcmpi(strtrim(size_), 'word');  s = strtrim(s(numel(size_)+1:end)); end
r8 = {'al', 'cl', 'dl', 'bl', 'ah', 'ch', 'dh', 'bh'};
r16 = {'ax', 'cx', 'dx', 'bx', 'sp', 'bp', 'si', 'di'};
sr = {'es', 'cs', 'ss', 'ds'};
low = lower(s);
if any(strcmp(low, r8)), o.kind = 'reg';  o.width = 1;  o.index = find(strcmp(low, r8)) - 1;
elseif any(strcmp(low, r16)), o.kind = 'reg';  o.width = 2;  o.index = find(strcmp(low, r16)) - 1;
elseif any(strcmp(low, sr)), o.kind = 'seg';  o.width = 2;  o.index = find(strcmp(low, sr)) - 1;
elseif s(1) == '['
    if s(end) ~= ']', fail(c.line, 'missing "]" in "%s"', s); end
    inner = lower(strtrim(s(2:end-1)));
    seg = regexp(inner, '^(es|cs|ss|ds)\s*:', 'tokens', 'once');
    if ~isempty(seg), o.override = find(strcmp(seg{1}, sr)) - 1;  inner = regexprep(inner, '^..\s*:', ''); end
    base = '';
    for r = {'bx', 'bp', 'si', 'di'}
        cut = regexprep(inner, ['(^|\+)\s*' r{1} '\s*(?=$|[+-])'], '$1 0');
        if ~strcmp(cut, inner), base = [base r{1}]; inner = cut; end %#ok<AGROW>
    end
    o.kind = 'mem';
    o.index = find(strcmp(base, {'bxsi', 'bxdi', 'bpsi', 'bpdi', 'si', 'di', 'bp', 'bx'})) - 1;
    if isempty(base), o.index = -1;
    elseif isempty(o.index), fail(c.line, 'invalid addressing mode "%s"', s); end
    [o.disp, o.missing] = expression(inner, c);
    if any(strcmp(base, {'bx', 'bp', 'si', 'di'})) || numel(base) == 4, o.disp = signed16(o.disp); end
else
    o.kind = 'imm';  [o.value, o.missing] = expression(regexprep(s, '^(short|near)\s+', '', 'ignorecase'), c);
end
end

function [v, missing] = expression(s, c)
% Sums and products of numbers, characters, labels and $ (current address).
v = 0;  missing = '';
chars = regexp(s, '''.''', 'match');
for q = chars, s = strrep(s, q{1}, sprintf('%d', double(q{1}(2)))); end
[terms, signs] = regexp(strtrim(s), '[+-]', 'split', 'match');
if isempty(strtrim(terms{1})), terms(1) = [];  else, signs = [{'+'} signs]; end
for k = 1:numel(terms)
    f = 1;
    for factor = strsplit(terms{k}, '*')
        a = lower(strtrim(factor{1}));
        if ~isempty(regexp(a, '^\d+d?$', 'once')), x = sscanf(a, '%d');
        elseif ~isempty(regexp(a, '^\d[\da-f]*h$', 'once')), x = hex2dec(a(1:end-1));
        elseif ~isempty(regexp(a, '^0x[\da-f]+$', 'once')), x = hex2dec(a(3:end));
        elseif ~isempty(regexp(a, '^[01]+b$', 'once')), x = bin2dec(a(1:end-1));
        elseif strcmp(a, '$'), x = c.at;
        elseif isKey(c.symbols, a), x = c.symbols(a);
        elseif ~isempty(regexp(a, '^[a-z_]\w*$', 'once')), x = c.at;  missing = a;
        else, fail(c.line, 'cannot read "%s"', s); end
        f = f*x;
    end
    v = v + f*(1 - 2*strcmp(signs{k}, '-'));
end
end

function w = operandWidth(o, m, c)
w = NaN;
if isempty(o), return, end
if any(strcmp(m, {'rol', 'ror', 'rcl', 'rcr', 'shl', 'sal', 'shr', 'sar', 'in', 'out'})), o = o(1); end
known = [o(~strcmp({o.kind}, 'imm')).width];
known = unique(known(~isnan(known)));
if numel(known) > 1 && ~strcmp(m, 'lea'), fail(c.line, 'operands of "%s" differ in size', m); end
if ~isempty(known), w = known(1);
elseif any(strcmp({o.kind}, 'mem')) && ~any(strcmp(m, {'lea', 'push', 'pop', 'call', 'jmp'}))
    fail(c.line, '"%s" needs byte or word before the memory operand', m);
elseif any(strcmp({o.kind}, 'mem')), w = 2;
end
end

function list = splitOperands(s)
if isempty(strtrim(s)), list = {};  return, end
list = strtrim(regexp(s, ',(?=([^'']*''[^'']*'')*[^'']*$)', 'split'));
end

function b = low8(v, c)
if v < -128 || v > 255, fail(c.line, 'value %s does not fit into a byte', num2str(v)); end
b = mod(v, 256);
end

function b = word(v), v = mod(v, 65536);  b = [mod(v, 256) floor(v/256)]; end
function v = signed16(v), v = mod(v + 32768, 65536) - 32768; end
function y = isAcc(o), y = strcmp(o.kind, 'reg') && o.index == 0; end
function y = isDirect(o), y = strcmp(o.kind, 'mem') && o.index == -1; end
function need(ok, c), if ~ok, fail(c.line, 'invalid operands%s', ''); end, end
function fail(line, message, value)
error('assemble8086:syntax', ['Line %d: ' message '.'], line, value);
end
