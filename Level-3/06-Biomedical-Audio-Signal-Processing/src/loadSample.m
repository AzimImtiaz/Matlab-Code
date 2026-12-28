function d = loadSample(name)
%LOADSAMPLE  Recorded signals that ship with MATLAB; [] if not installed.
%   'ecg'    MIT-BIH Arrhythmia Database, record 200 (Wavelet Toolbox)
%   'music'  handel.mat (MATLAB)
%   The files are read from the MATLAB installation and are not part of this
%   repository. See datasets/README.md.
d = [];
switch name
    case 'ecg'
        if isempty(which('mit200.mat')), return, end
        m = load('mit200.mat');
        d = struct('x', m.ecgsig(:).', 'fs', 360, 'r', m.ann(:).', 't', m.tm(:).');
    case 'music'
        if isempty(which('handel.mat')), return, end
        m = load('handel.mat');  d = struct('x', m.y(:).', 'fs', m.Fs);
    otherwise, error('loadSample:name', 'Unknown sample "%s".', name);
end
end
