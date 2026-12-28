function printTrace(cpu, rows)
%PRINTTRACE  Table of executed instructions with registers and flags afterwards.
fprintf('%-10s %-14s %-24s %-4s %-4s %-4s %-4s %-4s %-4s  %s\n', 'CS:IP', 'Bytes', 'Instruction', ...
    'AX', 'BX', 'CX', 'DX', 'SI', 'SP', 'Flags set');
names = fieldnames(cpu.bit);
for t = cpu.trace(rows)
    on = names(arrayfun(@(k) bitget(t.flags, cpu.bit.(names{k}) + 1) == 1, 1:numel(names)));
    fprintf('%04X:%04X  %-14s %-24s %04X %04X %04X %04X %04X %04X  %s\n', t.address, ...
        strjoin(compose('%02X', t.bytes), ' '), t.text, t.reg([1 4 2 3 7 5]), strjoin(on, ' '));
end
end
