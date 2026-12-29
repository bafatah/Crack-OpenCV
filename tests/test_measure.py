"""Synthetic ground truth and regression checks for the included examples."""
import tempfile
import unittest
from pathlib import Path

import cv2
import numpy as np

from measure import measure, process, segment


class CrackTests(unittest.TestCase):
    def test_recovers_bar_and_discards_isolated_noise(self):
        image = np.full((64, 64), 220, np.uint8)
        image[5:45, 21:24] = 20
        image[54, 10] = 20
        mask = segment(image)
        self.assertEqual(cv2.countNonZero(mask), 120)
        self.assertEqual(mask[54, 10], 0)
        self.assertNotIn("area_mm2", measure(mask))

    def test_calibrated_area_scales_quadratically(self):
        mask = np.full((4, 10), 255, np.uint8)
        self.assertEqual(measure(mask, 0.5)["area_mm2"], 10)
        self.assertEqual(measure(mask, 1.0)["area_mm2"], 40)

    def test_hole_is_excluded_from_area(self):
        mask = np.full((10, 10), 255, np.uint8)
        mask[3:7, 3:7] = 0
        self.assertEqual(measure(mask)["area_px2"], 84)

    def test_rejects_invalid_scales(self):
        mask = np.zeros((8, 8), np.uint8)
        for scale in (0, -1, float("nan"), float("inf")):
            with self.subTest(scale=scale), self.assertRaises(ValueError):
                measure(mask, scale)

    def test_uniform_crop_has_no_detectable_contrast(self):
        for level in (0, 127, 255):
            self.assertFalse(segment(np.full((12, 12), level, np.uint8)).any())

    def test_example_and_output_files(self):
        sample = Path(__file__).resolve().parents[1] / "images/00001.jpg"
        with tempfile.TemporaryDirectory() as folder:
            result = process(sample, Path(folder))
            self.assertEqual(result["area_px2"], 3350)
            for kind in ("mask", "overlay"):
                file = Path(folder) / f"{sample.name}.{kind}.png"
                self.assertEqual(cv2.imread(str(file)).shape[:2], (227, 227))


if __name__ == "__main__":
    unittest.main()
