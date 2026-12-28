function AF = arrayFactor(theta, w, d, beta)
%ARRAYFACTOR  Linear array of isotropic sources on one axis.
%   THETA in rad from the axis, W amplitudes, D spacing in wavelengths, BETA
%   progressive phase in rad. |AF| is 1 if all contributions add in phase.
arguments
    theta double
    w (1,:) double
    d (1,1) double {mustBePositive}
    beta (1,1) double = 0
end
psi = 2*pi*d*cos(theta) + beta;  AF = zeros(size(theta));
for n = numel(w):-1:1, AF = AF.*exp(1i*psi) + w(n); end                       % Horner
AF = AF/sum(abs(w));
end
