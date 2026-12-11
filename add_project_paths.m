function add_project_paths()
root = fileparts(mfilename('fullpath'));
dirs = [strsplit(genpath(fullfile(root, 'src')), pathsep), ...
    {fullfile(root, 'fis'), fullfile(root, 'models'), fullfile(root, 'models', 'modules'), fullfile(root, 'scripts')}];
dirs = dirs(~cellfun(@isempty, dirs));
% Folders created later by the build are picked up when this is called again.
dirs = dirs(cellfun(@isfolder, dirs));
addpath(dirs{:});
end
