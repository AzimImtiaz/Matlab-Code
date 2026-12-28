function r = hvdcComparison(km, P)
%HVDCCOMPARISON  Simplified cost and loss of 400 kV AC and +-400 kV DC lines.
%   P in W. Costs are assumed round numbers in million USD, chosen only to
%   show the method. AC needs series/shunt compensation in proportion to length.
Rac = 0.030/1000;  Rdc = 0.028/1000;              % ohm/m per phase or pole (assumed bundles)
r.lossAC = 3*(P/(sqrt(3)*400e3*0.98))^2*Rac*km*1e3 + 0.004*P;                 % two substations
r.lossDC = 2*(P/800e3)^2*Rdc*km*1e3 + 0.015*P;                                % two converter stations
cost = @(station, line, loss) station + line*km + loss/1e6*3;                 % 3 M per MW of loss, present value
r.costAC = cost(60, 1.05, r.lossAC);  r.costDC = cost(330, 0.62, r.lossDC);
end
