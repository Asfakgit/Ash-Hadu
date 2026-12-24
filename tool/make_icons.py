"""Makes every icon and store graphic from tool/logo.png. Run from the project
folder:

    python3 tool/make_icons.py

Needs Pillow. The positions below are pixels in logo.png; if you replace the
logo, change them to match.
"""

import json
import pathlib

from PIL import Image, ImageDraw, ImageFont

BLACK, CREAM = (5, 5, 6), (250, 245, 233)
RES = pathlib.Path("android/app/src/main/res")
IOS = pathlib.Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")

# The drawing without its dark tile, and the smallest circle around it.
DRAWING = (205, 148, 1115, 991)
CIRCLE = (640, 627, 545)  # x, y, radius

# The thin arch, left out where the logo is tiny and in one colour.
ARCH = ((200, 140, 1115, 345), (200, 345, 480, 445), (200, 445, 350, 760), (715, 345, 917, 380))

DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def cut_out():
    """The gold drawing on transparency. Over black it looks as in the file."""
    logo = Image.open("tool/logo.png").convert("RGB")
    clear = Image.new("RGBA", logo.size, (0, 0, 0, 0))
    source, target = logo.load(), clear.load()
    for y in range(DRAWING[1], DRAWING[3]):
        for x in range(DRAWING[0], DRAWING[2]):
            pixel = source[x, y]
            alpha = min(1, max(0, (max(pixel) - 16) / 90))
            if alpha:
                target[x, y] = tuple(min(255, round(c / alpha)) for c in pixel) + (round(alpha * 255),)
    return clear


LOGO = cut_out()


def crop(image, cx, cy, side):
    """A square around a point; it may reach outside the picture."""
    left, top = round(cx - side / 2), round(cy - side / 2)
    out = Image.new("RGBA", (round(side),) * 2, (0, 0, 0, 0))
    out.paste(image, (-left, -top))
    return out


def tight(margin):
    """The drawing in the middle of a square, with [margin] around it."""
    x1, y1, x2, y2 = DRAWING
    return crop(LOGO, (x1 + x2) / 2, (y1 + y2) / 2, (x2 - x1) * (1 + 2 * margin))


def in_circle(share):
    """The drawing fitted in a circle that takes [share] of the width."""
    x, y, r = CIRCLE
    return crop(LOGO, x, y, 2 * r / share)


def sized(image, size):
    return image.resize((round(size),) * 2, Image.LANCZOS)


def on_black(image, size):
    out = Image.new("RGB", image.size, BLACK)
    out.paste(image, (0, 0), image)
    return sized(out, size)


def one_colour(image):
    """White with the drawing's shape, for icons that Android colours itself."""
    alpha = image.getchannel("A").point(lambda a: min(255, round(a * 1.2)))
    white = Image.new("RGBA", image.size, (255, 255, 255, 0))
    white.putalpha(alpha)
    return white


def android():
    # Of the 108 units of an adaptive icon, a circle of 72 is always visible.
    adaptive = in_circle(69 / 108)
    single = one_colour(adaptive)
    bare = LOGO.copy()
    for box in ARCH:
        bare.paste((0, 0, 0, 0), box)
    notification = one_colour(crop(bare, 660, 667, 890))
    for name, scale in DENSITIES.items():
        folder = RES / f"drawable-{name}"
        folder.mkdir(exist_ok=True)
        sized(adaptive, 108 * scale).save(folder / "ic_launcher_foreground.png")
        sized(single, 108 * scale).save(folder / "ic_launcher_monochrome.png")
        sized(notification, 24 * scale).save(folder / "ic_notification.png")
        tile = on_black(tight(0.14), 192 * 4).convert("RGBA")
        mask = Image.new("L", tile.size, 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, 767, 767), 154, fill=255)
        tile.putalpha(mask)
        sized(tile, 48 * scale).save(RES / f"mipmap-{name}/ic_launcher.png")


def ios():
    for image in json.loads((IOS / "Contents.json").read_text())["images"]:
        points = float(image["size"].split("x")[0])
        size = round(points * int(image["scale"][0]))
        on_black(tight(0.14), size).save(IOS / image["filename"])  # Apple refuses transparency
    for scale in (1, 2, 3):
        name = "LaunchImage.png" if scale == 1 else f"LaunchImage@{scale}x.png"
        sized(tight(0), 168 * scale).save(IOS.parent / "LaunchImage.imageset" / name)


def web():
    on_black(tight(0.03), 64).save("web/favicon.png")
    for size in (192, 512):
        on_black(tight(0.14), size).save(f"web/icons/Icon-{size}.png")
        # Browsers may cut a maskable icon to a circle of 80%.
        on_black(in_circle(0.78), size).save(f"web/icons/Icon-maskable-{size}.png")


def app():
    sized(tight(0), 384).save("assets/images/logo.png", optimize=True)


def store():
    on_black(tight(0.14), 512).convert("RGBA").save("store/icon-512.png")
    banner = Image.new("RGB", (2048, 1000), BLACK)
    logo = sized(tight(0), 720)
    banner.paste(logo, (190, 140), logo)
    font = ImageFont.truetype("assets/fonts/Amiri-Bold.ttf", 210)
    ImageDraw.Draw(banner).text((1020, 520), "Ash Hadu", font=font, fill=CREAM, anchor="lm")
    banner.resize((1024, 500), Image.LANCZOS).save("store/feature-1024x500.png")


android()
ios()
web()
app()
store()
