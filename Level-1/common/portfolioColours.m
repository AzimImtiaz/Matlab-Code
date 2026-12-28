function c = portfolioColours()
%PORTFOLIOCOLOURS Colour-blind-checked line colours used in every figure.
%   C = PORTFOLIOCOLOURS() returns a 7-by-3 RGB matrix. Always take rows in
%   order (1, 2, 3, ...) so figures look consistent across the portfolio.
c = [ 37 125 224    % 1 blue
     244 114  48    % 2 orange
       0 184 148    % 3 aqua
     242 166   0    % 4 yellow
     238 127 172    % 5 magenta
       0 138  23    % 6 green
     106  76 226] / 255; % 7 violet
end
