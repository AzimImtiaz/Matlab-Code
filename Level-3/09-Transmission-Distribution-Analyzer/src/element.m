function M = element(kind, value)
%ELEMENT  ABCD matrix of a lumped element: 'series' (ohm), 'shunt' (S) or
%   'transformer' (ratio primary : secondary).
switch kind
    case 'series',      M = [1 value; 0 1];
    case 'shunt',       M = [1 0; value 1];
    case 'transformer', M = [value 0; 0 1/value];
    otherwise, error('element:kind', 'Unknown element "%s".', kind);
end
end
