function e = adcErrors(levels)
%ADCERRORS  DNL and INL in LSB (end-point line) from a list of levels.
step = (levels(end) - levels(1))/(numel(levels) - 1);
e.dnl = diff(levels)/step - 1;
e.inl = (levels - levels(1))/step - (0:numel(levels)-1);
e.monotonic = all(diff(levels) > 0);
end
