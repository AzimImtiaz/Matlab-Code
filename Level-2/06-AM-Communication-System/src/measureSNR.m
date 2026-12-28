function snr = measureSNR(y, m)
%MEASURESNR  Power ratio of the message part of y to everything else.
%   The message part is the projection of y on the known message m.
a = (y*m.')/(m*m.');
e = y - a*m;
snr = a^2*(m*m.')/(e*e.');
end
