"""Pixel diff of two same-size images for the FX gate: prints JSON {pct, mean}.
pct  = % of pixels where any channel differs by more than 3/255
mean = mean absolute difference over all channels (0-255)"""
import argparse
import json
import sys

parser = argparse.ArgumentParser(
    description="Compare two same-size images and report pixel differences as JSON.",
    epilog="Example: python fx_diff.py before.png after.png",
)
parser.add_argument("a", help="first image")
parser.add_argument("b", help="second image")
args = parser.parse_args()

import numpy as np
from PIL import Image

a = np.asarray(Image.open(args.a).convert("RGB"), dtype=np.int16)
b = np.asarray(Image.open(args.b).convert("RGB"), dtype=np.int16)
if a.shape != b.shape:
    sys.exit(f"size mismatch {a.shape} vs {b.shape}")
d = np.abs(a - b)
print(json.dumps({"pct": float((d.max(axis=2) > 3).mean() * 100), "mean": float(d.mean())}))
