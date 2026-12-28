function x = applySections(sos, x)
%APPLYSECTIONS  Causal filtering with second-order sections from rest.
for k = 1:size(sos, 1)
    b0 = sos(k,1);  b1 = sos(k,2);  b2 = sos(k,3);  a1 = sos(k,5);  a2 = sos(k,6);
    z1 = 0;  z2 = 0;
    for n = 1:numel(x)
        u = x(n);  y = b0*u + z1;
        z1 = b1*u - a1*y + z2;  z2 = b2*u - a2*y;
        x(n) = y;
    end
end
end
