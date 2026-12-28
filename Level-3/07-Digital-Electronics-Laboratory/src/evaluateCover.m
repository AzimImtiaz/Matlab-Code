function y = evaluateCover(cover, X)
%EVALUATECOVER  Output of a sum of products for every row of inputs X.
y = zeros(size(X, 1), 1);
for c = cover.', y = y | all(X == c.' | c.' == 2, 2); end
y = double(y);
end
