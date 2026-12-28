function r = runReferenceSwing(m, E, T0, T1, tStep, tEnd)
%RUNREFERENCESWING  Same load step with MathWorks' Simplified Synchronous Machine.
%   That block also solves the stator currents. It is star connected, so the
%   reactance per phase is Xs/3. Needs Simscape Electrical (Specialized Power
%   Systems). The model is temporary.
name = 'reference_swing';
if bdIsLoaded(name), close_system(name, 0); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
num = @(x) mat2str(x, 15);
P = @(b) [name '/' b];
port = @(b) get_param(P(b), 'PortHandles');
wb = 2*pi*m.f;  ws = wb/m.p;
set_param(name, 'Solver', 'ode45', 'StopTime', num(tEnd), 'RelTol', '1e-7', ...
    'MaxStep', '1e-4', 'ReturnWorkspaceOutputs', 'on');
add_block('sps_lib/powergui', P('powergui'));
add_block(['sps_lib/Electrical Machines/Simplified Synchronous' newline 'Machine SI Units'], P('M'));
s = motorPoint(m, T0*ws, E);                    % start in steady state
i = -sqrt(3)*s.I;                               % line current, generator direction
a = rad2deg(angle(i));
set_param(P('M'), 'NominalParameters', num([80e3 m.V m.f]), ...
    'Mechanical', num([m.J 0 m.p]), 'InternalRL', num([1e-3 m.Xs/3/wb]), ...
    'InitialConditions', num([0, -rad2deg(s.delta), sqrt(2)*abs(i)*[1 1 1], a, a-120, a+120]));
add_block('built-in/Step', P('Pm'), 'Time', num(tStep), 'Before', num(-T0*ws), ...
    'After', num(-T1*ws), 'SampleTime', '0');
add_block('built-in/Constant', P('E'), 'Value', num(E));
add_line(name, 'Pm/1', 'M/1');
add_line(name, 'E/1', 'M/2');
motor = port('M');
for k = 1:3
    b = sprintf('V%d', k);
    add_block('sps_lib/Sources/AC Voltage Source', P(b), 'Amplitude', num(m.V*sqrt(2/3)), ...
        'Phase', num(-120*(k - 1)), 'Frequency', num(m.f));
    h = port(b);
    ends = [h.LConn h.RConn];
    add_line(name, ends(2), motor.RConn(k));
    if k == 1, neutral = ends(1); else, add_line(name, neutral, ends(1)); end
end
add_block('built-in/ToWorkspace', P('log'), 'VariableName', 'mout', ...
    'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
add_line(name, 'M/1', 'log/1');
out = sim(name);
theta = out.mout.Rotor_angle_theta__rad_;
r.t = theta.Time;
r.delta = wb*r.t - m.p*squeeze(theta.Data);
r.w = squeeze(out.mout.Rotor_speed_wm__rad_s_.Data);
end
