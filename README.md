# Road crack segmentation and measurement

**OpenCV · Python · Camera calibration**

[Run the demo](#run-the-demo) · [Open the notebook](crack_detection.ipynb) · [Camera calibration](#camera-calibration) · [Original research](#original-research)

A bounding box tells you where a crack is. How much pavement does it actually cover? This project turns a cropped road image into a binary mask, traces its boundaries and measures the area occupied by the crack.

| Pavement crop | Segmentation mask | Detected boundaries |
| :---: | :---: | :---: |
| ![Vertical crack in pavement](images/00001.jpg) | ![Binary mask of the vertical crack](example/segmentation/00001.jpg.mask.png) | ![Vertical crack outlined in green](example/segmentation/00001.jpg.overlay.png) |
| ![Horizontal crack in textured pavement](images/4.jpg) | ![Binary mask of the horizontal crack](example/segmentation/4.jpg.mask.png) | ![Horizontal crack outlined in green](example/segmentation/4.jpg.overlay.png) |

In the first 227 × 227 crop, the mask covers **3,350 pixels**, or **6.50%** of the image. The second example shows how a textured background can introduce rough edges. These figures describe the masks. Measuring accuracy would require independently labelled reference masks.

## Run the demo

Use Python 3.10–3.12 from the repository root. The demo runs on CPU without downloading model weights.

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python measure.py
```

On Windows, activate the environment with `.\.venv\Scripts\Activate.ps1` in PowerShell.

The command processes all 10 [sample crops](images/) and saves a mask, a contour overlay and a shared `measurements.csv` report under `outputs/cracks/`. To inspect one image or run the tests, use the following commands.

```bash
python measure.py images/00001.jpg --output outputs/example
python -m unittest discover -s tests -v
```

## How it works

1. **Separate the crack from the road.** Otsu’s method selects a grayscale threshold for each crop. Dark pixels become candidate crack pixels.
2. **Filter noise.** The [segmentation code](measure.py) removes connected regions smaller than 25 pixels. Adjust `--min-pixels` for different image resolutions.
3. **Measure the mask.** Counting foreground pixels preserves holes and irregular shapes. Summing closed contours measures boundary perimeter, which differs from crack centreline length.

| Input | Mask area (px²) | Crop coverage | Boundary (px) |
| --- | ---: | ---: | ---: |
| [00001.jpg](images/00001.jpg) | 3,350 | 6.50% | 697.03 |
| [4.jpg](images/4.jpg) | 2,817 | 5.47% | 649.51 |

Shadows, dark markings and seams can also pass the threshold. Inspect the overlay before using a measurement. A crop can exclude part of a longer crack.

## Camera calibration

```bash
python sources/initial_camera_calibration.py
```

The [calibration script](sources/initial_camera_calibration.py) detects a 9 × 6 grid of inner corners, refines their positions and estimates the camera matrix and lens distortion. It saves the parameters under `camera_data2/`.

On the supplied checkerboard photos, **9 of 14 views** had a complete grid at the common 1280 × 720 resolution. The fit produced **0.824 px RMS reprojection error** with OpenCV 4.11. This describes the fit to the calibration images. It does not measure crack-area accuracy.

**Physical area requires a known scale.** For a rectified, planar crop with a verified uniform scale, supply `--mm-per-pixel`. The report then includes `area_mm2 = area_px2 × scale²`. Camera intrinsics alone cannot supply this scale for an arbitrary road image. The bundled crops therefore default to pixel units.

## Original research

The project began in **December 2021** and explored three stages of pavement inspection.

- **Localization** used [YOLOv5](sources/yolov5/) to identify candidate road defects. See the [original detection examples](example/Picture0.png).
- **Segmentation** used classical image processing to isolate crack contours. The [original overlays](result/) and [method illustration](example/Picture3.png) are preserved.
- **Perspective geometry** explored mapping image points to a physical plane using [camera pose](sources/initial_perspective_calibration.py) and [coordinate projection](sources/camera_realworldxyz.py).

The runnable demo starts with cropped images. The archived detector and perspective experiments depend on additional modules and scene-specific reference points. The YOLOv5 code retains its [upstream licence](sources/yolov5/LICENSE).
