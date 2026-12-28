function ppi = keypadDisplay(keys)
%KEYPADDISPLAY  8255 with a 4x4 keypad and one seven-segment digit.
%   Port A drives the rows (active low), the lower half of port C reads the
%   columns and port B drives the segments. KEYS is the list of keys pressed
%   one after another (0-15); each key stays down for one complete scan.
ppi = Ppi8255();
state = struct('keys', keys, 'k', 1, 'scans', 0, 'last', 15);
ppi.onWrite = @scan;
    function scan(o)
        rows = o.pins(0);
        if mod(rows, 16) == 14 && state.last ~= 14, state.scans = state.scans + 1; end   % new scan
        state.last = mod(rows, 16);
        columns = 15;
        k = ceil(state.scans/2);                 % pressed in odd scans, released in even ones
        if mod(state.scans, 2) == 1 && k <= numel(state.keys)
            key = state.keys(k);
            if ~bitget(rows, floor(key/4) + 1), columns = 15 - 2^mod(key, 4); end
        end
        o.inputs(3) = 240 + columns;
    end
end
