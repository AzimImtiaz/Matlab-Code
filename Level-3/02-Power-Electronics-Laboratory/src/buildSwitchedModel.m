function buildSwitchedModel(file, topology, s, D, tEnd)
%BUILDSWITCHEDMODEL  Buck or boost converter from Simscape Electrical blocks.
%   Independent reference: MathWorks' own MOSFET and diode models switch the
%   circuit and its solver finds the switching instants.
arguments
    file (1,:) char
    topology (1,:) char {mustBeMember(topology, {'buck', 'boost'})}
    s (1,1) struct
    D (1,1) double
    tEnd (1,1) double
end
[~, name] = fileparts(file);
if bdIsLoaded(name), close_system(name, 0); end
if isfile(file), delete(file); end
new_system(name);
closer = onCleanup(@() close_system(name, 0));
num = @(x) mat2str(x, 17);
set_param(name, 'Solver', 'ode23tb', 'StopTime', num(tEnd), 'RelTol', '1e-5', ...
    'MaxStep', num(1/s.fsw/50), 'ReturnWorkspaceOutputs', 'on');
lib = 'sps_lib/';
add = @(src, title, pos, varargin) add_block(src, [name '/' title], 'Position', pos, varargin{:});
add([lib 'powergui'], 'powergui', [20 20 90 50]);
add([lib 'Sources/DC Voltage Source'], 'Vin', [40 170 70 210], 'Amplitude', num(s.Vin), 'Orientation', 'up');
add([lib 'Power Electronics/Mosfet'], 'MOSFET', [180 100 230 150], ...
    'Ron', num(s.Ron), 'Rd', '0.01', 'Rs', '1e5', 'Cs', 'inf', 'Measurements', 'off');
add([lib 'Power Electronics/Diode'], 'Diode', [330 170 380 210], 'Ron', num(s.rd), ...
    'Vf', num(s.Vd), 'Rs', '1e5', 'Cs', 'inf', 'Measurements', 'off');
branch = [lib 'Passives/Series RLC Branch'];
add(branch, 'Inductor', [440 100 500 140], 'BranchType', 'RL', 'Resistance', num(s.rL), 'Inductance', num(s.L));
add(branch, 'Capacitor', [560 170 620 210], 'BranchType', 'C', 'Capacitance', num(s.C));
add(branch, 'Load', [680 170 740 210], 'BranchType', 'R', 'Resistance', num(s.R));
add([lib 'Sensors and Measurements/Current Measurement'], 'iL', [520 100 550 130]);
add([lib 'Sensors and Measurements/Voltage Measurement'], 'vo', [790 175 820 205]);
add('built-in/DiscretePulseGenerator', 'Gate', [90 40 130 70], 'PulseType', 'Time based', ...
    'Period', num(1/s.fsw), 'PulseWidth', num(100*D), 'Amplitude', '1');
P = @(b) get_param([name '/' b], 'PortHandles');
join_ = @(a, b) add_line(name, a, b, 'autorouting', 'on');
src = P('Vin');  q = P('MOSFET');  d = P('Diode');  l = P('Inductor');
c = P('Capacitor');  r = P('Load');  a = P('iL');  v = P('vo');
plus = src.RConn(1);  minus = src.LConn(1);
join_(l.RConn(1), a.LConn(1));
if strcmp(topology, 'buck')
    join_(plus, q.LConn(1));  join_(q.RConn(1), l.LConn(1));
    join_(d.RConn(1), q.RConn(1));  join_(d.LConn(1), minus);
    top = a.RConn(1);
else
    join_(plus, l.LConn(1));  join_(a.RConn(1), q.LConn(1));  join_(q.RConn(1), minus);
    join_(a.RConn(1), d.LConn(1));
    top = d.RConn(1);
end
join_(top, c.LConn(1));  join_(top, r.LConn(1));  join_(top, v.LConn(1));
join_(c.RConn(1), minus);  join_(r.RConn(1), minus);  join_(v.LConn(2), minus);
add_line(name, 'Gate/1', 'MOSFET/1', 'autorouting', 'on');
logs = {'iL', [600 40 660 66]; 'vo', [850 177 910 203]};
for k = 1:2
    add('built-in/ToWorkspace', ['log ' logs{k,1}], logs{k,2}, 'VariableName', logs{k,1}, ...
        'SaveFormat', 'Timeseries', 'MaxDataPoints', 'inf');
    add_line(name, [logs{k,1} '/1'], ['log ' logs{k,1} '/1'], 'autorouting', 'on');
end
save_system(name, file);
end
