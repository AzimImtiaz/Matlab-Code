function b = uncertaintyBudget(f, inputs)
%UNCERTAINTYBUDGET  Combined uncertainty after the GUM.
%   F is a function of a vector of input quantities. INPUTS is a table with
%   name, value, u (standard uncertainty) and freedom (Inf for type B).
%   Sensitivities come from central differences; coverage 95 % with the
%   Welch-Satterthwaite degrees of freedom.
arguments
    f (1,1) function_handle
    inputs table
end
x = inputs.value.';  n = numel(x);  b.sensitivity = zeros(n, 1);
if any(inputs.u < 0), error('uncertaintyBudget:negative', 'Uncertainties must not be negative.'); end
for k = 1:n
    h = max(abs(x(k)), 1)*1e-5;  up = x;  up(k) = up(k) + h;  down = x;  down(k) = down(k) - h;
    b.sensitivity(k) = (f(up) - f(down))/(2*h);
end
part = abs(b.sensitivity).*inputs.u;
b.value = f(x);  b.uc = norm(part);
b.share = 100*part.^2/b.uc^2;
b.freedom = b.uc^4/sum(part.^4./inputs.freedom);
b.k = coverage(b.freedom);  b.U = b.k*b.uc;
b.table = table(inputs.name, inputs.value, inputs.u, b.sensitivity, part, b.share, ...
    'VariableNames', {'quantity', 'value', 'u', 'sensitivity', 'contribution', 'share_percent'});
end

function k = coverage(v)                          % two-sided 95 % point of Student's t
if isinf(v), k = 1.959963984540054;  return, end
k = fzero(@(t) 1 - betainc(v/(v + t^2), v/2, 0.5) - 0.95, [1 15]);
end
