function s = modulate(type, m, t, fc, mu)
%MODULATE  Transmitted signal with carrier amplitude 1.
%   'AM'   (1 + mu*m)*cos(wc*t)          carrier and both sidebands
%   'DSB'  m*cos(wc*t)                   both sidebands, no carrier
%   'SSB'  m*cos(wc*t) - mh*sin(wc*t)    upper sideband only
c = cos(2*pi*fc*t);
switch type
    case 'AM',  s = (1 + mu*m).*c;
    case 'DSB', s = m.*c;
    case 'SSB', s = m.*c - hilbertTransform(m).*sin(2*pi*fc*t);
    otherwise,  error('modulate:type', 'Unknown modulation "%s".', type);
end
end
