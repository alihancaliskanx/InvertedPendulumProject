% Regenerates the comparison table, the step response figures, the FIS figures,
% the LUT resolution study and the robustness exports under results/.
root = fileparts(fileparts(mfilename('fullpath')));
export_comparison(fullfile(root, 'results', 'comparison'));
export_fis_figures(fullfile(root, 'results', 'fis'));
lut_resolution_study(fullfile(root, 'results', 'lut'), [5 9 17 33 65]);
export_robustness(fullfile(root, 'results', 'robustness'));
