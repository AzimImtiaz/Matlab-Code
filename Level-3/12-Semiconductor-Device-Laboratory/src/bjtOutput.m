function r = bjtOutput(b, configuration, I, V, early)
%BJTOUTPUT  Output curves with a constant input current.
%   'CE': I = IB, V = VCE, result IC.   'CB': I = IE, V = VCB, result IC.
%   'CC': I = IB, V = VCE, result IE. The junction voltage follows in closed form.
if nargin < 5, early = false; end
switch configuration
    case {'CE', 'CC'}                             % IB = Is[(x-1)/bF + (x e^-VCE/Vt - 1)/bR]
        x = (I/b.Is + 1/b.betaF + 1/b.betaR)./(1/b.betaF + exp(-V/b.Vt)/b.betaR);
        VBE = b.Vt*log(x);  r = ebersMoll(b, VBE, VBE - V, early);
        if configuration(2) == 'C', r.out = r.IE; else, r.out = r.IC; end
    case 'CB'                                     % IE = Is[(x-1)(1 + 1/bF) - (y-1)], y = e^-VCB/Vt
        x = 1 + (I/b.Is + exp(-V/b.Vt) - 1)/(1 + 1/b.betaF);
        r = ebersMoll(b, b.Vt*log(max(x, realmin)), -V, false);  r.out = r.IC;
    otherwise, error('bjtOutput:configuration', 'Use CE, CB or CC.');
end
end
