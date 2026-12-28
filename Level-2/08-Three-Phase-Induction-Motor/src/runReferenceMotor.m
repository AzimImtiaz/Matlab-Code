function r = runReferenceMotor(m, tStep, Tstep, tEnd)
%RUNREFERENCEMOTOR  Same start-up with MathWorks' Asynchronous Machine block.
%   No load until tStep, then Tstep [N m]. Needs Simscape Electrical
%   (Specialized Power Systems). The model is temporary.
name = 'reference_motor';
if bdIsLoaded(name), close_system(name, 0); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
num = @(x) mat2str(x, 17);
P = @(b) [name '/' b];
port = @(b) get_param(P(b), 'PortHandles');
set_param(name, 'Solver', 'ode45', 'StopTime', num(tEnd), 'RelTol', '1e-7', ...
    'MaxStep', '1e-4', 'ReturnWorkspaceOutputs', 'on');
add_block('sps_lib/powergui', P('powergui'));
add_block(['sps_lib/Electrical Machines/Asynchronous Machine' newline 'SI Units'], P('M'));
set_param(P('M'), 'RotorType', 'Squirrel-cage');
wb = 2*pi*m.f;
set_param(P('M'), 'ReferenceFrame', 'Stationary', 'NominalParameters', num([15e3 m.V m.f]), ...
    'Stator', num([m.R1 m.X1/wb]), 'Rotor', num([m.R2 m.X2/wb]), 'Lm', num(m.Xm/wb), ...
    'Mechanical', num([m.J 0 m.p]), 'InitialConditions', '[1 0 0 0 0 0 0 0]');
add_block('built-in/Step', P('Load'), 'Time', num(tStep), 'Before', '0', 'After', num(Tstep), ...
    'SampleTime', '0');
add_line(name, 'Load/1', 'M/1');
motor = port('M');
for k = 1:3
    b = sprintf('V%d', k);
    add_block('sps_lib/Sources/AC Voltage Source', P(b), 'Amplitude', num(m.V*sqrt(2/3)), ...
        'Phase', num(-120*(k - 1)), 'Frequency', num(m.f));
    h = port(b);
    ends = [h.LConn h.RConn];                   % positive terminal is the right one
    add_line(name, ends(2), motor.LConn(k));
    if k == 1, neutral = ends(1); else, add_line(name, neutral, ends(1)); end
end
add_block('built-in/ToWorkspace', P('log'), 'VariableName', 'mout', ...
    'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
add_line(name, 'M/1', 'log/1');
out = sim(name);
log = out.mout;
get_ = @(s) squeeze(s.Data);
r.t  = log.Mechanical.Rotor_speed__wm_.Time;
r.w  = get_(log.Mechanical.Rotor_speed__wm_);
r.T  = get_(log.Mechanical.Electromagnetic_torque_Te__N_m_);
r.ia = get_(log.Stator_measurements.Stator_current_is_a__A_);
end
