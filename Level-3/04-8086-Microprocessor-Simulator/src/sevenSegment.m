function [pattern, digit] = sevenSegment(x, direction)
%SEVENSEGMENT  Segment codes (bit 0 = a ... bit 6 = g) of a common-cathode digit.
%   SEVENSEGMENT(D) gives the pattern of the hexadecimal digits D.
%   SEVENSEGMENT(P, 'decode') finds the digit for a pattern (NaN if none).
codes = hex2dec({'3F','06','5B','4F','66','6D','7D','07','7F','6F','77','7C','39','5E','79','71'}).';
if nargin == 1, pattern = codes(x + 1);  digit = x;  return, end
assert(strcmp(direction, 'decode'), 'sevenSegment:direction', 'Unknown direction.');
pattern = x;  digit = NaN(size(x));
for k = 1:numel(x)
    j = find(codes == mod(x(k), 128), 1);
    if ~isempty(j), digit(k) = j - 1; end
end
end
