function x = istft(X, L, hop, n)
%ISTFT  Weighted overlap-add synthesis; returns N samples.
w = 0.5 - 0.5*cos(2*pi*(0:L-1).'/L);
F = real(ifft([X; conj(X(end-1:-1:2, :))])).*w;
total = L + hop*(size(X, 2) - 1);  v = zeros(1, total);  s = v;
for k = 1:size(X, 2)
    i = hop*(k-1) + (1:L);
    v(i) = v(i) + F(:,k).';  s(i) = s(i) + (w.^2).';
end
x = v(L + (1:n))./s(L + (1:n));
end
