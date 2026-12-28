function w = solveOmega(z)
%SOLVEOMEGA  Real solution of w + log(w) = z, without overflow.
%   It is Lambert's function of exp(z). The iteration works on the
%   logarithmic form, so z may be thousands (a hard-driven diode).
%   (Not named wrightOmega: the Symbolic Math Toolbox has a slow function with
%   that name, and MATLAB would run it instead of this one.)
w = z;
big = z > 1;
w(big)  = z(big) - log(z(big));
w(~big) = exp(z(~big))./(1 + exp(min(z(~big), 1)));
w = max(w, realmin);
for k = 1:6                                     % Newton on u = log(w)
    w = max(w.*exp((z - w - log(w))./(1 + w)), realmin);   % realmin: deep reverse bias
end
end
