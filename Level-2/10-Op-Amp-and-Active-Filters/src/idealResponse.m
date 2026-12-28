function H = idealResponse(g, f)
%IDEALRESPONSE  Cascade with ideal amplifiers. f is a row; component values may
%   be columns (one row of H per set of values).
s = 2i*pi*f;
H = 1;
for k = 1:numel(g)
    if g(k).first
        H = H./(1 + g(k).R1.*g(k).C2.*s);
    else
        H = H./(1 + g(k).C2.*(g(k).R1 + g(k).R2).*s + g(k).R1.*g(k).R2.*g(k).C1.*g(k).C2.*s.^2);
    end
end
end
