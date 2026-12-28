function Vo = rectifierTheory(phases, control, alpha, V)
%RECTIFIERTHEORY  Mean output voltage for continuous load current.
if phases == 1, Vd0 = 2*sqrt(2)*V/pi; else, Vd0 = 3*sqrt(2)*V/pi; end
if strcmp(control, 'full'), Vo = Vd0*cosd(alpha); else, Vo = Vd0*(1 + cosd(alpha))/2; end
end
