function st = designStarter(p, currentFactor, minSwitchFactor)
%DESIGNSTARTER  Stepped armature-resistance starter with equal current swing.
%   Current is held between I1 (peak) and I2 (switching value). Requiring the
%   same I1 and I2 on every step gives a geometric series of resistances:
%       R(1) = V/I1,   gamma = I1/I2 = (R(1)/Ra)^(1/n),   R(k+1) = R(k)/gamma
%   The smallest n with I2 >= minSwitchFactor*Irated is chosen, so the motor
%   can still accelerate rated load at every switching instant.
if nargin < 2, currentFactor   = 2.0; end
if nargin < 3, minSwitchFactor = 1.1; end
I1 = currentFactor*p.Irated;
R1 = p.Vrated/I1;
assert(R1 > p.Ra, 'Current limit is above the direct-on-line current.');
assert(currentFactor > minSwitchFactor, 'I1 must exceed the minimum I2.');
n = 1;
while I1/(R1/p.Ra)^(1/n) < minSwitchFactor*p.Irated
    n = n + 1;
end
gamma = (R1/p.Ra)^(1/n);
st.n        = n;
st.I1       = I1;
st.I2       = I1/gamma;
st.Rtotal   = R1./gamma.^(0:n);          % circuit resistance per step [ohm]
st.Rext     = st.Rtotal - p.Ra;          % external part, last one is 0
st.Rext(end)= 0;
st.sections = -diff(st.Rext);            % resistor sections to be cut out
end
