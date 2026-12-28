function c = tunePid(method, p)
%TUNEPID  PID gains for the position servo by published tuning rules.
%   'P','PI','PD','PID'  Ziegler-Nichols ultimate-gain rules
%   'TL'                 Tyreus-Luyben (more conservative than Ziegler-Nichols)
%   'SIMC'               Skogestad's rule for an integrating plant with one lag
%   Law: u = Kp e + Ki*integral(e) - Kd*filtered dy/dt, limited to +/- Vmax.
arguments
    method (1,:) char
    p (1,1) struct
end
[Ku, wu] = ultimateGain(plantModel('position', p));
Tu = 2*pi/wu;
switch method
    case 'P',    c = gains(0.50*Ku, Inf,    0);
    case 'PI',   c = gains(0.45*Ku, Tu/1.2, 0);
    case 'PD',   c = gains(0.80*Ku, Inf,    Tu/8);
    case 'PID',  c = gains(0.60*Ku, Tu/2,   Tu/8);
    case 'TL',   c = gains(Ku/2.2,  2.2*Tu, Tu/6.3);
    case 'SIMC'
        r = sort(abs(roots(plantModel('speed', p).den)));     % slow and fast lag
        kv = p.K/(p.R*p.b + p.K^2);                           % speed per volt
        delay = 1/r(2);                         % the electrical lag acts like a delay
        sum_ = 4*delay + delay;                 % closed-loop time constant 4 x delay
        Kc = 1/(kv*sum_);  Ti = 4*sum_;  Td = 1/r(1);         % series form
        c = gains(Kc*(1 + Td/Ti), Ti + Td, Ti*Td/(Ti + Td));  % parallel form
    otherwise, error('tunePid:method', 'Unknown method "%s".', method);
end
c.name = method;
end

function c = gains(Kp, Ti, Td)
c = pidGains([Kp, Kp/Ti, Kp*Td]);
end
