classdef Cpu8086 < handle
%CPU8086  Educational simulator that executes 8086 machine code.
%   It fetches bytes from a 1 MB memory, decodes them and updates registers
%   and flags. The implemented subset is listed in the README; any other
%   opcode raises an error. The model is not cycle accurate: devices see one
%   clock tick group per instruction.
%
%   cpu = Cpu8086();  cpu.load(assemble8086('examples/factorial.asm'));
%   cpu.run();        disp(cpu.registers())
    properties
        reg = zeros(1, 8)               % AX CX DX BX SP BP SI DI
        seg = zeros(1, 4)               % ES CS SS DS
        ip = 0
        flags = 2                       % bit 1 always reads as one
        mem = zeros(1, 2^20, 'uint8')
        halted = false
        output = ''                     % text printed through INT 21h
        steps = 0
        trace = struct('address', {}, 'bytes', {}, 'text', {}, 'reg', {}, 'flags', {})
        tracing = false
        pic = []                        % interrupt controller, if connected
        clocked = {}                    % devices with a tick() method
    end
    properties (Access = private)
        device = cell(0, 2)             % {ports, object}
        fetched = []
        override = []
    end
    properties (Constant)
        bit = struct('CF', 0, 'PF', 2, 'AF', 4, 'ZF', 6, 'SF', 7, 'TF', 8, 'IF', 9, 'DF', 10, 'OF', 11)
        names8 = {'AL', 'CL', 'DL', 'BL', 'AH', 'CH', 'DH', 'BH'}
        names16 = {'AX', 'CX', 'DX', 'BX', 'SP', 'BP', 'SI', 'DI'}
        segNames = {'ES', 'CS', 'SS', 'DS'}
    end
    methods
        function load(o, program, segment)
            %LOAD  Place a program like a DOS .COM file: all segments equal.
            if nargin < 3, segment = hex2dec('0700'); end
            o.seg(:) = segment;  o.ip = program.origin;
            o.reg(5) = 65534;           % SP; the word there is 0 (INT 20h in DOS)
            a = Cpu8086.physical(segment, program.origin);
            o.mem(a + (1:numel(program.bytes))) = uint8(program.bytes);
            o.halted = false;
        end
        function connect(o, ports, object)
            %CONNECT  Map a device with methods in(k) and out(k, value) to ports.
            o.device(end+1, :) = {ports, object};
        end
        function n = run(o, limit)
            %RUN  Execute until HLT with interrupts off, program end or LIMIT.
            if nargin < 2, limit = 1e5; end
            for n = 1:limit
                o.step();
                if o.halted && ~(o.flag('IF') && ~isempty(o.pic)), return, end
            end
            error('Cpu8086:limit', 'No end after %d instructions (endless loop?).', limit);
        end
        function step(o)
            %STEP  Serve a pending interrupt, then execute one instruction.
            for k = 1:numel(o.clocked), o.clocked{k}.tick(); end
            if o.flag('IF') && ~isempty(o.pic)
                vector = o.pic.acknowledge();
                if ~isempty(vector), o.halted = false;  o.interrupt(vector); end
            end
            if o.halted, return, end
            start = [o.seg(2) o.ip];
            o.fetched = [];  o.override = [];
            text = o.execute(o.fetch());
            o.steps = o.steps + 1;
            if o.tracing
                o.trace(end+1) = struct('address', start, 'bytes', o.fetched, 'text', text, ...
                    'reg', [o.reg o.seg], 'flags', o.flags);
            end
        end
        function v = flag(o, name), v = bitget(o.flags, o.bit.(name) + 1) == 1; end
        function setFlag(o, name, v), o.flags = bitset(o.flags, o.bit.(name) + 1, double(v)); end
        function s = registers(o)
            for k = 1:8, s.(o.names16{k}) = o.reg(k); end
            for k = 1:4, s.(o.segNames{k}) = o.seg(k); end
            s.IP = o.ip;  s.FLAGS = o.flags;
        end
        function v = peek(o, segment, offset, width)
            a = Cpu8086.physical(segment, offset);
            v = double(o.mem(a + 1));
            if width == 2, v = v + 256*double(o.mem(Cpu8086.physical(segment, mod(offset + 1, 65536)) + 1)); end
        end
        function poke(o, segment, offset, width, v)
            o.mem(Cpu8086.physical(segment, offset) + 1) = uint8(mod(v, 256));
            if width == 2, o.mem(Cpu8086.physical(segment, mod(offset + 1, 65536)) + 1) = uint8(floor(v/256)); end
        end
        function interrupt(o, n)
            %INTERRUPT  Push FLAGS, CS, IP and jump through the vector table.
            o.push(o.flags);  o.push(o.seg(2));  o.push(o.ip);
            o.setFlag('IF', 0);  o.setFlag('TF', 0);
            o.ip = o.peek(0, 4*n, 2);  o.seg(2) = o.peek(0, 4*n + 2, 2);
            if o.ip == 0 && o.seg(2) == 0
                error('Cpu8086:vector', 'Interrupt %d has no handler.', n);
            end
        end
        function push(o, v), o.reg(5) = mod(o.reg(5) - 2, 65536);  o.poke(o.seg(3), o.reg(5), 2, v); end
        function v = pop(o), v = o.peek(o.seg(3), o.reg(5), 2);  o.reg(5) = mod(o.reg(5) + 2, 65536); end
    end
    methods (Static)
        function a = physical(segment, offset), a = mod(16*segment + offset, 2^20); end
    end
    methods (Access = private)
        function b = fetch(o)
            b = o.peek(o.seg(2), o.ip, 1);
            o.ip = mod(o.ip + 1, 65536);  o.fetched(end+1) = b;
        end
        function v = fetchWord(o), v = o.fetch();  v = v + 256*o.fetch(); end
        function v = immediate(o, w), if w == 2, v = o.fetchWord(); else, v = o.fetch(); end, end
        function v = getReg(o, k, w)
            if w == 2, v = o.reg(k + 1);
            elseif k < 4, v = mod(o.reg(k + 1), 256);
            else, v = floor(o.reg(k - 3)/256); end
        end
        function putReg(o, k, w, v)
            if w == 2, o.reg(k + 1) = v;
            elseif k < 4, o.reg(k + 1) = 256*floor(o.reg(k + 1)/256) + v;
            else, o.reg(k - 3) = mod(o.reg(k - 3), 256) + 256*v; end
        end
        function n = regName(o, k, w), if w == 2, n = o.names16{k + 1}; else, n = o.names8{k + 1}; end, end
        function [field, x] = modrm(o, w)
            % Decode the ModRM byte. X describes the register or memory operand.
            b = o.fetch();  mode = floor(b/64);  field = mod(floor(b/8), 8);  rm = mod(b, 8);
            x = struct('isReg', mode == 3, 'k', rm, 'w', w, 'segment', 0, 'offset', 0, 'text', '');
            if mode == 3, x.text = o.regName(rm, w);  return, end
            pairs = {'BX+SI', 'BX+DI', 'BP+SI', 'BP+DI', 'SI', 'DI', 'BP', 'BX'};
            r = o.reg;
            base = [r(4)+r(7), r(4)+r(8), r(6)+r(7), r(6)+r(8), r(7), r(8), r(6), r(4)];
            s = 4;  name = pairs{rm + 1};
            if any(rm == [2 3 6]), s = 3; end    % addresses with BP use the stack segment
            d = 0;
            if mode == 0 && rm == 6
                d = o.fetchWord();  x.offset = d;  s = 4;  name = sprintf('%04Xh', d);
            else
                if mode == 1, d = o.fetch();  d = d - 256*(d > 127); end
                if mode == 2, d = o.fetchWord();  d = d - 65536*(d > 32767); end
                x.offset = mod(base(rm + 1) + d, 65536);
                if d ~= 0, name = sprintf('%s%+d', name, d); end
            end
            tag = '';
            if ~isempty(o.override), s = o.override;  tag = [o.segNames{s} ':']; end
            x.segment = o.seg(s);
            sizes = {'BYTE', 'WORD'};
            x.text = sprintf('%s [%s%s]', sizes{w}, tag, name);
        end
        function v = get(o, x)
            if x.isReg, v = o.getReg(x.k, x.w); else, v = o.peek(x.segment, x.offset, x.w); end
        end
        function put(o, x, v)
            if x.isReg, o.putReg(x.k, x.w, v); else, o.poke(x.segment, x.offset, x.w, v); end
        end
        function r = alu(o, op, a, b, w)
            [r, value, mask] = alu8086(op, a, b, o.flags, w);
            o.flags = double(bitor(bitand(o.flags, 65535 - mask), value));
        end
        function v = port(o, number, w, v)
            % Read (without V) or write a port; two bytes use two ports.
            for k = 1:size(o.device, 1)
                i = find(o.device{k,1} == number) - 1;
                if ~isempty(i)
                    if nargin > 3, o.device{k,2}.out(i, v); else, v = o.device{k,2}.in(i); end
                    return
                end
            end
            error('Cpu8086:port', 'No device at port %04Xh (width %d).', number, w);
        end
        function text = execute(o, op)
            ops = {'add', 'or', 'adc', 'sbb', 'and', 'sub', 'xor', 'cmp'};
            w = 1 + mod(op, 2);
            if op < 64 && mod(op, 8) < 6                      % ALU block 00-3F
                name = ops{floor(op/8) + 1};
                if mod(op, 8) < 4
                    [f, x] = o.modrm(w);  toReg = mod(floor(op/2), 2) == 1;
                    y = struct('isReg', true, 'k', f, 'w', w, 'text', o.regName(f, w));
                    if toReg, [x, y] = deal(y, x); end
                    b = o.get(y);  t = y.text;
                else
                    x = struct('isReg', true, 'k', 0, 'w', w, 'text', o.regName(0, w));
                    b = o.immediate(w);  t = Cpu8086.hex(b);
                end
                r = o.alu(name, o.get(x), b, w);
                if ~strcmp(name, 'cmp'), o.put(x, r); end
                text = sprintf('%s %s, %s', upper(name), x.text, t);  return
            end
            if op >= 64 && op < 96                            % INC DEC PUSH POP register
                k = mod(op, 8);  names = {'INC', 'DEC', 'PUSH', 'POP'};
                i = floor((op - 64)/8) + 1;
                switch i
                    case 1, o.reg(k+1) = o.alu('inc', o.reg(k+1), 0, 2);
                    case 2, o.reg(k+1) = o.alu('dec', o.reg(k+1), 0, 2);
                    case 3                                    % the 8086 pushes the new SP
                        if k == 4, o.push(mod(o.reg(5) - 2, 65536)); else, o.push(o.reg(k+1)); end
                    case 4, v = o.pop();  o.reg(k+1) = v;
                end
                text = sprintf('%s %s', names{i}, o.names16{k+1});  return
            end
            if op >= 112 && op < 128, text = o.conditionalJump(op);  return, end
            if op >= 176 && op < 192                          % MOV register, immediate
                w = 1 + (op >= 184);  k = mod(op, 8);  v = o.immediate(w);  o.putReg(k, w, v);
                text = sprintf('MOV %s, %s', o.regName(k, w), Cpu8086.hex(v));  return
            end
            if op >= 145 && op < 152
                k = op - 143;  o.reg([1 k]) = o.reg([k 1]);  text = ['XCHG AX, ' o.names16{k}];  return
            end
            switch op
                case {6, 14, 22, 30}, s = (op - 6)/8 + 1;  o.push(o.seg(s));  text = ['PUSH ' o.segNames{s}];
                case {7, 23, 31},     s = (op - 7)/8 + 1;  o.seg(s) = o.pop();  text = ['POP ' o.segNames{s}];
                case {38, 46, 54, 62}
                    o.override = (op - 38)/8 + 1;  text = o.execute(o.fetch());
                case {39, 47}
                    n = 'daa';  if op == 47, n = 'das'; end
                    o.putReg(0, 1, o.alu(n, o.getReg(0, 1), 0, 1));  text = upper(n);
                case {55, 63}
                    n = 'aaa';  if op == 63, n = 'aas'; end
                    o.reg(1) = o.alu(n, o.reg(1), 0, 2);  text = upper(n);
                case {212, 213}
                    o.fetch();
                    if op == 212, o.reg(1) = o.alu('aam', o.getReg(0, 1), 0, 2);  text = 'AAM';
                    else, o.reg(1) = o.alu('aad', o.reg(1), 0, 1);  text = 'AAD'; end
                case {128, 129, 131}
                    [f, x] = o.modrm(w);
                    if op == 129, b = o.fetchWord(); else, b = o.fetch(); end
                    if op == 131, b = mod(b - 256*(b > 127), 65536); end
                    r = o.alu(ops{f+1}, o.get(x), b, w);
                    if f < 7, o.put(x, r); end
                    text = sprintf('%s %s, %s', upper(ops{f+1}), x.text, Cpu8086.hex(b));
                case {132, 133}
                    [f, x] = o.modrm(w);  o.alu('test', o.get(x), o.getReg(f, w), w);
                    text = sprintf('TEST %s, %s', x.text, o.regName(f, w));
                case {134, 135}
                    [f, x] = o.modrm(w);  v = o.get(x);  o.put(x, o.getReg(f, w));  o.putReg(f, w, v);
                    text = sprintf('XCHG %s, %s', x.text, o.regName(f, w));
                case {136, 137}
                    [f, x] = o.modrm(w);  o.put(x, o.getReg(f, w));
                    text = sprintf('MOV %s, %s', x.text, o.regName(f, w));
                case {138, 139}
                    [f, x] = o.modrm(w);  o.putReg(f, w, o.get(x));
                    text = sprintf('MOV %s, %s', o.regName(f, w), x.text);
                case 140
                    [f, x] = o.modrm(2);  o.put(x, o.seg(f+1));  text = sprintf('MOV %s, %s', x.text, o.segNames{f+1});
                case 142
                    [f, x] = o.modrm(2);  o.seg(f+1) = o.get(x);  text = sprintf('MOV %s, %s', o.segNames{f+1}, x.text);
                case 141
                    [f, x] = o.modrm(2);  o.reg(f+1) = x.offset;
                    text = sprintf('LEA %s, %s', o.names16{f+1}, extractAfter(x.text, ' '));
                case 143, [~, x] = o.modrm(2);  o.put(x, o.pop());  text = ['POP ' x.text];
                case 144, text = 'NOP';
                case 152, v = o.getReg(0, 1);  o.reg(1) = mod(v - 256*(v > 127), 65536);  text = 'CBW';
                case 153, o.reg(3) = 65535*(o.reg(1) > 32767);  text = 'CWD';
                case 156, o.push(o.flags);  text = 'PUSHF';
                case 157, o.flags = Cpu8086.validFlags(o.pop());  text = 'POPF';
                case 158, o.flags = Cpu8086.validFlags(256*floor(o.flags/256) + o.getReg(4, 1));  text = 'SAHF';
                case 159, o.putReg(4, 1, mod(o.flags, 256));  text = 'LAHF';
                case {160, 161, 162, 163}
                    a = o.fetchWord();  s = 4;  if ~isempty(o.override), s = o.override; end
                    if op < 162, o.putReg(0, w, o.peek(o.seg(s), a, w));
                        text = sprintf('MOV %s, [%04Xh]', o.regName(0, w), a);
                    else, o.poke(o.seg(s), a, w, o.getReg(0, w));
                        text = sprintf('MOV [%04Xh], %s', a, o.regName(0, w)); end
                case {164, 165, 166, 167, 170, 171, 172, 173, 174, 175}, text = o.stringOp(op, w);
                case {242, 243}, text = o.repeat(op);
                case {168, 169}
                    b = o.immediate(w);  o.alu('test', o.getReg(0, w), b, w);
                    text = sprintf('TEST %s, %s', o.regName(0, w), Cpu8086.hex(b));
                case 194, n = o.fetchWord();  o.ip = o.pop();  o.reg(5) = mod(o.reg(5) + n, 65536);
                    text = sprintf('RET %d', n);
                case 195
                    o.ip = o.pop();  text = 'RET';
                    if o.ip == 0, o.halted = true; end        % end of a .COM program
                case {198, 199}
                    [~, x] = o.modrm(w);  v = o.immediate(w);  o.put(x, v);
                    text = sprintf('MOV %s, %s', x.text, Cpu8086.hex(v));
                case 205, text = o.software(o.fetch());
                case 206, text = 'INTO';  if o.flag('OF'), o.interrupt(4); end
                case 207, o.ip = o.pop();  o.seg(2) = o.pop();  o.flags = Cpu8086.validFlags(o.pop());  text = 'IRET';
                case {208, 209, 210, 211}
                    [f, x] = o.modrm(w);  names = {'rol', 'ror', 'rcl', 'rcr', 'shl', 'shr', '', 'sar'};
                    n = 1;  t = '1';  if op > 209, n = o.getReg(1, 1);  t = 'CL'; end
                    if f == 6, o.unknown(op); end
                    o.put(x, o.alu(names{f+1}, o.get(x), n, w));
                    text = sprintf('%s %s, %s', upper(names{f+1}), x.text, t);
                case 215
                    s = 4;  if ~isempty(o.override), s = o.override; end
                    o.putReg(0, 1, o.peek(o.seg(s), mod(o.reg(4) + o.getReg(0, 1), 65536), 1));  text = 'XLATB';
                case {224, 225, 226, 227}, text = o.loop(op);
                case {228, 229}, p = o.fetch();  o.putReg(0, w, o.port(p, w));
                    text = sprintf('IN %s, %s', o.regName(0, w), Cpu8086.hex(p));
                case {236, 237}, o.putReg(0, w, o.port(o.reg(3), w));  text = sprintf('IN %s, DX', o.regName(0, w));
                case {230, 231}, p = o.fetch();  o.port(p, w, o.getReg(0, w));
                    text = sprintf('OUT %s, %s', Cpu8086.hex(p), o.regName(0, w));
                case {238, 239}, o.port(o.reg(3), w, o.getReg(0, w));  text = sprintf('OUT DX, %s', o.regName(0, w));
                case 232, d = o.fetchWord();  o.push(o.ip);  o.ip = mod(o.ip + d, 65536);
                    text = sprintf('CALL %04Xh', o.ip);
                case 233, d = o.fetchWord();  o.ip = mod(o.ip + d, 65536);  text = sprintf('JMP %04Xh', o.ip);
                case 235, o.relative(o.fetch(), true);  text = sprintf('JMP %04Xh', o.ip);
                case 244, o.halted = true;  text = 'HLT';
                case 245, o.setFlag('CF', ~o.flag('CF'));  text = 'CMC';
                case {246, 247}, text = o.unary(w);
                case {248, 249}, o.setFlag('CF', op == 249);  names = {'CLC', 'STC'};  text = names{op - 247};
                case {250, 251}, o.setFlag('IF', op == 251);  names = {'CLI', 'STI'};  text = names{op - 249};
                case {252, 253}, o.setFlag('DF', op == 253);  names = {'CLD', 'STD'};  text = names{op - 251};
                case {254, 255}, text = o.groupFF(op, w);
                otherwise, o.unknown(op);
            end
        end
        function text = conditionalJump(o, op)
            names = {'JO', 'JNO', 'JB', 'JAE', 'JE', 'JNE', 'JBE', 'JA', 'JS', 'JNS', 'JP', 'JNP', 'JL', 'JGE', 'JLE', 'JG'};
            less = o.flag('SF') ~= o.flag('OF');
            tests_ = [o.flag('OF'), o.flag('CF'), o.flag('ZF'), o.flag('CF') || o.flag('ZF'), ...
                o.flag('SF'), o.flag('PF'), less, less || o.flag('ZF')];
            k = op - 112;
            target = o.relative(o.fetch(), tests_(floor(k/2) + 1) ~= mod(k, 2));
            text = sprintf('%s %04Xh', names{k+1}, target);
        end
        function text = loop(o, op)
            names = {'LOOPNE', 'LOOPE', 'LOOP', 'JCXZ'};
            if op < 227, o.reg(2) = mod(o.reg(2) - 1, 65536); end
            again = [o.reg(2) ~= 0 && ~o.flag('ZF'), o.reg(2) ~= 0 && o.flag('ZF'), o.reg(2) ~= 0, o.reg(2) == 0];
            text = sprintf('%s %04Xh', names{op-223}, o.relative(o.fetch(), again(op - 223)));
        end
        function target = relative(o, d, take)
            target = mod(o.ip + d - 256*(d > 127), 65536);
            if take, o.ip = target; end
        end
        function text = unary(o, w)
            [f, x] = o.modrm(w);  a = o.get(x);
            names = {'TEST', '', 'NOT', 'NEG', 'MUL', 'IMUL', 'DIV', 'IDIV'};
            text = sprintf('%s %s', names{f+1}, x.text);
            M = 256^w;
            switch f
                case 0, b = o.immediate(w);  o.alu('test', a, b, w);  text = sprintf('%s, %s', text, Cpu8086.hex(b));
                case {2, 3}, o.put(x, o.alu(lower(names{f+1}), a, 0, w));
                case {4, 5}
                    r = o.alu(lower(names{f+1}), o.getReg(0, w), a, w);
                    if w == 1, o.reg(1) = r; else, o.reg([1 3]) = [mod(r, M) floor(r/M)]; end
                case {6, 7}
                    if w == 1, n = o.reg(1); else, n = o.reg(1) + M*o.reg(3); end
                    if f == 7, n = n - M^2*(n >= M^2/2);  a = a - M*(a >= M/2); end
                    q = 0;  if a ~= 0, q = fix(n/a); end
                    if a == 0 || (f == 6 && q >= M) || (f == 7 && (q > M/2 - 1 || q < -(M/2 - 1)))
                        o.interrupt(0);  return       % divide error
                    end
                    r = n - q*a;
                    if w == 1, o.reg(1) = mod(q, M) + M*mod(r, M); else, o.reg([1 3]) = mod([q r], M); end
                otherwise, o.unknown(246);
            end
        end
        function text = groupFF(o, op, w)
            [f, x] = o.modrm(w);  names = {'INC', 'DEC', 'CALL', '', 'JMP', '', 'PUSH', ''};
            text = sprintf('%s %s', names{f+1}, x.text);
            v = o.get(x);
            if f > 1 && (op == 254 || isempty(names{f+1})), o.unknown(op); end
            switch f
                case {0, 1}, o.put(x, o.alu(lower(names{f+1}), v, 0, w));
                case 2, o.push(o.ip);  o.ip = v;
                case 4, o.ip = v;
                case 6
                    if x.isReg && x.k == 4, v = mod(v - 2, 65536); end
                    o.push(v);
            end
        end
        function text = stringOp(o, op, w)
            d = w*(1 - 2*o.flag('DF'));  s = 4;  if ~isempty(o.override), s = o.override; end
            source = @() o.peek(o.seg(s), o.reg(7), w);
            dest = @() o.peek(o.seg(1), o.reg(8), w);
            useSi = false;  useDi = true;
            switch op - mod(op, 2)
                case 164, o.poke(o.seg(1), o.reg(8), w, source());  useSi = true;  n = 'MOVS';
                case 166, o.alu('cmp', source(), dest(), w);        useSi = true;  n = 'CMPS';
                case 170, o.poke(o.seg(1), o.reg(8), w, o.getReg(0, w));  n = 'STOS';
                case 172, o.putReg(0, w, source());  useSi = true;  useDi = false;  n = 'LODS';
                case 174, o.alu('cmp', o.getReg(0, w), dest(), w);  n = 'SCAS';
            end
            if useSi, o.reg(7) = mod(o.reg(7) + d, 65536); end
            if useDi, o.reg(8) = mod(o.reg(8) + d, 65536); end
            letters = 'BW';  text = [n letters(w)];
        end
        function text = repeat(o, prefix)
            op = o.fetch();  w = 1 + mod(op, 2);  text = '';
            compare = any(op == [166 167 174 175]);
            while o.reg(2) ~= 0
                o.reg(2) = o.reg(2) - 1;
                text = o.stringOp(op, w);
                if compare && o.flag('ZF') ~= (prefix == 243), break, end
            end
            names = {'REPNE ', 'REP '};  text = [names{prefix - 241} text];
        end
        function text = software(o, n)
            % INT n. The DOS services 02h, 09h and 4Ch are emulated in MATLAB
            % unless the program has installed its own handler.
            text = sprintf('INT %s', Cpu8086.hex(n));
            own = o.peek(0, 4*n, 2) ~= 0 || o.peek(0, 4*n + 2, 2) ~= 0;
            if n == 33 && ~own
                switch o.getReg(4, 1)
                    case 2, o.output(end+1) = char(o.getReg(2, 1));
                    case 9
                        k = o.reg(3);
                        while o.peek(o.seg(4), k, 1) ~= double('$')
                            o.output(end+1) = char(o.peek(o.seg(4), k, 1));  k = k + 1;
                        end
                    case 76, o.halted = true;  o.setFlag('IF', 0);
                    otherwise, error('Cpu8086:dos', 'DOS function %02Xh is not emulated.', o.getReg(4, 1));
                end
            else
                o.interrupt(n);
            end
        end
        function unknown(o, op)
            error('Cpu8086:opcode', 'Opcode %02Xh at %04X:%04X is not in the implemented subset.', ...
                op, o.seg(2), mod(o.ip - numel(o.fetched), 65536));
        end
    end
    methods (Static, Access = private)
        function s = hex(v)
            if v < 10, s = sprintf('%d', v); else, s = sprintf('%Xh', v); end
            if s(1) > '9', s = ['0' s]; end
        end
        function f = validFlags(v), f = double(bitor(bitand(v, 4053), 2)); end  % bits that exist
    end
end
