function Vl = lineVoltages(Vph)
%LINEVOLTAGES Line phasors [Vab; Vbc; Vca] from phase phasors [Va; Vb; Vc].
arguments
    Vph (3,1) double {mustBeFinite}
end
Vl = Vph - Vph([2 3 1]);
end
