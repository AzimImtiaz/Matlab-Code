function [V, I, R] = ohmsLaw(V, I, R)
%OHMSLAW Find the missing quantity in V = I*R.
%   [V,I,R] = OHMSLAW(V,I,R) needs exactly one input to be empty ([]).
missing = [isempty(V), isempty(I), isempty(R)];
if nnz(missing) ~= 1
    error('CircuitSolver:ohmsLawInputs', 'Leave exactly one of V, I and R empty.');
end
if ~isempty(R) && any(R <= 0)
    error('CircuitSolver:badResistance', 'Resistance must be positive.');
end
if missing(1)
    V = I .* R;
elseif missing(2)
    I = V ./ R;
else
    if any(I == 0)
        error('CircuitSolver:zeroCurrent', 'R = V/I is undefined when I = 0.');
    end
    R = V ./ I;
end
end
