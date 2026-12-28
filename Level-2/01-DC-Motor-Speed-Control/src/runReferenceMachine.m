function r = runReferenceMachine(p, w0, tLoad, tEnd)
%RUNREFERENCEMACHINE  Direct-on-line start of the MathWorks DC Machine block.
%   Independent check: the block (Simscape Electrical, Specialized Power
%   Systems) has its own field winding and equations. Only its preset name is
%   given here, none of our parameters except the supply voltages and load.
%   The temporary model is never saved.
%   w0 is the initial speed [rad/s]. Use a small positive value: the block
%   models Coulomb friction with a hard sgn(w), which chatters at w = 0.
name = 'dc_machine_reference';
if bdIsLoaded(name), close_system(name, 0); end
new_system(name);
closeModel = onCleanup(@() close_system(name, 0));
set_param(name, 'Solver', 'ode23tb', 'StopTime', num2str(tEnd, 17), ...
          'RelTol', '1e-6', 'MaxStep', '2e-4', 'ReturnWorkspaceOutputs', 'on');
add_block('sps_lib/powergui', [name '/powergui']);
M = [name '/Machine'];
add_block('sps_lib/Electrical Machines/DC Machine', M);
set_param(M, 'PresetModel', '01: 5HP 240V 1750RPM Field:300V');
set_param(M, 'w0', num2str(w0, 17), 'Ifinit', num2str(p.If, 17));
source = 'sps_lib/Sources/DC Voltage Source';
% The armature supply is a controlled source stepping from 0 V at t = 0. With a
% plain DC source the solver would start in DC steady state, i.e. with the
% armature already carrying V/Ra.
add_block('sps_lib/Sources/Controlled Voltage Source', [name '/Armature supply']);
add_block('built-in/Step', [name '/Switch on'], 'Time', '0', 'Before', '0', ...
          'After', num2str(p.Vrated, 17), 'SampleTime', '0');
add_line(name, 'Switch on/1', 'Armature supply/1');
add_block(source, [name '/Field supply'],    'Amplitude', num2str(p.Vf, 17));
add_block('built-in/Step', [name '/Load'], 'Time', num2str(tLoad, 17), ...
          'Before', '0', 'After', num2str(p.Trated, 17), 'SampleTime', '0');
add_block('built-in/ToWorkspace', [name '/log'], 'VariableName', 'm', ...
          'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');

ph = get_param(M, 'PortHandles');               % LConn: A+, F+   RConn: A-, F-
arm = get_param([name '/Armature supply'], 'PortHandles');
fld = get_param([name '/Field supply'],    'PortHandles');
add_line(name, arm.RConn, ph.LConn(1));  add_line(name, arm.LConn, ph.RConn(1));
add_line(name, fld.RConn, ph.LConn(2));  add_line(name, fld.LConn, ph.RConn(2));
add_line(name, 'Load/1', 'Machine/1');
add_line(name, 'Machine/1', 'log/1');
out = sim(name);
m = out.m;                                      % bus: one timeseries per signal
r.t      = m.Speed_wm__rad_s_.Time;
r.w      = m.Speed_wm__rad_s_.Data;
r.ia     = m.Armature_current_ia__A_.Data;
r.ifield = m.Field_current_if__A_.Data;
end
