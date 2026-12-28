function E = excitationFor(m, P, Q)
%EXCITATIONFOR  Excitation voltage for given input power and absorbed reactive power.
E = abs(m.V - 1i*m.Xs*conj((P + 1i*Q)/(3*m.V)));
end
