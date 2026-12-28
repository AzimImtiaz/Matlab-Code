function q = quarterWave(ZL, Z0, N, ripple)
%QUARTERWAVE  Transformer of N quarter-wave sections for a real load.
%   Binomial design (maximally flat), or Chebyshev if RIPPLE (largest |Gamma|
%   in the band) is given. q.Z impedances from the line to the load,
%   q.bandwidth(m) fractional bandwidth for |Gamma| <= m (small reflections),
%   q.gamma(x) exact input reflection at the relative frequency x = f/f0.
arguments
    ZL (1,1) double {mustBePositive, mustBeReal}
    Z0 (1,1) double {mustBePositive}
    N (1,1) double {mustBeInteger, mustBePositive} = 1
    ripple double = []
end
if N == 1 && isempty(ripple)
    q.Z = sqrt(ZL*Z0);
    q.bandwidth = @(m) 2 - 4/pi*acos(min(m/sqrt(1 - m^2)*2*sqrt(Z0*ZL)/abs(ZL - Z0), 1));
else
    if isempty(ripple)
        w = 1;  for k = 1:N, w = conv(w, [1 1]); end                             % (1 + e^-2j theta)^N
        q.bandwidth = @(m) 2 - 4/pi*acos(min(0.5*(m/abs(log(ZL/Z0)/2^(N+1)))^(1/N), 1));
    else                                          % zeros of T_N(sec(theta_m) cos(theta))
        s = cosh(acosh(max(abs(log(ZL/Z0))/(2*ripple), 1))/N);  w = 1;
        for k = 1:N, a = acos(cos((2*k - 1)*pi/(2*N))/s);  w = conv(w, [1, -exp(2i*a)]); end
        w = real(w);  q.bandwidth = @(m) 2 - 4/pi*acos(1/s)*(m >= ripple) - 2*(m < ripple);
    end
    q.Z = Z0*exp(cumsum(w(1:N))/sum(w)*log(ZL/Z0));                            % ln(Z_{n+1}/Z_n) = 2 Gamma_n
end
q.gamma = @(x) sweep(x, q.Z, ZL, Z0);
end

function g = sweep(x, Z, ZL, Z0)
Zin = ZL*ones(size(x));
for k = numel(Z):-1:1, Zin = inputImpedance(Zin, Z(k), 0.5i*pi*x); end
g = (Zin - Z0)./(Zin + Z0);
end
