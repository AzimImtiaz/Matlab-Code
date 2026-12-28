function runAllProjects(projects, level)
%RUNALLPROJECTS Regenerate the figures and results of one level.
%   RUNALLPROJECTS() runs every Level-1 project; RUNALLPROJECTS([2 9]) runs
%   two of them. RUNALLPROJECTS([], 2) runs every Level-2 project.
arguments
    projects (1,:) double {mustBeInteger, mustBePositive} = []
    level (1,1) double {mustBeInteger, mustBePositive} = 1
end
levelFolder = fullfile(fileparts(mfilename('fullpath')), sprintf('Level-%d', level));
scripts = dir(fullfile(levelFolder, '*-*', 'src', 'main_*.m'));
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
