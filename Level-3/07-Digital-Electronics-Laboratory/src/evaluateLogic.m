function y = evaluateLogic(expression, names, X)
%EVALUATELOGIC  Value of a Boolean expression for every row of inputs X.
%   Notation: A' (NOT), AB or A*B (AND), A^B (XOR), A+B (OR), brackets, 0, 1.
%   NAMES is a text with one letter per column of X. Priority: NOT, AND, XOR, OR.
arguments
    expression (1,:) char
    names (1,:) char
    X (:,:) double
end
s = expression(expression ~= ' ');  p = 1;
y = orTerm();
if p <= numel(s), bad(); end
y = double(y);
    function v = orTerm()
        v = xorTerm();
        while p <= numel(s) && s(p) == '+', p = p + 1;  v = v | xorTerm(); end
    end
    function v = xorTerm()
        v = andTerm();
        while p <= numel(s) && s(p) == '^', p = p + 1;  v = xor(v, andTerm()); end
    end
    function v = andTerm()
        v = factor();
        while p <= numel(s) && ~any(s(p) == '+^)')
            if s(p) == '*', p = p + 1; end
            v = v & factor();
        end
    end
    function v = factor()
        if p > numel(s), bad(); end
        k = find(names == s(p), 1);
        if s(p) == '('
            p = p + 1;  v = orTerm();
            if p > numel(s) || s(p) ~= ')', bad(); end
        elseif ~isempty(k), v = X(:, k) == 1;
        elseif any(s(p) == '01'), v = repmat(s(p) == '1', size(X, 1), 1);
        else, bad(); end
        p = p + 1;
        while p <= numel(s) && s(p) == '''', v = ~v;  p = p + 1; end
    end
    function bad()
        error('evaluateLogic:syntax', 'Cannot read "%s" at position %d.', expression, p);
    end
end
