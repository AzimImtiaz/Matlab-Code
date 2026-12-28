function [cpu, program] = runProgram(file, tracing)
%RUNPROGRAM  Assemble a program, run it on a CPU without devices, return both.
if nargin < 2, tracing = false; end
program = assemble8086(file);
cpu = Cpu8086();
cpu.tracing = tracing;
cpu.load(program);
cpu.run();
end
