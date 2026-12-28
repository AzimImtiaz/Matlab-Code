classdef Pit8253 < handle
%PIT8253  Three 16-bit down counters: modes 0, 2 and 3, binary counting.
%   Ports 0-2 are the counters, port 3 the control word. tick() advances all
%   counters by CLOCKS input clocks. The output of counter 0 raises IRQ0.
    properties
        count = [NaN NaN NaN]           % present value; NaN = not loaded
        reload = [0 0 0]
        mode = [0 0 0]
        output = [0 0 0]                % level of the OUT pins
        clocks = 1                      % input clocks per tick
        pic = []
    end
    properties (Access = private)
        access = [3 3 3]                % 1 low byte, 2 high byte, 3 low then high
        half = [0 0 0]                  % bytes received so far
        latched = [NaN NaN NaN]
        toggle = [0 0 0]
    end
    methods
        function out(o, k, v)
            if k == 3
                c = floor(v/64) + 1;  a = mod(floor(v/16), 4);
                if a == 0, o.latched(c) = o.count(c);  return, end
                m = mod(floor(v/2), 8);  if m > 5, m = m - 4; end
                if ~any(m == [0 2 3]) || mod(v, 2), error('Pit8253:mode', 'Only binary modes 0, 2 and 3.'); end
                o.mode(c) = m;  o.access(c) = a;  o.half(c) = 0;  o.count(c) = NaN;  o.output(c) = m > 0;
                return
            end
            c = k + 1;
            switch o.access(c)
                case 1, o.reload(c) = v;  done = true;
                case 2, o.reload(c) = 256*v;  done = true;
                case 3
                    if o.half(c) == 0, o.reload(c) = v; else, o.reload(c) = o.reload(c) + 256*v; end
                    o.half(c) = 1 - o.half(c);  done = o.half(c) == 0;
            end
            if done
                if o.reload(c) == 0, o.reload(c) = 65536; end     % 0 means the largest count
                o.count(c) = o.reload(c);  o.output(c) = o.mode(c) > 0;
            end
        end
        function v = in(o, k)
            c = k + 1;  x = o.latched(c);
            if isnan(x), x = o.count(c); end
            if isnan(x), x = 0; end
            x = mod(x, 65536);
            if o.access(c) == 2 || (o.access(c) == 3 && o.toggle(c)), v = floor(x/256); else, v = mod(x, 256); end
            if o.access(c) == 3, o.toggle(c) = 1 - o.toggle(c); end
            if ~o.toggle(c), o.latched(c) = NaN; end
        end
        function tick(o)
            for n = 1:o.clocks
                before = o.output(1);
                for c = find(~isnan(o.count)), o.advance(c); end
                if o.output(1) > before && ~isempty(o.pic), o.pic.raise(0); end
            end
        end
    end
    methods (Access = private)
        function advance(o, c)
            switch o.mode(c)
                case 0                                        % output rises once at zero
                    o.count(c) = o.count(c) - 1;
                    if o.count(c) == 0, o.output(c) = 1; end
                    if o.count(c) < 0, o.count(c) = 65535; end
                case 2                                        % low for one clock per period
                    o.count(c) = o.count(c) - 1;
                    o.output(c) = o.count(c) ~= 1;
                    if o.count(c) == 0, o.count(c) = o.reload(c);  o.output(c) = 1; end
                case 3                                        % square wave, counts by two
                    N = o.reload(c);
                    o.count(c) = o.count(c) - 1;
                    if o.count(c) == 0, o.count(c) = N; end
                    o.output(c) = o.count(c) > floor(N/2);
            end
        end
    end
end
