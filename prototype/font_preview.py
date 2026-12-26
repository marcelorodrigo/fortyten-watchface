"""PROTOTYPE — font look for the Forty Ten big time digits.

Question: which digit style reads best as the big HH:MM on the Instinct 2's
176x176, 1-bit, semi-octagon MIP screen?

Renders the real layout (date + weather top-left, big time centre, battery and
sunrise bottom, steps in the 62 px sub-window) at 1x in 1-bit, once per variant.
Fonts stand in for the final hand-authored 1-bit BMFont glyphs.

Fonts come from macOS (`SF Compact Rounded`, `DIN …`) and Google Fonts under OFL
(`prototype/fonts/`, downloaded for shape comparison only — no TTF ships).
Run:  python3 prototype/font_preview.py
Out:  prototype/out/variant-<name>.png  (actual size, 1-bit)
      prototype/out/sheet.png           (A/B/C at 3x)
      prototype/out/sheet-modern.png    (D/E/F at 3x)
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

W = H = 176
OUT = Path(__file__).parent / "out"

SMALL = "/System/Library/Fonts/Supplemental/DIN Condensed Bold.ttf"
SMALL_B = "/System/Library/Fonts/Supplemental/DIN Alternate Bold.ttf"
FONTS_DIR = Path(__file__).parent / "fonts"
FONTS = {
    "A-condensed": ("/System/Library/Fonts/Supplemental/DIN Condensed Bold.ttf", None),
    "B-chunky": ("/System/Library/Fonts/Supplemental/DIN Alternate Bold.ttf", None),
    "C-rounded": ("/System/Library/Fonts/SFCompactRounded.ttf", "Heavy"),
    "D-quicksand": (str(FONTS_DIR / "Quicksand[wght].ttf"), "Bold"),
    "E-nunito": (str(FONTS_DIR / "Nunito[wght].ttf"), "ExtraBold"),
    "F-fredoka": (str(FONTS_DIR / "Fredoka[wdth,wght].ttf"), "Bold"),
}
GROUPS = {
    "sheet.png": ["A-condensed", "B-chunky", "C-rounded"],
    "sheet-modern.png": ["D-quicksand", "E-nunito", "F-fredoka"],
}


def octagon_mask() -> Image.Image:
    m = 40
    poly = [(m, 0), (W - m, 0), (W, m), (W, H - m), (W - m, H), (m, H), (0, H - m), (0, m)]
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).polygon(poly, fill=255)
    return mask


def fit_time(font_path: str, variation, text: str, max_w: int = 100, target_h: int = 52) -> ImageFont.FreeTypeFont:
    for size in range(120, 10, -2):
        f = ImageFont.truetype(font_path, size)
        if variation:
            f.set_variation_by_name(variation)
        left, top, right, bottom = f.getbbox(text)
        if right - left <= max_w and bottom - top <= target_h + 4:
            return f
    return ImageFont.truetype(font_path, 12)


def draw_weather(d: ImageDraw.ImageDraw, x: int, y: int, ink: int) -> None:
    # sun + cloud pictogram, 20 px tall
    d.ellipse((x, y, x + 10, y + 10), outline=ink, width=2)
    for dx, dy in ((5, -3), (5, 12), (-3, 5), (12, 5)):
        d.line((x + 5 + dx, y + 5 + dy, x + 5 + dx, y + 5 + dy), fill=ink, width=1)
    d.rectangle((x + 7, y + 8, x + 19, y + 16), outline=ink, width=2)


def draw_battery(d: ImageDraw.ImageDraw, x: int, y: int, ink: int, level: float) -> None:
    d.rectangle((x, y, x + 20, y + 10), outline=ink, width=2)
    d.rectangle((x + 21, y + 3, x + 23, y + 7), fill=ink)
    inner = int((20 - 4) * level)
    if inner > 0:
        d.rectangle((x + 2, y + 2, x + 2 + inner, y + 8), fill=ink)


def draw_sunrise(d: ImageDraw.ImageDraw, x: int, y: int, ink: int) -> None:
    d.arc((x, y, x + 14, y + 14), 180, 360, fill=ink, width=2)
    d.line((x - 2, y + 14, x + 16, y + 14), fill=ink, width=2)
    for dx in (2, 7, 12):
        d.line((x + dx, y - 4, x + dx, y - 1), fill=ink, width=2)


def draw_steps_subwindow(d: ImageDraw.ImageDraw, ink: int) -> None:
    cx, cy, r = 144, 31, 31
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=ink, width=2)
    for row in range(3):
        for col in range(6):
            px = cx - 22 + col * 8
            py = cy - 18 + row * 6
            d.rectangle((px, py, px + 2, py + 2), fill=ink)
    f = ImageFont.truetype(SMALL_B, 18)
    d.text((cx, cy + 12), "3261", font=f, fill=ink, anchor="mm")


def render(font_path: str, variation) -> Image.Image:
    ink, bg = 255, 0
    img = Image.new("L", (W, H), bg)
    d = ImageDraw.Draw(img)
    small_b = ImageFont.truetype(SMALL_B, 18)

    # top-left: date + rule + weather/temp
    d.text((12, 34), "WE 24.12", font=small_b, fill=ink, anchor="lm")
    d.line((12, 46, 92, 46), fill=ink, width=2)
    draw_weather(d, 12, 56, ink)
    d.text((36, 66), "-2°C", font=small_b, fill=ink, anchor="lm")

    # centre: big time
    big = fit_time(font_path, variation, "21:57")
    d.text((88, 108), "21:57", font=big, fill=ink, anchor="mm")

    # bottom row: battery days, sunrise time
    draw_battery(d, 12, 146, ink, 0.8)
    d.text((46, 151), "38d", font=small_b, fill=ink, anchor="lm")
    draw_sunrise(d, 100, 143, ink)
    d.text((162, 151), "07:36", font=small_b, fill=ink, anchor="rm")

    draw_steps_subwindow(d, ink)

    # 1-bit threshold, then apply semi-octagon mask (black outside)
    img = img.point(lambda p: 255 if p >= 128 else 0, mode="1")
    mask = octagon_mask().point(lambda p: 255 if p == 255 else 0, mode="1")
    img = Image.composite(img, Image.new("1", (W, H), 0), mask)
    return img.convert("RGB")


def write_sheet(tiles: list, filename: str) -> None:
    scale = 3
    pad = 16
    sheet = Image.new("RGB", (len(tiles) * (W * scale + pad) + pad, H * scale + pad * 2 + 24), (40, 40, 40))
    sd = ImageDraw.Draw(sheet)
    label = ImageFont.truetype(SMALL, 22)
    for i, (name, im) in enumerate(tiles):
        x = pad + i * (W * scale + pad)
        sheet.paste(im.resize((W * scale, H * scale), Image.NEAREST), (x, pad))
        sd.text((x + (W * scale) // 2, H * scale + pad + 10), name, font=label, fill=(230, 230, 230), anchor="mm")
    sheet.save(OUT / filename)
    print(f"  wrote {OUT / filename}")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    print("PROTOTYPE: font variants for the Forty Ten big time digits")
    rendered = {}
    for name, (path, variation) in FONTS.items():
        im = render(path, variation)
        out = OUT / f"variant-{name}.png"
        im.resize((W, H), Image.NEAREST).save(out)
        rendered[name] = im
        print(f"  wrote {out}")

    for filename, names in GROUPS.items():
        write_sheet([(n, rendered[n]) for n in names], filename)


if __name__ == "__main__":
    main()
