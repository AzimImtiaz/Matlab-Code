function [Si, Cin] = sinCosIntegral(x)
%SINCOSINTEGRAL  Si(x) = int sin(t)/t and Cin(x) = int (1 - cos(t))/t, 0..x.
%   The cosine integral is Ci(x) = 0.5772 + ln(x) - Cin(x). Gauss-Legendre
%   quadrature with 20 points on pieces of length pi or less.
[n, w] = gaussNodes(20);  Si = zeros(size(x));  Cin = Si;
for k = 1:numel(x)
    m = max(ceil(x(k)/pi), 1);  h = x(k)/m;
    t = h*((0:m-1) + (n + 1)/2);                  % nodes x pieces
    Si(k) = h/2*sum(w.'*(sin(t)./max(t, realmin)));  Cin(k) = h/2*sum(w.'*(2*sin(t/2).^2./max(t, realmin)));
end
end
