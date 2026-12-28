function g = designStages(s, C2, rounded)
%DESIGNSTAGES  Component values of unity-gain Sallen-Key sections.
%   Second order: H = 1/(1 + s*C2*(R1+R2) + s^2*R1*R2*C1*C2).
%   Real resistors need C1 >= 4*Q^2*C2; the next E12 value above is taken.
%   First order: R1 and C2 only. rounded = false keeps exact resistors.
g = struct('first', {s.first}, 'R1', 0, 'R2', 0, 'C1', 0, 'C2', C2);
e12 = [1 1.2 1.5 1.8 2.2 2.7 3.3 3.9 4.7 5.6 6.8 8.2];
all12 = sort(reshape(e12.'*10.^(-12:-6), 1, []));
for k = 1:numel(s)
    if s(k).first
        g(k).R1 = 1/(s(k).w0*C2);
    else
        g(k).C1 = all12(find(all12 >= 4*s(k).Q^2*C2*(1 + 1e-9), 1));
        root = sqrt(1 - 4*s(k).Q^2*C2/g(k).C1);
        g(k).R1 = (1 + root)/(2*s(k).Q*s(k).w0*C2);
        g(k).R2 = (1 - root)/(2*s(k).Q*s(k).w0*C2);
    end
    if rounded
        g(k).R1 = preferredValue(g(k).R1, 'E96');
        if ~s(k).first, g(k).R2 = preferredValue(g(k).R2, 'E96'); end
    end
end
end
