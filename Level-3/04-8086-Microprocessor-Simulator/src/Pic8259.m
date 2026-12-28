classdef Pic8259 < handle
%PIC8259  Interrupt controller: one chip, edge triggered, fixed priority.
%   Port 0 takes ICW1 and end-of-interrupt (20h), port 1 takes ICW2, ICW4 and
%   the mask (OCW1). IRQ0 has the highest priority.
    properties
        base = 8                        % interrupt number of IRQ0
        mask = 255                      % 1 = blocked
        request = 0                     % IRR
        service = 0                     % ISR
    end
    properties (Access = private)
        expect = []                     % initialisation words still to come
    end
    methods
        function raise(o, irq), o.request = double(bitset(o.request, irq + 1)); end
        function n = acknowledge(o)
            % Interrupt number of the most urgent request, or [] if none.
            n = [];
            open_ = bitand(o.request, 255 - o.mask);
            for k = 1:8
                if bitget(o.service, k), return, end        % equal or higher level is running
                if bitget(open_, k)
                    o.request = double(bitset(o.request, k, 0));
                    o.service = double(bitset(o.service, k));
                    n = o.base + k - 1;  return
                end
            end
        end
        function out(o, k, v)
            if k == 0 && bitand(v, 16)                      % ICW1 starts initialisation
                o.expect = [2, 4*ones(1, bitget(v, 1))];  o.mask = 0;  o.request = 0;  o.service = 0;
                if ~bitget(v, 2), error('Pic8259:cascade', 'Cascaded controllers are not implemented.'); end
            elseif k == 0 && v == 32                        % non-specific end of interrupt
                j = find(bitget(o.service, 1:8), 1);
                if ~isempty(j), o.service = double(bitset(o.service, j, 0)); end
            elseif k == 1 && ~isempty(o.expect)
                if o.expect(1) == 2, o.base = 8*floor(v/8);
                elseif bitget(v, 2), error('Pic8259:eoi', 'Automatic end of interrupt is not implemented.'); end
                o.expect(1) = [];
            elseif k == 1, o.mask = v;
            end
        end
        function v = in(o, k), if k == 1, v = o.mask; else, v = o.request; end, end
    end
end
