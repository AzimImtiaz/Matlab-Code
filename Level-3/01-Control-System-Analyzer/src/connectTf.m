function T = connectTf(kind, A, B)
%CONNECTTF  Block-diagram algebra: 'series' AB, 'parallel' A+B, 'feedback' A/(1+AB).
switch kind
    case 'series',   n = conv(A.num, B.num);  d = conv(A.den, B.den);
    case 'parallel', n = addPoly(conv(A.num, B.den), conv(B.num, A.den));  d = conv(A.den, B.den);
    case 'feedback', n = conv(A.num, B.den);
                     d = addPoly(conv(A.den, B.den), conv(A.num, B.num));
    otherwise, error('connectTf:kind', 'Unknown connection "%s".', kind);
end
T = makeTf(n, d);
end

function c = addPoly(a, b)
n = max(numel(a), numel(b));
c = [zeros(1, n - numel(a)) a] + [zeros(1, n - numel(b)) b];
end
