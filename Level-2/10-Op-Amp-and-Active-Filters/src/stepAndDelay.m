function r = stepAndDelay(s, t, f)
%STEPANDDELAY  Step response (partial fractions) and group delay of a cascade.
w0 = [s(~[s.first]).w0];  Q = [s(~[s.first]).Q];
p = w0.*(-1./(2*Q) + 1i*sqrt(complex(1 - 1./(4*Q.^2))));
p = [p, conj(p), -[s([s.first]).w0]];           % all poles, each pair with its conjugate
K = real(prod(-p));
v = ones(size(t));
for k = 1:numel(p)
    others = p([1:k-1, k+1:end]);
    v = v + real(K/(p(k)*prod(p(k) - others))*exp(p(k)*t));
end
r.v = v;
w = 2*pi*f(:);
r.delay = reshape(sum(-real(p)./(real(p).^2 + (w - imag(p)).^2), 2), size(f));
end
