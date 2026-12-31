# usage: python scripts/contact_sheet.py <dir> [per_sheet=16] [cols=8]
# Lays the <dir>/x_<frame>.jpg stills out in frame order on sheet1.jpg, sheet2.jpg, ... (270 x 480 tiles, numbered).
import argparse, glob, os, re

ap = argparse.ArgumentParser(
    description="Lay <dir>/x_<frame>.jpg stills out in frame order on numbered 270x480 contact sheets "
                "(sheet1.jpg, sheet2.jpg, ...).",
    epilog="example: python scripts/contact_sheet.py out/stills 16 8")
ap.add_argument("dir", help="folder containing x_<frame>.jpg stills")
ap.add_argument("per_sheet", nargs="?", type=int, default=16, help="stills per sheet (default: %(default)s)")
ap.add_argument("cols", nargs="?", type=int, default=8, help="columns per sheet (default: %(default)s)")
args = ap.parse_args()

from PIL import Image, ImageDraw

d, per, cols = args.dir, args.per_sheet, args.cols
frame = lambda p: int(re.findall(r"(\d+)\.jpg$", p)[0])
fs = sorted(glob.glob(os.path.join(d, "x_*.jpg")), key=frame)
W, H = 270, 480
for part in range((len(fs) + per - 1) // per):
    sel = fs[part * per:(part + 1) * per]
    rows = (len(sel) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * W, rows * H), "black")
    for i, f in enumerate(sel):
        im = Image.open(f).convert("RGB").resize((W, H))
        g = ImageDraw.Draw(im)
        g.rectangle([0, 0, 84, 18], fill="black")
        g.text((3, 3), "%d: f%d" % (part * per + i + 1, frame(f)), fill="white")
        sheet.paste(im, ((i % cols) * W, (i // cols) * H))
    sheet.save(os.path.join(d, "sheet%d.jpg" % (part + 1)), quality=85)
print("sheets:", (len(fs) + per - 1) // per)
