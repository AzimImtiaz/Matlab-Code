function [a, b] = excitation(type, q, next)
%EXCITATION  Inputs that change a flip-flop from Q to NEXT; NaN = don't care.
switch lower(type)
    case 'd',  a = next;  b = [];
    case 't',  a = double(q ~= next);  b = [];
    case 'jk', a = next;  a(q == 1) = NaN;  b = 1 - next;  b(q == 0) = NaN;
    case 'sr', a = next;  a(q == 1 & next == 1) = NaN;  b = 1 - next;  b(q == 0 & next == 0) = NaN;
    otherwise, error('excitation:type', 'Unknown flip-flop "%s".', type);
end
end
