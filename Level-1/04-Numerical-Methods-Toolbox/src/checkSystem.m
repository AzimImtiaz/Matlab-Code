function [A, b] = checkSystem(A, b)
%CHECKSYSTEM Validate a square linear system A*x = b.
b = b(:);
if ~ismatrix(A) || size(A,1) ~= size(A,2) || isempty(A)
    error('NumericalMethods:notSquare', 'A must be a non-empty square matrix.');
end
if numel(b) ~= size(A,1)
    error('NumericalMethods:sizeMismatch', 'b must have one value per row of A.');
end
if ~all(isfinite([A(:); b]))
    error('NumericalMethods:notFinite', 'A and b must contain finite numbers.');
end
end
