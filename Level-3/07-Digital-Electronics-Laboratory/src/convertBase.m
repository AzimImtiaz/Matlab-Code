function s = convertBase(text, from, to, places)
%CONVERTBASE  Convert a number text between bases 2 to 36, with fraction.
%   CONVERTBASE('1A.8', 16, 2) returns '11010.1'. PLACES limits the digits
%   after the point; the rest is cut off.
arguments
    text (1,:) char
    from (1,1) double {mustBeInteger, mustBeInRange(from, 2, 36)}
    to (1,1) double {mustBeInteger, mustBeInRange(to, 2, 36)}
    places (1,1) double {mustBeInteger, mustBeNonnegative} = 12
end
symbols = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
text = upper(strtrim(text));  sign_ = '';
if startsWith(text, '-'), sign_ = '-';  text(1) = []; end
part = strsplit(text, '.');
[ok, d] = ismember(strjoin(part, ''), symbols(1:from));
if numel(part) > 2 || isempty(part{1}) || ~all(ok), error('convertBase:digits', '"%s" is not a number in base %d.', text, from); end
d = d - 1;  n = numel(part{1});
whole = 0;  for k = 1:n, whole = whole*from + d(k); end                        % Horner
if whole > flintmax, error('convertBase:size', 'The number is too large.'); end
fraction = 0;  for k = numel(d):-1:n+1, fraction = (fraction + d(k))/from; end
s = '';                                                                       % repeated division
while whole > 0 || isempty(s), s = [symbols(mod(whole, to) + 1) s];  whole = floor(whole/to); end %#ok<AGROW>
if fraction > 0 && places > 0
    s = [s '.'];                                                              % repeated multiplication
    for k = 1:places
        fraction = fraction*to;  s = [s symbols(floor(fraction) + 1)];  fraction = fraction - floor(fraction); %#ok<AGROW>
        if fraction == 0, break, end
    end
end
s = [sign_ s];
end
