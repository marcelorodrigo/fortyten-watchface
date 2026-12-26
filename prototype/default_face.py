"""PROTOTYPE — the default Forty Ten screen.

Question: what does the face look like out of the box, before any Phone
Settings? Six Slots, six default Fields, time in the winning Quicksand Bold
digit shapes (variant D), drawn at 1-bit on the 176x176 Instinct 2 screen.

Run:  python3 prototype/default_face.py
Out:  prototype/out/default-face.png      (1:1, what the watch would show)
      prototype/out/default-face-x3.png   (3x, with Field labels)
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from PIL import Image, ImageDraw, ImageFont

from font_preview import FONTS, H, OUT, SMALL, W, render

LABELS = [
    ("top-left line 1", "Date", "WE 24.12"),
    ("top-left line 2", "Weather", "icon + -2°C"),
    ("centre", "Time", "21:57 (Quicksand Bold, custom 1-bit BMFont)"),
    ("bottom-left", "Battery", "icon + 38d (battery days)"),
    ("bottom-right", "Sunrise", "icon + 07:36"),
    ("top-right sub-window", "Steps", "3261"),
]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    path, variation = FONTS["D-quicksand"]
    face = render(path, variation)
    face.save(OUT / "default-face.png")
    print(f"  wrote {OUT / 'default-face.png'}")

    scale = 3
    pad = 24
    panel_w = 460
    canvas = Image.new("RGB", (W * scale + panel_w + pad * 3, H * scale + pad * 2), (18, 18, 18))
    canvas.paste(face.resize((W * scale, H * scale), Image.NEAREST), (pad, pad))
    d = ImageDraw.Draw(canvas)
    title = ImageFont.truetype(SMALL, 26)
    label = ImageFont.truetype(SMALL, 20)
    small = ImageFont.truetype(SMALL, 17)
    x = pad * 2 + W * scale
    y = pad
    d.text((x, y), "Forty Ten — default state", font=title, fill=(240, 240, 240))
    y += 46
    for slot, field, value in LABELS:
        d.text((x, y), f"{slot}: {field}", font=label, fill=(255, 255, 255))
        y += 22
        d.text((x, y), value, font=small, fill=(170, 170, 170))
        y += 34
    d.text((x, y + 8), "Every Slot is switchable in Phone Settings;\nthis is the out-of-the-box Field set.",
           font=small, fill=(150, 150, 150))
    canvas.save(OUT / "default-face-x3.png")
    print(f"  wrote {OUT / 'default-face-x3.png'}")


if __name__ == "__main__":
    main()
