function c = rawCoefficients(model)
%RAWCOEFFICIENTS Coefficients in powers of the original x, lowest first.
%   Expands ((x - centre)/scale)^k by repeated polynomial multiplication.
n = numel(model.coefficients);
c = zeros(1, n);
power = 1;                               % polynomial for z^0
for k = 1:n
    c(1:numel(power)) = c(1:numel(power)) + model.coefficients(k)*power;
    power = ([0 power] - model.centre*[power 0]) / model.scale;
end
end
