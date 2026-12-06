%% PAACE - demonstration on the images in ./test
% Corrects every image of the demo folder and writes the result back into the
% same folder as <name>_PAACE.<ext>. An input/result comparison is shown in
% one figure and saved next to the demo images.
%
% Requirements: MATLAB R2018b or later and Image Processing Toolbox.

clc
clear
close all

%% ============================= SETTINGS =============================
% Folder that contains PAACE.p. Change this line if PAACE.p is stored
% somewhere else.
script_dir = fileparts(mfilename('fullpath'));
addpath(script_dir);

% Demo folder: input images are read from here and results are written here.
% A relative path is resolved against the folder containing this script.
% Keep this path free of non-ASCII characters: MATLAB releases before
% R2020a read .m files using the system locale.
Test_dir = 'test';

% Suffix appended to the file name of each result, so that the demo images
% themselves are never overwritten and repeated runs stay idempotent.
result_suffix = '_PAACE';

% Name of the saved input/result comparison figure.
comparison_name = 'PAACE_demo_comparison.png';

% Number of images shown in the comparison figure. All images in the folder
% are corrected; only the first ones are displayed.
max_display = 4;

% Save the comparison figure next to the demo images.
save_figure = true;

% Image extensions that are processed, matched without regard to case.
extension_list = {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'};
%% ===================================================================


%% --------------------------- INPUTS ---------------------------------
if ~exist('PAACE', 'file')
    error('demo:MethodNotFound', ...
        ['PAACE.p was not found. Keep demo.m and PAACE.p in the same ' ...
        'folder and make sure that folder is on the MATLAB path.']);
end

Test_dir = resolve_path(Test_dir, script_dir);
if ~isfolder(Test_dir)
    error('demo:InputFolderNotFound', ...
        'Demo folder does not exist: %s', Test_dir);
end

listing = dir(Test_dir);
listing = listing(~[listing.isdir]);
is_demo_image = false(numel(listing), 1);
for i_file = 1:numel(listing)
    [~, stem, extension] = fileparts(listing(i_file).name);
    is_demo_image(i_file) = any(strcmpi(extension, extension_list)) ...
        && ~endsWith(stem, result_suffix) ...
        && ~strcmpi(listing(i_file).name, comparison_name);
end
listing = listing(is_demo_image);
if isempty(listing)
    error('demo:NoImages', ...
        'No supported image files were found in: %s', Test_dir);
end
[~, order] = sort({listing.name});
listing = listing(order);

%% --------------------------- PROCESS --------------------------------
num_images = numel(listing);
num_display = min(num_images, max_display);
demo_input = cell(num_display, 1);
demo_output = cell(num_display, 1);
total_time = 0;

fprintf('PAACE demo\n');
fprintf('  Folder : %s\n', Test_dir);
fprintf('  Images : %d\n\n', num_images);

for i_img = 1:num_images
    [~, stem, extension] = fileparts(listing(i_img).name);
    input_path = fullfile(Test_dir, listing(i_img).name);
    output_path = fullfile(Test_dir, [stem, result_suffix, extension]);

    image_timer = tic;
    Input = imread(input_path);
    output = PAACE(Input);
    imwrite(output, output_path);
    elapsed = toc(image_timer);
    total_time = total_time + elapsed;

    fprintf('  [%d/%d] %-26s -> %-32s %6.2f s\n', i_img, num_images, ...
        listing(i_img).name, [stem, result_suffix, extension], elapsed);

    if i_img <= num_display
        demo_input{i_img} = Input;
        demo_output{i_img} = output;
    end
end

%% --------------------------- DISPLAY --------------------------------
% Size the window to the image aspect ratio so the panels are filled.
panel_width = 420;
aspect_ratio = size(demo_input{1}, 1) / max(size(demo_input{1}, 2), 1);
panel_height = min(max(panel_width * aspect_ratio, 140), 420);

fig = figure('Name', 'PAACE demo', 'NumberTitle', 'off', 'Color', 'w', ...
    'Position', [100 100 2 * panel_width + 110, ...
    num_display * panel_height + 80]);

for i_img = 1:num_display
    subplot(num_display, 2, 2 * i_img - 1);
    imshow(demo_input{i_img});
    title(listing(i_img).name, 'Interpreter', 'none', 'FontWeight', 'normal');

    subplot(num_display, 2, 2 * i_img);
    imshow(demo_output{i_img});
    title('PAACE', 'FontWeight', 'normal');
end

%% --------------------------- REPORT ---------------------------------
fprintf('\nDone: %d image(s), total %.2f s', num_images, total_time);
if num_images > num_display
    fprintf(' (first %d shown)', num_display);
end
fprintf('\nResults written to: %s\n', Test_dir);

if save_figure
    figure_path = fullfile(Test_dir, comparison_name);
    print(fig, '-dpng', '-r150', figure_path);
    fprintf('Comparison saved  : %s\n', figure_path);
end


%% ------------------------ LOCAL FUNCTIONS --------------------------
function path_out = resolve_path(path_in, base_dir)
% Absolute canonical path; relative input is resolved against base_dir.
if isstring(path_in) && isscalar(path_in) && ~ismissing(path_in)
    path_in = char(path_in);
end
if ~ischar(path_in) || isempty(path_in) || ~isrow(path_in)
    error('demo:InvalidPath', ...
        'Path must be a nonempty character vector or string scalar.');
end
object = java.io.File(path_in);
if ~object.isAbsolute()
    object = java.io.File(base_dir, path_in);
end
path_out = char(object.getCanonicalPath());
end
