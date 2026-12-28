function q = shiftRegister(q, mode, input)
%SHIFTREGISTER  One clock of a universal register (Q(1) is the left bit).
%   'hold', 'right', 'left' (INPUT is the serial bit), 'load' (INPUT is a word),
%   'ring', 'johnson', 'lfsr' (INPUT lists the tapped positions).
switch mode
    case 'hold'
    case 'right',   q = [input q(1:end-1)];
    case 'left',    q = [q(2:end) input];
    case 'load'
        if numel(input) ~= numel(q), error('shiftRegister:load', 'The word has the wrong length.'); end
        q = input;
    case 'ring',    q = q([end 1:end-1]);
    case 'johnson', q = [1 - q(end), q(1:end-1)];
    case 'lfsr',    q = [mod(sum(q(input)), 2), q(1:end-1)];
    otherwise, error('shiftRegister:mode', 'Unknown mode "%s".', mode);
end
end
