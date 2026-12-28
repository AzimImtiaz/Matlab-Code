function x = sosFilter(sos, x)
%SOSFILTER  Cascade of second-order sections.
for k = 1:size(sos, 1), x = differenceEquation(sos(k, 1:3), sos(k, 4:6), x); end
end
