function [A, B] = lossValues(s)
%LOSSVALUES  Present value of one watt over the service life [USD/W].
%   A for no-load loss (always present), B for load loss at rated current.
annuity = (1 - (1 + s.interest)^-s.years)/s.interest;
A = 8.760*s.energy*annuity;
B = A*s.peakLoad^2*s.lossFactor;
end
