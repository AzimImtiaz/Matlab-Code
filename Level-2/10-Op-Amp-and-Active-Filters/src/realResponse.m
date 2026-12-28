function H = realResponse(g, a, f)
%REALRESPONSE  Cascade with real op-amps by nodal analysis at each frequency.
%   Includes finite gain, bandwidth, output resistance and loading between
%   stages. Nodes per stage: x (second order only), p (+ input), o (output).
%   Every amplifier is a follower: current (A*(Vp - Vo) - Vo)/Ro into node o.
n = sum(3 - [g.first]);
H = zeros(size(f));
for m = 1:numel(f)
    s = 2i*pi*f(m);
    A = a.A0/(1 + 1i*f(m)*a.A0/a.GBW);
    Y = zeros(n);  b = zeros(n, 1);
    in = 0;  node = 0;                          % node 0 is the 1 V source
    for k = 1:numel(g)
        c = g(k);
        if c.first
            p = node + 1;  o = node + 2;
            link(in, p, 1/c.R1);
        else
            x = node + 1;  p = node + 2;  o = node + 3;
            link(in, x, 1/c.R1);
            link(x, p, 1/c.R2);
            link(x, o, s*c.C1);
        end
        Y(p, p) = Y(p, p) + s*c.C2;
        Y(o, o) = Y(o, o) + (1 + A)/a.Ro;
        Y(o, p) = Y(o, p) - A/a.Ro;
        in = o;  node = o;
    end
    d = 1./max(abs(Y), [], 2);                  % equal row sizes keep the accuracy
    v = (d.*Y)\(d.*b);
    H(m) = v(end);
end
    function link(i, j, y)
        Y(j, j) = Y(j, j) + y;
        if i == 0
            b(j) = b(j) + y;
        else
            Y(i, i) = Y(i, i) + y;
            Y(i, j) = Y(i, j) - y;
            Y(j, i) = Y(j, i) - y;
        end
    end
end
