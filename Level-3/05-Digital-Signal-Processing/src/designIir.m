function f = designIir(type, order, edges, fs, band, ripple)
%DESIGNIIR  Digital IIR filter by prewarping and the bilinear transform.
%   TYPE 'butterworth' or 'chebyshev', BAND 'low', 'high', 'band' or 'stop'.
%   The result has zeros z, poles p, gain k, coefficients b, a and
%   second-order sections sos (one row b0 b1 b2 1 a1 a2 per section).
arguments
    type (1,:) char
    order (1,1) double {mustBeInteger, mustBePositive}
    edges (1,:) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    band (1,:) char {mustBeMember(band, {'low', 'high', 'band', 'stop'})} = 'low'
    ripple (1,1) double {mustBePositive} = 1
end
if any(edges >= fs/2) || any(diff(edges) <= 0), error('designIir:edge', 'Edges must rise and lie below fs/2.'); end
if numel(edges) ~= 1 + any(strcmp(band, {'band', 'stop'})), error('designIir:edge', 'Wrong number of edges.'); end
[p, k] = analogPrototype(type, order, ripple);
W = 2*fs*tan(pi*edges/fs);                       % prewarped analogue frequencies
z = [];
switch band                                      % analogue frequency transformation
    case 'low',  k = k*W^order;  p = p*W;
    case 'high', k = k/real(prod(-p));  p = W./p;  z = zeros(1, order);
    case 'band'
        B = W(2) - W(1);  W0 = sqrt(W(1)*W(2));  c = p*B/2;
        p = [c + sqrt(c.^2 - W0^2), c - sqrt(c.^2 - W0^2)];  z = zeros(1, order);  k = k*B^order;
    case 'stop'
        B = W(2) - W(1);  W0 = sqrt(W(1)*W(2));  k = k/real(prod(-p));  c = B/2./p;
        p = [c + sqrt(c.^2 - W0^2), c - sqrt(c.^2 - W0^2)];  z = 1i*W0*[ones(1, order), -ones(1, order)];
end
f.k = k*real(prod(2*fs - z)/prod(2*fs - p));     % bilinear transform s = 2 fs (z-1)/(z+1)
f.z = [(2*fs + z)./(2*fs - z), -ones(1, numel(p) - numel(z))];
f.p = (2*fs + p)./(2*fs - p);
f.b = f.k*real(poly(f.z));  f.a = real(poly(f.p));
f.sos = sections(f);
end

function sos = sections(f)
% Pair every pole with its conjugate and with the nearest zeros; the sections
% are ordered from low to high pole radius.
p = pairs(f.p);  z = f.z;  sos = zeros(size(p, 1), 6);
[~, i] = sort(max(abs(p), [], 2), 'descend');  p = p(i, :);
for n = 1:size(p, 1)
    q = zeros(1, 2);
    for m = 1:2
        if m == 2 && abs(imag(q(1))) > 1e-9, [~, j] = min(abs(z - conj(q(1))));
        else, [~, j] = min(abs(z - p(n, m))); end
        q(m) = z(j);  z(j) = [];
        if isempty(z) && m == 1, q(2) = 0;  break, end
    end
    sos(n, :) = real([poly(q), poly(p(n, :))]);
end
sos = flipud(sos);  sos(1, 1:3) = f.k*sos(1, 1:3);
end

function q = pairs(p)
% Rows of conjugate pairs; a single real pole is paired with a pole at zero.
up = p(imag(p) > 1e-10);  re = real(p(abs(imag(p)) <= 1e-10));
q = [up.', up'];
re = sort(re);  if mod(numel(re), 2), re(end+1) = 0; end
q = [q; reshape(re, 2, []).'];
end
