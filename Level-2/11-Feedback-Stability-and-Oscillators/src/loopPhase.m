function p = loopPhase(L, f)
%LOOPPHASE  Phase of the loop gain in degrees, without jumps of 360.
p = reshape(sum(atand(f(:)./L.fz), 2) - sum(atand(f(:)./L.fp), 2), size(f));
end
