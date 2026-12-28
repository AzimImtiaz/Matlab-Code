function E = voltageForField(g, If)
%VOLTAGEFORFIELD  Inverse of fieldForVoltage, solved point by point.
E = arrayfun(@(x) fzero(@(e) fieldForVoltage(g, e) - x, [0, x*g.airGap + 1e-9]), If);
end
