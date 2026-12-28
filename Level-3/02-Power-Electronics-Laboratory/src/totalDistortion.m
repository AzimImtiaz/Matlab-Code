function d = totalDistortion(c)
%TOTALDISTORTION  THD = sqrt(sum of squared harmonics)/fundamental.
d = sqrt(sum(abs(c(2:end)).^2))/abs(c(1));
end
