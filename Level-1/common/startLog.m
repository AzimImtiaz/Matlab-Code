function cleaner = startLog(projectRoot, fileName)
%STARTLOG Copy everything printed to the Command Window into a results file.
%   CLEANER = STARTLOG(PROJECTROOT, FILENAME) starts a new log in
%   <projectRoot>/results. Logging stops when CLEANER is cleared.
%   The results files are therefore program output, never typed by hand.
folder = fullfile(projectRoot, 'results');
if ~isfolder(folder)
    mkdir(folder);
end
target = fullfile(folder, fileName);
diary off
if isfile(target)
    delete(target);
end
diary(target);
cleaner = onCleanup(@() diary('off'));
end
