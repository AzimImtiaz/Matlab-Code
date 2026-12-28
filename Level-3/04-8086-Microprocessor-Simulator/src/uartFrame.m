function [received, bits, status] = uartFrame(data, parity, baudError)
%UARTFRAME  Asynchronous frame of one byte: start, 8 data bits, parity, stop.
%   PARITY is 'none', 'even' or 'odd'. The receiver detects the start edge and
%   samples the middle of every bit with a clock that is wrong by BAUDERROR
%   (0.02 = 2 % too slow a receiver). STATUS reports parity and framing.
arguments
    data (1,1) double {mustBeInteger, mustBeInRange(data, 0, 255)}
    parity (1,:) char {mustBeMember(parity, {'none', 'even', 'odd'})} = 'even'
    baudError (1,1) double = 0
end
d = bitget(data, 1:8);                           % least significant bit first
p = [];
if ~strcmp(parity, 'none'), p = mod(sum(d) + strcmp(parity, 'odd'), 2); end
bits = [0 d p 1];
line_ = [bits ones(1, 12)];                      % the line is idle (high) afterwards
at = ((1:numel(bits)) - 0.5)*(1 + baudError);    % sampling instants in bit times
seen = line_(min(floor(at) + 1, numel(line_)));
received = sum(seen(2:9).*2.^(0:7));
status = struct('framing', seen(end) ~= 1, 'parity', false);
if ~isempty(p), status.parity = seen(10) ~= mod(sum(seen(2:9)) + strcmp(parity, 'odd'), 2); end
end
