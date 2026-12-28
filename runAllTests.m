function results = runAllTests(projects)
%RUNALLTESTS Run the automated tests of the Level-1 projects.
%   RUNALLTESTS() tests every project. RUNALLTESTS([1 4]) tests only
%   projects 01 and 04. An error is raised if any test fails.
arguments
    projects (1,:) double {mustBeInteger, mustBePositive} = []
end
level = fullfile(fileparts(mfilename('fullpath')), 'Level-1');
folders = dir(fullfile(level, '*-*'));
folders = folders([folders.isdir]);
if ~isempty(projects)
    folders = folders(ismember(str2double(extractBefore({folders.name}, 3)), projects));
end
results = matlab.unittest.TestResult.empty;
rows = cell(numel(folders), 4);
for k = 1:numel(folders)
    r = runtests(fullfile(level, folders(k).name, 'tests'));
    results = [results, r]; %#ok<AGROW>
    rows(k,:) = {folders(k).name, nnz([r.Passed]), nnz([r.Failed]), nnz([r.Incomplete] & ~[r.Failed])};
end
fprintf('\n%-42s %7s %7s %8s\n', 'Project', 'Passed', 'Failed', 'Skipped');
for k = 1:size(rows, 1)
    fprintf('%-42s %7d %7d %8d\n', rows{k,:});
end
fprintf('%-42s %7d %7d %8d\n', 'TOTAL', sum([rows{:,2}]), sum([rows{:,3}]), sum([rows{:,4}]));
if any([results.Failed])
    error('Portfolio:testsFailed', '%d test(s) failed.', nnz([results.Failed]));
end
end
