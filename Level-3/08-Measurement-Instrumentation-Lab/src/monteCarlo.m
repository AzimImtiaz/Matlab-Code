function m = monteCarlo(f, inputs, trials, seed)
%MONTECARLO  Propagation of distributions (GUM Supplement 1).
%   INPUTS as in UNCERTAINTYBUDGET with the column distribution: 'normal' or
%   'uniform'. F must accept a matrix with one row per trial.
s = RandStream('mt19937ar', 'Seed', seed);  X = zeros(trials, height(inputs));
for k = 1:height(inputs)
    if strcmp(inputs.distribution(k), 'uniform'), e = sqrt(3)*(2*rand(s, trials, 1) - 1); else, e = randn(s, trials, 1); end
    X(:,k) = inputs.value(k) + inputs.u(k)*e;
end
y = sort(f(X));  m.mean = mean(y);  m.u = std(y);  m.interval = y(round([0.025 0.975]*trials)).';  m.samples = y;
end
