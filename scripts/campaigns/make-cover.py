"""Turn a cut-out logo (transparent PNG) into a campaign cover: a 1440x1440 square the app can show
in place of the generic "no cover" artwork.

    python3 scripts/campaigns/make-cover.py logo.png campaigns/images/fetes-2026/noel.png

Needs only Pillow. The logo is scaled to fit inside a margin, centred on a dark violet background
with a soft lighter glow behind it (the same look as the other Maxi 80 covers), then the palette is
reduced to 256 colors so the file stays near 1 MB instead of 2-3 MB.
"""

import sys

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1440
MARGIN = 0.04
BASE_COLOR = (14, 9, 26)
LIFT_COLOR = (48, 23, 76)


def make_cover(src_path: str, out_path: str) -> None:
    logo = Image.open(src_path).convert("RGBA")
    box = logo.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    if box is None:
        sys.exit(f"{src_path}: the image is fully transparent")
    logo = logo.crop(box)

    side = round(SIZE * (1 - 2 * MARGIN))
    scale = side / max(logo.size)
    logo = logo.resize(
        (max(1, round(logo.width * scale)), max(1, round(logo.height * scale))),
        Image.LANCZOS,
    )

    canvas = Image.new("RGB", (SIZE, SIZE), BASE_COLOR)
    glow = Image.new("L", (SIZE, SIZE), 0)
    draw = ImageDraw.Draw(glow)
    center = SIZE // 2
    radius = round(SIZE * 0.55)
    steps = 48
    for i in range(steps, 0, -1):
        t = i / steps
        draw.ellipse(
            [center - radius * t, center - radius * t, center + radius * t, center + radius * t],
            fill=round(255 * (1 - t) ** 1.6),
        )
    glow = glow.filter(ImageFilter.GaussianBlur(SIZE * 0.06))
    canvas = Image.composite(Image.new("RGB", (SIZE, SIZE), LIFT_COLOR), canvas, glow)

    canvas.paste(logo, ((SIZE - logo.width) // 2, (SIZE - logo.height) // 2), logo)
    canvas.quantize(colors=256, method=Image.MEDIANCUT, dither=Image.FLOYDSTEINBERG).save(
        out_path, optimize=True
    )
    print("wrote", out_path)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    make_cover(sys.argv[1], sys.argv[2])
