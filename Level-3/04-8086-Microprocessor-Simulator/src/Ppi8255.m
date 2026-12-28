classdef Ppi8255 < handle
%PPI8255  Programmable peripheral interface: mode 0 and bit set/reset of port C.
%   Ports 0, 1, 2 are A, B, C; port 3 is the control register. After reset all
%   ports are inputs. Modes 1 and 2 (handshake) are not implemented.
    properties
        latch = [0 0 0]                 % values written to A, B, C
        inputs = [255 255 255]          % levels on the pins, seen when reading inputs
        mode = hex2dec('9B')            % control word
        onWrite = []                    % called after every write to a port
    end
    methods
        function out(o, k, v)
            if k < 3
                o.latch(k + 1) = v;
            elseif v >= 128
                if bitand(v, bin2dec('01100100')) ~= 0
                    error('Ppi8255:mode', 'Only mode 0 is implemented.');
                end
                o.mode = v;  o.latch(:) = 0;    % a mode change clears the outputs
            else                                % bit set/reset: bits 3-1 select the bit
                o.latch(3) = bitset(o.latch(3), 1 + mod(floor(v/2), 8), mod(v, 2));
            end
            if ~isempty(o.onWrite), o.onWrite(o); end
        end
        function v = in(o, k)
            if k == 3, v = 255;  return, end    % control word cannot be read back
            m = o.inputMask();  v = double(bitor(bitand(o.inputs(k+1), m(k+1)), bitand(o.latch(k+1), 255 - m(k+1))));
        end
        function v = pins(o, k)                 % output pins; inputs float high
            m = o.inputMask();  v = double(bitor(bitand(o.latch(k+1), 255 - m(k+1)), m(k+1)));
        end
        function m = inputMask(o)               % 1 = input
            b = @(n) bitget(o.mode, n + 1);
            m = [255*b(4), 255*b(1), 240*b(3) + 15*b(0)];
        end
    end
end
