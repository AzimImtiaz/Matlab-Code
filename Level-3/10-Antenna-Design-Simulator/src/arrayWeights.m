function w = arrayWeights(kind, N, sidelobe)
%ARRAYWEIGHTS  Amplitudes of N elements, largest value 1.
%   'uniform', 'binomial' or 'chebyshev' with the side-lobe level in dB (positive).
arguments
    kind (1,:) char {mustBeMember(kind, {'uniform', 'binomial', 'chebyshev'})}
    N (1,1) double {mustBeInteger, mustBeGreaterThan(N, 1)}
    sidelobe (1,1) double {mustBePositive} = 20
end
switch kind
    case 'uniform',  w = ones(1, N);
    case 'binomial', w = 1;  for k = 2:N, w = conv(w, [1 1]); end
    case 'chebyshev'                              % place the zeros of T_(N-1)(z0 cos(psi/2))
        m = N - 1;  z0 = cosh(acosh(10^(sidelobe/20))/m);
        psi = 2*acos(cos((2*(1:m) - 1)*pi/(2*m))/z0);  w = 1;
        for k = 1:m, w = conv(w, [1, -exp(1i*psi(k))]); end
        w = real(w);
end
w = w/max(w);
end
