"""Generates light and dark platform icons from assets/icon/app_icon.png.

The dark icon keeps the mascot and blocks, and replaces the blue-purple
backdrop with the app's night gradient. iOS needs an opaque icon.
"""
import json
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIGHT_FLATTEN = (124, 108, 245)
DARK_FLATTEN = (26, 22, 68)


def darken(src):
    """Recolor backdrop pixels. Character pixels stay as they are."""
    w, h = src.size
    px = src.load()
    out = Image.new("RGBA", (w, h))
    dst = out.load()
    for y in range(h):
        t = y / (h - 1)
        for x in range(w):
            r, g, b, a = px[x, y]
            u = x / (w - 1)
            nr = 22 + 18 * u + 8 * t
            ng = 28 + 6 * (1 - u) - 8 * t
            nb = 92 - 22 * u - 18 * t
            lead = b - max(r, g)
            if lead <= 8:
                m = 0.0
            elif lead >= 36:
                m = 1.0
            else:
                m = (lead - 8) / 28
            rr = int(r * (1 - m) + (nr * 0.78 + r * 0.22) * m)
            gg = int(g * (1 - m) + (ng * 0.78 + g * 0.22) * m)
            bb = int(b * (1 - m) + (nb * 0.82 + b * 0.18) * m)
            dst[x, y] = (
                max(0, min(255, rr)),
                max(0, min(255, gg)),
                max(0, min(255, bb)),
                a,
            )
    return out


def save(img, path, flatten=None):
    if flatten is not None:
        bg = Image.new("RGB", img.size, flatten)
        bg.paste(img, mask=img.split()[-1])
        img = bg
    dest = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    img.save(dest)


def maskable(src, px):
    bg = src.resize((px, px), Image.LANCZOS)
    art = src.resize((int(px * 0.78),) * 2, Image.LANCZOS)
    off = (px - art.width) // 2
    bg.paste(art, (off, off), art)
    return bg


def main():
    light = Image.open(os.path.join(ROOT, "assets/icon/app_icon.png")).convert("RGBA")
    dark = darken(light)
    dark.save(os.path.join(ROOT, "assets/icon/app_icon_dark.png"))

    def sized(img, n):
        return img.resize((n, n), Image.LANCZOS)

    iconset = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    contents_path = os.path.join(ROOT, iconset, "Contents.json")
    with open(contents_path) as f:
        contents = json.load(f)
    light_images = [e for e in contents["images"] if "appearances" not in e]
    dark_images = []
    for e in light_images:
        size = float(e["size"].split("x")[0])
        scale = int(e["scale"][0])
        px = round(size * scale)
        save(sized(light, px), f"{iconset}/{e['filename']}", flatten=LIGHT_FLATTEN)
        dark_name = e["filename"].replace(".png", "-dark.png")
        save(sized(dark, px), f"{iconset}/{dark_name}", flatten=DARK_FLATTEN)
        dark_images.append({
            **e,
            "filename": dark_name,
            "appearances": [{"appearance": "luminosity", "value": "dark"}],
        })
    contents["images"] = light_images + dark_images
    with open(contents_path, "w") as f:
        json.dump(contents, f, indent=2)
        f.write("\n")

    for name, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(sized(light, px), f"android/app/src/main/res/mipmap-{name}/ic_launcher.png")
        save(sized(dark, px), f"android/app/src/main/res/mipmap-night-{name}/ic_launcher.png")

    save(sized(light, 32), "web/favicon.png")
    save(sized(dark, 32), "web/favicon-dark.png")
    for px in (192, 512):
        save(sized(light, px), f"web/icons/Icon-{px}.png")
        save(sized(dark, px), f"web/icons/Icon-{px}-dark.png")
        save(maskable(light, px), f"web/icons/Icon-maskable-{px}.png")
        save(maskable(dark, px), f"web/icons/Icon-maskable-{px}-dark.png")


if __name__ == "__main__":
    main()
