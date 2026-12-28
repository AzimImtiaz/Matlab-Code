function exportFigure(fig, projectRoot, fileName)
%EXPORTFIGURE Save a figure as a 150 dpi PNG in <projectRoot>/figures.
folder = fullfile(projectRoot, 'figures');
if ~isfolder(folder)
    mkdir(folder);
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
fprintf('Saved figure: figures/%s\n', fileName);
end
