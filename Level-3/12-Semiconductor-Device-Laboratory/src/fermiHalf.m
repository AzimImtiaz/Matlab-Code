function F = fermiHalf(eta)
%FERMIHALF  Fermi-Dirac integral of order 1/2, normalised: exp(eta) for eta << 0.
%   With the substitution e = u^2 the integrand is smooth (Simpson rule).
u = linspace(0, 1, 801);  F = zeros(size(eta));
for k = 1:numel(eta)
    x = u*sqrt(max(eta(k), 0) + 40);  y = 2*x.^2./(1 + exp(x.^2 - eta(k)));
    F(k) = (x(2)/3)*(y(1) + 4*sum(y(2:2:end-1)) + 2*sum(y(3:2:end-2)) + y(end))*2/sqrt(pi);
end
end
