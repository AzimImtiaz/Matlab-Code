function H = feedbackNetwork(type, x)
%FEEDBACKNETWORK  Transfer function of an RC oscillator network, x = 2*pi*f*R*C.
s = 1i*x;
switch type
    case 'wien',  H = s./(s.^2 + 3*s + 1);
    case 'shift', H = s.^3./(s.^3 + 6*s.^2 + 5*s + 1);      % three loaded RC sections
    otherwise, error('feedbackNetwork:type', 'Unknown network "%s".', type);
end
end
