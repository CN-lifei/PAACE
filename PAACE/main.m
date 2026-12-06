%% PAACE - Underwater image color correction: batch entry point
% Release driver for the PAACE method. All numerical processing is performed
% by the protected function PAACE.p, which must be located in the same folder
% as this script. Edit the SETTINGS block below and press Run.
%
% Usage
%   1. Put the images to be corrected into one folder.
%   2. Set Image_dir (and optionally result_dir).
%   3. Press Run, or type  main  in the Command Window.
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

% Input image folder. Write the absolute path of your dataset here, e.g.
%   Image_dir = 'D:\dataset\underwater\raw';
% A relative path is resolved against the folder containing this script.
% Keep this path free of non-ASCII characters: MATLAB releases before
% R2020a read .m files using the system locale, so accented or CJK
% characters in a path can be misread.
Image_dir = 'input_images';

% Output folder. Results keep the input filenames and extensions.
result_dir = fullfile(Image_dir, 'PAACE_result');

% Image extensions that are processed, matched without regard to case.
extension_list = {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'};

% Replace an existing result file that carries the same name.
overwrite_existing = true;

% Print one line per processed image and a final summary.
verbose_output = true;
%% ===================================================================


%% --------------------------- SETUP ----------------------------------
if ~exist('PAACE', 'file')
    error('main:MethodNotFound', ...
        ['PAACE.p was not found. Keep main.m and PAACE.p in the same ' ...
        'folder and make sure that folder is on the MATLAB path.']);
end

Image_dir = resolve_folder(Image_dir, 'Image_dir', script_dir);
if ~isfolder(Image_dir)
    error('main:InputFolderNotFound', ...
        'Input folder does not exist: %s', Image_dir);
end

result_dir = resolve_folder(result_dir, 'result_dir', script_dir);
if strcmp(Image_dir, result_dir)
    error('main:SameFolder', ...
        'Input and output folders must differ to preserve the originals.');
end
if isfile(result_dir)
    error('main:OutputIsFile', ...
        'Output path is an existing file: %s', result_dir);
end
if ~isfolder(result_dir)
    [created, message] = mkdir(result_dir);
    if ~created
        error('main:CreateOutputFolderFailed', ...
            'Could not create output folder %s: %s', result_dir, message);
    end
end

%% ------------------------ COLLECT INPUTS ----------------------------
listing = dir(Image_dir);
listing = listing(~[listing.isdir]);
is_image = false(numel(listing), 1);
for i_file = 1:numel(listing)
    [~, ~, extension] = fileparts(listing(i_file).name);
    is_image(i_file) = any(strcmpi(extension, extension_list));
end
listing = listing(is_image);
if isempty(listing)
    error('main:NoImages', ...
        'No supported image files were found in: %s', Image_dir);
end
[~, order] = sort({listing.name});
listing = listing(order);

num_images = numel(listing);
results = repmat(struct('inputPath', '', 'outputPath', '', ...
    'success', false, 'elapsedSeconds', 0, 'errorMessage', ''), num_images, 1);

if verbose_output
    fprintf('PAACE - underwater image color correction\n');
    fprintf('  Input   : %s\n', Image_dir);
    fprintf('  Output  : %s\n', result_dir);
    fprintf('  Images  : %d\n\n', num_images);
end

%% --------------------------- PROCESS -------------------------------
batch_timer = tic;

for i_img = 1:num_images
    input_path = fullfile(Image_dir, listing(i_img).name);
    output_path = fullfile(result_dir, listing(i_img).name);
    results(i_img).inputPath = input_path;
    results(i_img).outputPath = output_path;

    if ~overwrite_existing && isfile(output_path)
        results(i_img).success = true;
        if verbose_output
            fprintf('  [%d/%d] skipped (exists): %s\n', ...
                i_img, num_images, listing(i_img).name);
        end
        continue;
    end

    image_timer = tic;
    try
        Input = imread(input_path);
        output = PAACE(Input);
        % The only file-writing operation in this pipeline.
        imwrite(output, output_path);
        results(i_img).success = true;
    catch run_error
        results(i_img).errorMessage = run_error.message;
        warning('main:ImageFailed', 'Failed to process %s: %s', ...
            input_path, run_error.message);
    end
    results(i_img).elapsedSeconds = toc(image_timer);

    if verbose_output
        fprintf('  [%d/%d] %-40s %6.2f s\n', i_img, num_images, ...
            listing(i_img).name, results(i_img).elapsedSeconds);
    end
end

batch_seconds = toc(batch_timer);

%% ---------------------------- SUMMARY ------------------------------
num_succeeded = nnz([results.success]);
num_failed = numel(results) - num_succeeded;

if verbose_output
    fprintf('\nDone: %d succeeded, %d failed, total %.2f s', ...
        num_succeeded, num_failed, batch_seconds);
    if num_succeeded > 0
        fprintf(' (mean %.2f s per image)', batch_seconds / num_succeeded);
    end
    fprintf('\nResults written to: %s\n', result_dir);
end

if num_failed > 0
    warning('main:BatchIncomplete', ...
        '%d of %d images could not be processed. See results.errorMessage.', ...
        num_failed, numel(results));
end


%% ------------------------ LOCAL FUNCTIONS --------------------------
function folder_path = resolve_folder(folder_path, argument_name, base_dir)
% Return an absolute canonical folder path (resolves "." and "..").
if isstring(folder_path) && isscalar(folder_path) && ~ismissing(folder_path)
    folder_path = char(folder_path);
end
if ~ischar(folder_path) || isempty(folder_path) || ~isrow(folder_path)
    error('main:InvalidFolder', ...
        '%s must be a nonempty character vector or string scalar.', ...
        argument_name);
end
original_path = folder_path;
try
    folder_object = java.io.File(folder_path);
    if ~folder_object.isAbsolute()
        folder_object = java.io.File(base_dir, folder_path);
    end
    folder_path = char(folder_object.getCanonicalPath());
catch
    error('main:InvalidFolder', ...
        '%s is not a valid folder path: %s', argument_name, original_path);
end
end
