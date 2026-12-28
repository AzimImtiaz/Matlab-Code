function v = preferredValue(x, series)
%PREFERREDVALUE  Nearest standard value (ratio) in the E12 or E96 series.
switch series
    case 'E12', base = [1 1.2 1.5 1.8 2.2 2.7 3.3 3.9 4.7 5.6 6.8 8.2 10];
    case 'E96', base = round(10.^((0:96)/96), 2);
    otherwise, error('preferredValue:series', 'Unknown series "%s".', series);
end
v = zeros(size(x));
for k = 1:numel(x)
    d = 10^floor(log10(x(k)));
    [~, i] = min(abs(log(base*d/x(k))));
    v(k) = base(i)*d;
end
end
