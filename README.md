# PAACE

This is the official Implementation of PAACE: Underwater Image Color Correction Based on the Principal-Gray Axis Alignment Prior and Axial-Radial Color Enhancement

## Requirements

- MATLAB **R2018b or later**.
- Image Processing Toolbox (`im2double`, `im2uint8`).
- No additional toolboxes, datasets, or model files.

## Quick start

1. Clone the Repository on your local device.
2. Open `main.m` in the MATLAB editor.
3. Set `Image_dir` to the absolute path of the folder holding your images, for  
   example `Image_dir = 'D:\dataset\underwater\raw';`.
4. Press **Run&#x20;**&#x69;n the MATLAB editor. Alternatively, add this release folder to the MATLAB path and type `main`in the Command Window.
5. For a single RGB or grayscale image, add this release folder to the MATLAB  
   path and call the function directly.

```matlab
Input = imread(fullfile('test', 'UIEB_853.png'));
output = PAACE(Input);
imwrite(output, 'corrected.png');
```

Alternatively, keep the default `Image_dir = 'input_images'` and create that  
folder next to `main.m`. Relative paths are resolved against the folder that  
contains `main.m`, not against the current working folder, so the script can  
be started from anywhere.

Results are written to `<Image_dir>/PAACE_result` unless `result_dir` is set  
to another folder. A console report shows per-image timing and a final  
summary.

## Demo

Please run demo.m file and view the corresponding result in the test folder.

## Citation

If you use this code, please cite the accompanying article describing the  
PAACE method.

## Contact

If you have any questions, please contact Fei Li at <lifei@xynu.edu.cn>.

## Other

The unencrypted source code of the core algorithm will be released upon acceptance of the paper.
