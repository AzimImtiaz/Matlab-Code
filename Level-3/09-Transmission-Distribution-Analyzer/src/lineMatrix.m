function M = lineMatrix(z, y, len, model)
%LINEMATRIX  ABCD matrix of a line of length LEN (m).
%   'short' series impedance, 'pi' and 't' nominal circuits, 'long' exact.
arguments
    z (1,1) double
    y (1,1) double
    len (1,1) double {mustBeNonnegative}
    model (1,:) char {mustBeMember(model, {'short', 'pi', 't', 'long'})} = 'long'
end
Z = z*len;  Y = y*len;
switch model
    case 'short', M = [1 Z; 0 1];
    case 'pi',    M = [1 + Z*Y/2, Z; Y*(1 + Z*Y/4), 1 + Z*Y/2];
    case 't',     M = [1 + Z*Y/2, Z*(1 + Z*Y/4); Y, 1 + Z*Y/2];
    case 'long'
        g = sqrt(z*y)*len;  Zc = sqrt(z/y);
        M = [cosh(g), Zc*sinh(g); sinh(g)/Zc, cosh(g)];
end
end
