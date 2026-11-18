#!/usr/bin/env python3
"""Generate KEBAB launcher artwork from one geometric definition.

Run from the project root:  python3 tool/generate_icons.py

The mark is a cobalt field with a white geometric K built from three bars, so
it stays legible from 20 px to 1024 px without a font dependency. Outputs:
Android legacy icons, Android adaptive foregrounds, the iOS AppIcon set, and a
rounded Linux/desktop icon.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
COBALT = (36, 79, 196, 255)  # DESIGN.md primary #244FC4
WHITE = (255, 255, 255, 255)
SUPERSAMPLE = 4

# Mark geometry on a 1024 canvas, centred. A K: vertical stem on the left,
# two arms meeting at the stem's midpoint and opening to the right.
STEM = (300, 250, 400, 774)
CROTCH = (380, 512)
UPPER_TIP = (724, 268)
LOWER_TIP = (724, 756)
ARM_THICKNESS = 108


def arm(start: tuple[float, float], end: tuple[float, float]) -> list[tuple[float, float]]:
    """A flat-capped bar from start to end, `ARM_THICKNESS` wide."""
    dx, dy = end[0] - start[0], end[1] - start[1]
    length = (dx * dx + dy * dy) ** 0.5
    nx, ny = -dy / length * ARM_THICKNESS / 2, dx / length * ARM_THICKNESS / 2
    return [
        (start[0] + nx, start[1] + ny),
        (end[0] + nx, end[1] + ny),
        (end[0] - nx, end[1] - ny),
        (start[0] - nx, start[1] - ny),
    ]


UPPER_ARM = arm(CROTCH, UPPER_TIP)
LOWER_ARM = arm(CROTCH, LOWER_TIP)


def draw_mark(size: int, scale: float, background) -> Image.Image:
    """Render the mark at `scale` of the canvas, centred, on `background`."""
    canvas = size * SUPERSAMPLE
    image = Image.new("RGBA", (canvas, canvas), background)
    draw = ImageDraw.Draw(image)

    mark_side = canvas * scale
    offset = (canvas - mark_side) / 2
    unit = mark_side / 1024

    def point(x: float, y: float) -> tuple[float, float]:
        return offset + x * unit, offset + y * unit

    def box(rect) -> tuple[float, float, float, float]:
        x0, y0, x1, y1 = rect
        return (*point(x0, y0), *point(x1, y1))

    draw.rectangle(box(STEM), fill=WHITE)
    draw.polygon([point(*p) for p in UPPER_ARM], fill=WHITE)
    draw.polygon([point(*p) for p in LOWER_ARM], fill=WHITE)

    return image.resize((size, size), Image.LANCZOS)


def save(image: Image.Image, path: Path, *, rounded: bool = False) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if rounded:
        radius = image.width * 0.2
        mask = Image.new("L", (image.width * SUPERSAMPLE, image.height * SUPERSAMPLE), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, mask.width - 1, mask.height - 1),
            radius=radius * SUPERSAMPLE,
            fill=255,
        )
        mask = mask.resize(image.size, Image.LANCZOS)
        image = image.copy()
        image.putalpha(mask)
    image.save(path)


def main() -> None:
    android = ROOT / "android/app/src/main/res"

    # Legacy launcher icons: full-bleed cobalt, masked by the launcher.
    for density, px in {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }.items():
        save(draw_mark(px, 0.62, COBALT), android / f"mipmap-{density}/ic_launcher.png")

    # Adaptive icons: 108 dp canvas, artwork inside the 66 dp safe zone.
    for density, px in {
        "mdpi": 108,
        "hdpi": 162,
        "xhdpi": 216,
        "xxhdpi": 324,
        "xxxhdpi": 432,
    }.items():
        save(
            draw_mark(px, 0.42, (0, 0, 0, 0)),
            android / f"mipmap-{density}/ic_launcher_foreground.png",
        )

    adaptive = android / "mipmap-anydpi-v26/ic_launcher.xml"
    adaptive.parent.mkdir(parents=True, exist_ok=True)
    adaptive.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n"
    )

    colors = android / "values/colors.xml"
    colors.parent.mkdir(parents=True, exist_ok=True)
    colors.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="ic_launcher_background">#244FC4</color>\n'
        "</resources>\n"
    )

    # iOS rejects alpha in App Store icons, so flatten onto cobalt.
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    master = draw_mark(1024, 0.62, COBALT).convert("RGB")
    master.save(ios / "Icon-App-1024x1024@1x.png")
    for size in (20, 29, 40, 60, 76, 83.5):
        for scale in (1, 2, 3):
            px = round(size * scale)
            name = f"Icon-App-{size:g}x{size:g}@{scale}x.png"
            if (ios / name).exists():
                draw_mark(px, 0.62, COBALT).convert("RGB").save(ios / name)

    # Desktop icon for the Linux hand-in package.
    save(draw_mark(512, 0.62, COBALT), ROOT / "linux/assets/kebab.png", rounded=True)
    print("icons generated")


if __name__ == "__main__":
    main()
