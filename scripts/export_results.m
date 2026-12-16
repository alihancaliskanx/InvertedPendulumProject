% Regenerates the comparison table, the step response figures, the FIS figures
% and the LUT resolution study under results/.
root = fileparts(fileparts(mfilename('fullpath')));
export_comparison(fullfile(root, 'results', 'comparison'));
export_fis_figures(fullfile(root, 'results', 'fis'));
lut_resolution_study(fullfile(root, 'results', 'lut'), [5 9 17 33 65]);
