function sos = butterworthSections(order, fc, fs, kind)
%BUTTERWORTHSECTIONS  Butterworth filter of even order as second-order sections.
%   KIND is 'low' or 'high'. Bilinear transform with prewarping.
arguments
    order (1,1) double {mustBeInteger, mustBePositive}
    fc (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    kind (1,:) char {mustBeMember(kind, {'low', 'high'})}
end
if mod(order, 2), error('butterworthSections:order', 'The order must be even.'); end
if fc >= fs/2, error('butterworthSections:cutoff', 'The cutoff must lie below fs/2.'); end
c = tan(pi*fc/fs);  sos = zeros(order/2, 6);
for k = 1:order/2
    d = 2*sin(pi*(2*k - 1)/(2*order));           % s^2 + d s + 1
    a = [1 + d*c + c^2, 2*(c^2 - 1), 1 - d*c + c^2];
    if strcmp(kind, 'low'), b = c^2*[1 2 1]; else, b = [1 -2 1]; end
    sos(k,:) = [b a]/a(1);
end
end
