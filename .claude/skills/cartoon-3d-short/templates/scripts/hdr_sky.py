# usage: python scripts/court/hdr_sky.py <in.hdr> <out.jpg> [exposure=1.0] [rows=0.5]
# Decodes a Radiance RGBE (.hdr, RLE scanlines), keeps the top `rows` fraction (the sky above the horizon), applies a
# soft filmic curve and writes an sRGB JPG for the background sky dome (lighting still comes from the small .hdr).
import argparse

parser = argparse.ArgumentParser(
    description="Convert the top of a Radiance HDR image to a tone-mapped JPEG sky.",
    epilog="Example: python hdr_sky.py source.hdr sky.jpg 1.0 0.5",
)
parser.add_argument("src", help="input Radiance HDR image")
parser.add_argument("dst", help="output JPEG")
parser.add_argument("exposure", nargs="?", type=float, default=1.0, help="exposure (default: %(default)s)")
parser.add_argument("rows", nargs="?", type=float, default=0.5, help="top fraction to keep (default: %(default)s)")
args = parser.parse_args()

import numpy as np
from PIL import Image
src, dst = args.src, args.dst
expo, keep = args.exposure, args.rows
b = open(src, "rb").read()
i = b.index(b"\n\n") + 2
j = b.index(b"\n", i); dims = b[i:j].split(); H, W = int(dims[1]), int(dims[3]); p = j + 1
Hk = int(H * keep)
out = np.zeros((Hk, W, 4), np.uint8)
buf = np.frombuffer(b, np.uint8)
for y in range(Hk):
    assert buf[p] == 2 and buf[p + 1] == 2, "not RLE"
    p += 4
    for c in range(4):
        x = 0; row = out[y, :, c]
        while x < W:
            n = int(buf[p]); p += 1
            if n > 128:
                n -= 128; row[x:x + n] = buf[p]; p += 1
            else:
                row[x:x + n] = buf[p:p + n]; p += n
            x += n
e = out[..., 3].astype(np.int32)
f = np.where(e > 0, np.ldexp(1.0, e - 136), 0.0)[..., None]
rgb = out[..., :3] * f * expo
# AgX-ish soft shoulder, then sRGB
rgb = rgb / (1.0 + rgb * 0.18)
rgb = np.clip(rgb, 0, 1) ** (1 / 2.2)
Image.fromarray((rgb * 255 + 0.5).astype(np.uint8)).save(dst, quality=92)
print(W, H, "->", W, Hk, "max", float(f.max()))
