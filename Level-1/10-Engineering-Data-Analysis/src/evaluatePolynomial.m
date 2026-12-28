function y = evaluatePolynomial(model, x)
%EVALUATEPOLYNOMIAL Evaluate a FITPOLYNOMIAL model with Horner's method.
z = (x - model.centre) / model.scale;
y = zeros(size(x));
for k = numel(model.coefficients):-1:1
    y = y .* z + model.coefficients(k);
end
end
