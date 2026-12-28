function y = evalTf(G, s)
%EVALTF  Value of the transfer function at the complex frequencies s.
y = polyval(G.num, s)./polyval(G.den, s);
end
