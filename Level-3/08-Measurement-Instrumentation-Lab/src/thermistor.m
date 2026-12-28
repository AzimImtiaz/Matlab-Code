function y = thermistor(x, direction)
%THERMISTOR  NTC 10 kohm at 25 degC, beta = 3950 K. Ohm and degC.
if nargin < 2, y = 1e4*exp(3950*(1./(x + 273.15) - 1/298.15));
else
    assert(strcmp(direction, 'inverse'), 'thermistor:direction', 'Unknown direction.');
    y = 1./(1/298.15 + log(x/1e4)/3950) - 273.15;
end
end
