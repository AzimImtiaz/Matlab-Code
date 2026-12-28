function dx = motorDerivatives(p, x, V, Rext, Tload)
%MOTORDERIVATIVES  State equations of the motor, x = [ia; w].
%   La*dia/dt = V - (Ra + Rext)*ia - K*w                 (armature KVL)
%   J*dw/dt   = K*ia - B*w - (Tf + Tload)*sgn(w)         (Newton, rotation)
%   Tload is a passive load: it always opposes rotation, as friction does.
%   sgn(w) is smoothed with tanh so the solver sees a continuous function.
ia = x(1);
w  = x(2);
dx = [(V - (p.Ra + Rext)*ia - p.K*w)/p.La
      (p.K*ia - p.B*w - (p.Tf + Tload)*tanh(w/p.wSmooth))/p.J];
end
