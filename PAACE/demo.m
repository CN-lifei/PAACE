% PAACE demonstration. Outputs are saved separately from the inputs.
script_dir = fileparts(mfilename('fullpath'));
addpath(script_dir);
Test_dir = fullfile(script_dir, 'test');
result_dir = fullfile(Test_dir, 'PAACE_results');
results = PAACE(Test_dir, result_dir);
assert(all([results.success]), 'demo:ProcessingFailed', ...
    'Some images could not be processed. Check the warnings.');
if ~isempty(results)
    figure('Name', 'PAACE demonstration', 'NumberTitle', 'off');
    subplot(1, 2, 1); imshow(imread(results(1).inputPath)); title('Input');
    subplot(1, 2, 2); imshow(imread(results(1).outputPath)); title('PAACE');
end
fprintf('PAACE demo completed: %d images.\n', numel(results));
