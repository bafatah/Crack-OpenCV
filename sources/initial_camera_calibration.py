"""Estimate camera intrinsics from a set of 9 by 6 inner-corner checkerboards."""
import argparse
from collections import Counter
from pathlib import Path

import cv2
import numpy as np


def calibrate(folder, output):
    # One camera calibration must use a consistent resolution. Never resize crops.
    sizes = {}
    for path in sorted(folder.glob("*.jpg")):
        image = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
        if image is not None:
            sizes[path] = image.shape[::-1]
    if not sizes:
        raise ValueError(f"No readable JPEGs in {folder}")
    size = Counter(sizes.values()).most_common(1)[0][0]
    grid = (9, 6)
    points = np.zeros((grid[0] * grid[1], 3), dtype=np.float32)
    points[:, :2] = np.mgrid[0:grid[0], 0:grid[1]].T.reshape(-1, 2)
    criteria = (cv2.TERM_CRITERIA_EPS | cv2.TERM_CRITERIA_MAX_ITER, 30, 0.001)
    views = []
    for path, resolution in sizes.items():
        if resolution != size:
            print(f"Skipping {path.name} (different resolution)")
            continue
        gray = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
        found, corners = cv2.findChessboardCorners(gray, grid)
        if not found:
            print(f"Skipping {path.name} (incomplete grid)")
            continue
        views.append(cv2.cornerSubPix(gray, corners, (11, 11), (-1, -1), criteria))
    if len(views) < 3:
        raise ValueError("Need at least three complete checkerboard views")
    rms, intrinsic, distortion, _, _ = cv2.calibrateCamera(
        [points] * len(views), views, size, None, None
    )
    corrected, roi = cv2.getOptimalNewCameraMatrix(intrinsic, distortion, size, 1, size)
    output.mkdir(exist_ok=True, parents=True)
    for name, value in (("cam_mtx", intrinsic), ("dist", distortion),
                        ("newcam_mtx", corrected), ("roi", roi), ("size", size)):
        np.save(output / f"{name}.npy", value)
    print(f"{len(views)} of {len(sizes)} views used at {size[0]} x {size[1]}")
    print(f"Reprojection RMS = {rms:.3f} px")
    print(f"Calibration saved in {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--images", type=Path,
                        default=Path(__file__).resolve().parent / "calibration images")
    parser.add_argument("--output", type=Path, default=Path("camera_data2"))
    args = parser.parse_args()
    try:
        calibrate(args.images, args.output)
    except (ValueError, OSError, cv2.error) as error:
        parser.error(str(error))
