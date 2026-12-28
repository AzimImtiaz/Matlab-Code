function fs = requiredSamplingRate(fc, fb, ratio)
%REQUIREDSAMPLINGRATE  Lowest rate that keeps aliases in 0..fb below ratio.
%   A component at fs - fb folds onto fb, the edge of the wanted band. The
%   second-order filter |H| = 1/sqrt(1 + (f/fc)^4) must reduce it to
%   ratio times the gain it has at fb.
gain = ratio/sqrt(1 + (fb/fc)^4);
fs = fb + fc*(1/gain^2 - 1)^(1/4);
end
