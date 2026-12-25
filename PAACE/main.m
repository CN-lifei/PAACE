% PAACE batch processing entry point.
% Set Image_dir and result_dir, then run this script.
script_dir = fileparts(mfilename('fullpath'));
addpath(script_dir);
Image_dir = fullfile(script_dir, 'input_images');
result_dir = fullfile(Image_dir, 'PAACE_results');
results = PAACE(Image_dir, result_dir);
fprintf('PAACE completed: %d succeeded, %d failed.\n', ...
    sum([results.success]), sum(~[results.success]));
