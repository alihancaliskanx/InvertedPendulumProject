function zip_file = package_submission(student_numbers, out_dir)
% Packs the MATLAB and Simulink files into <No1>_<No2>_MKT421_Project.zip, the
% name the brief requires next to the report PDF of the same name. Only files
% tracked by git go in, so build caches, results and local notes stay out.
arguments
    student_numbers (1,:) string
    out_dir (1,1) string = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results', 'submission')
end
root = fileparts(fileparts(mfilename('fullpath')));
[status, listing] = system(sprintf('git -C "%s" ls-files', root));
if status ~= 0
    error('pendulum:noGitListing', 'git ls-files failed: %s', listing);
end
files = splitlines(strtrim(string(listing)));
files = files(endsWith(files, [".m" ".slx" ".fis" ".mlapp"]) | files == "README.md");
if ~isfolder(out_dir)
    mkdir(out_dir);
end
zip_file = fullfile(out_dir, strjoin(student_numbers, "_") + "_MKT421_Project.zip");
zip(zip_file, cellstr(files), root);
end
