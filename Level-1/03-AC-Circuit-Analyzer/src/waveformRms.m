function r = waveformRms(x)
%WAVEFORMRMS Root-mean-square of samples covering a whole number of periods.
%   Do not repeat the first point of the period at the end.
arguments
    x (1,:) double {mustBeNonempty, mustBeFinite}
end
r = sqrt(sum(x.^2) / numel(x));
end
