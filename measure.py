"""Segment dark cracks in cropped images and report pixel-domain measurements."""
import argparse
import csv
import math
from pathlib import Path

import cv2
import numpy as np


def segment(gray: np.ndarray, min_pixels: int = 25) -> np.ndarray:
    """Return a binary mask of dark regions, filtering small connected components."""
    if gray.ndim != 2 or gray.dtype != np.uint8 or gray.size == 0:
        raise ValueError("Expected a nonempty 8-bit grayscale image")
    if min_pixels < 1:
        raise ValueError("min_pixels must be positive")
    if gray.min() == gray.max():
        return np.zeros_like(gray)
    _, binary = cv2.threshold(gray, 0, 255, cv2.THRESH_BINARY_INV | cv2.THRESH_OTSU)
    _, labels, stats, _ = cv2.connectedComponentsWithStats(binary, connectivity=8)
    keep = stats[:, cv2.CC_STAT_AREA] >= min_pixels
    keep[0] = False  # Background is always label zero.
    return keep[labels].astype(np.uint8) * 255


def measure(mask: np.ndarray, mm_per_pixel: float | None = None) -> dict:
    """Count foreground pixels and sum closed boundaries, including hole boundaries."""
    contours, _ = cv2.findContours(mask, cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE)
    area = cv2.countNonZero(mask)
    row = {
        "area_px2": area,
        "coverage_pct": round(100 * area / mask.size, 3),
        "boundary_px": round(sum(cv2.arcLength(c, True) for c in contours), 2),
    }
    if mm_per_pixel is not None:
        if not math.isfinite(mm_per_pixel) or mm_per_pixel <= 0:
            raise ValueError("Scale must be finite and positive")
        row["area_mm2"] = round(area * mm_per_pixel**2, 4)
    return row


def process(path: Path, output: Path, min_pixels=25, mm_per_pixel=None) -> dict:
    image = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if image is None:
        raise ValueError(f"Unable to read {path}")
    mask = segment(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), min_pixels)
    row = {"image": path.name, **measure(mask, mm_per_pixel)}
    overlay = image.copy()
    contours, _ = cv2.findContours(mask, cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE)
    cv2.drawContours(overlay, contours, -1, (70, 240, 60), 1, cv2.LINE_AA)
    output.mkdir(parents=True, exist_ok=True)
    for kind, pixels in (("mask", mask), ("overlay", overlay)):
        dest = output / f"{path.name}.{kind}.png"
        if not cv2.imwrite(str(dest), pixels):
            raise OSError(f"Could not save {dest}")
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", nargs="?", type=Path, default=Path("images"),
                        help="One crop or a directory of JPEG/PNG crops")
    parser.add_argument("--output", type=Path, default=Path("outputs/cracks"))
    parser.add_argument("--min-pixels", type=int, default=25)
    parser.add_argument("--mm-per-pixel", type=float,
                        help="Known uniform scale for rectified, planar crops only")
    args = parser.parse_args()
    if args.input.is_dir():
        paths = sorted(p for p in args.input.iterdir()
                       if p.is_file() and p.suffix.lower() in {".png", ".jpg", ".jpeg"})
    else:
        paths = [args.input] if args.input.is_file() else []
    if not paths:
        parser.error(f"No images found in {args.input}")
    if any(p.parent.resolve() == args.output.resolve() for p in paths):
        parser.error("Choose an output directory separate from the inputs")
    try:
        rows = [process(p, args.output, args.min_pixels, args.mm_per_pixel) for p in paths]
        report = args.output / "measurements.csv"
        with report.open("w", newline="", encoding="utf-8") as stream:
            writer = csv.DictWriter(stream, fieldnames=rows[0].keys())
            writer.writeheader()
            writer.writerows(rows)
    except (ValueError, OSError, cv2.error) as exc:
        parser.error(str(exc))
    print(f"Processed {len(rows)} image(s). Saved {report}")


if __name__ == "__main__":
    main()
