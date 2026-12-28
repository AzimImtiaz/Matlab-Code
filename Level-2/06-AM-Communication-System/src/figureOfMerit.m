function F = figureOfMerit(type, m, mu)
%FIGUREOFMERIT  Theoretical output SNR divided by S/(N0*W).
%   For AM it equals the share of power in the sidebands. With envelope
%   detection it holds only well above the threshold.
Pm = mean(m.^2);
switch type
    case {'DSB', 'SSB'}, F = 1;
    case 'AM',           F = mu^2*Pm/(1 + mu^2*Pm);
    otherwise, error('figureOfMerit:type', 'Unknown modulation "%s".', type);
end
end
