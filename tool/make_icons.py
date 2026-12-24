"""Draws the app icon and store graphics. Run from the project folder:

    python3 tool/make_icons.py

Needs Pillow. Change the shape or colours here and run it again to update every
size for Android, iOS, the website and the Play Store.
"""

import json
import math
import pathlib

from PIL import Image, ImageDraw, ImageFont

GREEN, GOLD, CREAM = (20, 82, 61), (198, 164, 92), (250, 245, 233)
RES = pathlib.Path("android/app/src/main/res")
IOS = pathlib.Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
SCALE = 4  # drawn larger, then reduced, for smooth edges

# In the 108-unit square of an Android adaptive icon, whose middle 66 units are
# always visible: a crescent (one circle cut out of another) and a star.
OUTER, INNER, STAR = (54, 54, 23), (62.5, 54, 18.5), (68.5, 54, 8.5)


def crossing():
    """Where the two circles meet: x, and the distance above the middle."""
    (x1, y, r1), (x2, _, r2) = OUTER, INNER
    d = x2 - x1
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    return x1 + a, math.sqrt(r1 * r1 - a * a)


def star():
    x, y, r = STAR
    inner = r * math.cos(math.pi / 4) / math.cos(math.pi / 8)
    return [
        (
            x + (r if i % 2 == 0 else inner) * math.cos(i * math.pi / 8),
            y + (r if i % 2 == 0 else inner) * math.sin(i * math.pi / 8),
        )
        for i in range(16)
    ]


def draw_emblem(image, cx, cy, unit, color=GOLD):
    """Draws the crescent and star; [unit] is the size of one icon unit."""
    mask = Image.new("L", image.size, 0)
    d = ImageDraw.Draw(mask)
    for (x, y, r), value in ((OUTER, 255), (INNER, 0)):
        px, py, pr = cx + (x - 54) * unit, cy + (y - 54) * unit, r * unit
        d.ellipse((px - pr, py - pr, px + pr, py + pr), fill=value)
    d.polygon([(cx + (x - 54) * unit, cy + (y - 54) * unit) for x, y in star()], fill=255)
    image.paste(Image.new("RGB", image.size, color), (0, 0), mask)


def draw_pattern(image, cell):
    """The faint star lattice used in the app."""
    layer = Image.new("RGB", image.size, GREEN)
    d = ImageDraw.Draw(layer)
    outer = cell / 2
    inner = outer * math.cos(math.pi / 4) / math.cos(math.pi / 8)
    for j in range(int(image.height / cell) + 2):
        for i in range(int(image.width / cell) + 2):
            points = [
                (
                    i * cell + (outer if k % 2 == 0 else inner) * math.cos(k * math.pi / 8),
                    j * cell + (outer if k % 2 == 0 else inner) * math.sin(k * math.pi / 8),
                )
                for k in range(16)
            ]
            d.line(points + points[:1], fill=GOLD, width=max(1, round(cell / 60)))
    image.paste(Image.blend(image, layer, 0.18))


def square(size):
    big = Image.new("RGB", (size * SCALE,) * 2, GREEN)
    draw_emblem(big, big.width / 2, big.height / 2, big.width / 72)
    return big.resize((size, size), Image.LANCZOS)


def android():
    x, h = crossing()
    y, r1, r2 = OUTER[1], OUTER[2], INNER[2]
    path = (
        f"M{x:.2f},{y - h:.2f}A{r1},{r1} 0,1 0,{x:.2f} {y + h:.2f}"
        f"A{r2},{r2} 0,1 1,{x:.2f} {y - h:.2f}Z"
        "M" + "L".join(f"{a:.2f},{b:.2f}" for a, b in star()) + "Z"
    )
    header = "<!-- Made by tool/make_icons.py -->\n"
    (RES / "drawable/ic_launcher_foreground.xml").write_text(
        header
        + '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        '    android:width="108dp"\n    android:height="108dp"\n'
        '    android:viewportWidth="108"\n    android:viewportHeight="108">\n'
        f'    <path\n        android:fillColor="#{"%02X%02X%02X" % GOLD}"\n'
        f'        android:pathData="{path}" />\n</vector>\n'
    )
    adaptive = RES / "mipmap-anydpi-v26"
    adaptive.mkdir(exist_ok=True)
    (adaptive / "ic_launcher.xml").write_text(
        header
        + '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/brand_green" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n"
    )
    for folder, size in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
        big = square(size * SCALE)
        mask = Image.new("L", big.size, 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, big.width - 1, big.height - 1), big.width * 0.2, fill=255)
        big.putalpha(mask)
        big.resize((size, size), Image.LANCZOS).save(RES / f"mipmap-{folder}/ic_launcher.png")


def ios():
    for image in json.loads((IOS / "Contents.json").read_text())["images"]:
        points = float(image["size"].split("x")[0])
        size = round(points * int(image["scale"][0]))
        square(size).save(IOS / image["filename"])  # no transparency: Apple refuses it


def store():
    square(512).convert("RGBA").save("store/icon-512.png")
    banner = Image.new("RGB", (1024 * 2, 500 * 2), GREEN)
    draw_pattern(banner, 160)
    draw_emblem(banner, 500, 500, 12)
    font = ImageFont.truetype("assets/fonts/Amiri-Bold.ttf", 260)
    ImageDraw.Draw(banner).text((860, 500), "Ashhadu", font=font, fill=CREAM, anchor="lm")
    banner.resize((1024, 500), Image.LANCZOS).save("store/feature-1024x500.png")


def web():
    square(32).save("web/favicon.png")
    for size in (192, 512):
        square(size).save(f"web/icons/Icon-{size}.png")
        # Browsers may cut a maskable icon to a circle, so it is drawn smaller.
        big = Image.new("RGB", (size * SCALE,) * 2, GREEN)
        draw_emblem(big, big.width / 2, big.height / 2, big.width / 96)
        big.resize((size, size), Image.LANCZOS).save(f"web/icons/Icon-maskable-{size}.png")


android()
ios()
store()
web()
