function runAllProjects(projects)
%RUNALLPROJECTS Regenerate the figures and results of the Level-1 projects.
%   RUNALLPROJECTS() runs every project; RUNALLPROJECTS([2 9]) runs two.
arguments
    projects (1,:) double {mustBeInteger, mustBePositive} = []
end
level = fullfile(fileparts(mfilename('fullpath')), 'Level-1');
scripts = dir(fullfile(level, '*-*', 'src', 'main_*.m'));
for k = 1:numel(scripts)
    [~, project] = fileparts(fileparts(scripts(k).folder));
    if isempty(projects) || ismember(str2double(project(1:2)), projects)
        runOne(fullfile(scripts(k).folder, scripts(k).name));
    end
end
end

function runOne(script)
% Each script starts with "clear", so it runs in its own function workspace.
oldPath = path;
restorer = onCleanup(@() path(oldPath));
executeScript(script);
close all;
end

function executeScript(script)
run(script);
end
