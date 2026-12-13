#!/usr/bin/env python3

import argparse
import hashlib
import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps


RAMP = " .'`^,:;Il!i><~+_-?][}{1)(|/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@$"
FONT_PATHS = (
    "/usr/share/fonts/TTF/CaskaydiaCoveNerdFontMono-SemiBold.ttf",
    "/usr/share/fonts/TTF/CaskaydiaCoveNerdFontMono-Regular.ttf",
    "/usr/share/fonts/Adwaita/AdwaitaMono-Regular.ttf",
    "/usr/share/fonts/TTF/DejaVuSansMono.ttf",
)


def parse_args():
    parser = argparse.ArgumentParser(description="Render an image as edge-aware ASCII art.")
    parser.add_argument("--input", required=True, help="Source image path")
    parser.add_argument("--output", help="Destination PNG path")
    parser.add_argument("--width", type=int, default=1920)
    parser.add_argument("--height", type=int, default=1080)
    parser.add_argument("--density", choices=("low", "medium", "high", "ultra"), default="high")
    parser.add_argument("--color", choices=("truecolor", "mono"), default="truecolor")
    parser.add_argument("--accent", default="#89b4fa")
    parser.add_argument("--cache-dir", help="Directory for deterministic cached output")
    args = parser.parse_args()

    if args.width <= 0 or args.height <= 0:
        parser.error("--width and --height must be positive")
    if not args.output and not args.cache_dir:
        parser.error("--output is required unless --cache-dir is provided")
    try:
        accent = args.accent.lstrip("#")
        if len(accent) != 6:
            raise ValueError
        args.accent_rgb = tuple(int(accent[i:i + 2], 16) for i in (0, 2, 4))
    except ValueError:
        parser.error("--accent must be a six-digit hex color")

    return args


def destination_for(args, source):
    if args.output:
        return os.path.abspath(args.output)

    key = "|".join((
        os.path.abspath(args.input),
        str(source.stat().st_mtime),
        str(args.width),
        str(args.height),
        args.density,
        args.color,
        args.accent,
    ))
    filename = hashlib.sha1(key.encode("utf-8")).hexdigest() + ".png"
    return os.path.join(os.path.abspath(args.cache_dir), filename)


def load_font(size):
    for path in FONT_PATHS:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default()


DENSITY_METRICS = {
    "low": (18, 11, 18),
    "medium": (14, 8, 14),
    "high": (10, 6, 10),
    "ultra": (7, 4, 7),
}


def flattened_data(image):
    getter = getattr(image, "get_flattened_data", None)
    return getter() if getter is not None else image.getdata()


def boosted_luminance(value):
    return max(0.0, min(1.0, ((value / 255.0) - 0.5) * 1.3 + 0.55))


def edge_glyph(gray, x, y, cols, rows):
    def sample(px, py):
        return gray[min(rows - 1, max(0, py)) * cols + min(cols - 1, max(0, px))]

    top_left, top, top_right = sample(x - 1, y - 1), sample(x, y - 1), sample(x + 1, y - 1)
    left, right = sample(x - 1, y), sample(x + 1, y)
    bottom_left, bottom, bottom_right = sample(x - 1, y + 1), sample(x, y + 1), sample(x + 1, y + 1)
    gx = -top_left - 2 * left - bottom_left + top_right + 2 * right + bottom_right
    gy = -top_left - 2 * top - top_right + bottom_left + 2 * bottom + bottom_right
    if math.hypot(gx, gy) <= 48:
        return None
    if abs(gx) > 2 * abs(gy):
        return "|"
    if abs(gy) > 2 * abs(gx):
        return "-"
    return "/" if gx * gy > 0 else "\\"


def make_background(source, width, height):
    small = source.resize((max(1, width // 24), max(1, height // 24)), Image.Resampling.LANCZOS)
    small = small.filter(ImageFilter.GaussianBlur(2))
    blurred = small.resize((width, height), Image.Resampling.BILINEAR)
    tint = ImageEnhance.Brightness(blurred).enhance(0.12)
    return Image.blend(Image.new("RGB", (width, height), "#080a0f"), tint, 0.65)


def glyph_masks(glyphs, font, cell_w, cell_h):
    masks = {}
    for glyph in glyphs:
        mask = Image.new("L", (cell_w, cell_h), 0)
        draw = ImageDraw.Draw(mask)
        box = draw.textbbox((0, 0), glyph, font=font)
        x = (cell_w - (box[2] - box[0])) // 2 - box[0]
        y = (cell_h - (box[3] - box[1])) // 2 - box[1]
        draw.text((x, y), glyph, fill=255, font=font)
        masks[glyph] = mask
    return masks


def render(args, source, dest):
    cropped = ImageOps.fit(
        source.convert("RGB"),
        (args.width, args.height),
        method=Image.Resampling.LANCZOS,
        centering=(0.5, 0.5),
    )
    font_size, cell_w, cell_h = DENSITY_METRICS[args.density]
    cols = max(1, args.width // cell_w)
    rows = max(1, args.height // cell_h)
    cells = cropped.resize((cols, rows), Image.Resampling.LANCZOS)
    rgb = list(flattened_data(cells))
    gray = list(flattened_data(cells.convert("L")))
    coloured = ImageEnhance.Color(cells).enhance(1.35)
    coloured = ImageEnhance.Brightness(coloured).enhance(1.2)
    boosted_rgb = list(flattened_data(coloured))

    font = load_font(font_size)
    masks = glyph_masks(set(RAMP) | {"|", "-", "/", "\\"}, font, cell_w, cell_h)
    canvas = make_background(cropped, args.width, args.height)

    for y in range(rows):
        for x in range(cols):
            index = y * cols + x
            luminance = boosted_luminance(gray[index])
            glyph = edge_glyph(gray, x, y, cols, rows)
            if glyph is None:
                glyph = RAMP[min(len(RAMP) - 1, int(luminance * (len(RAMP) - 1)))]
            if args.color == "truecolor":
                foreground = boosted_rgb[index]
            else:
                foreground = tuple(round(channel * luminance) for channel in args.accent_rgb)
            canvas.paste(foreground, (x * cell_w, y * cell_h), masks[glyph])

    os.makedirs(os.path.dirname(dest), exist_ok=True)
    temporary = dest + ".tmp.png"
    try:
        canvas.save(temporary, format="PNG")
        os.replace(temporary, dest)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def main():
    args = parse_args()
    source_path = Path(args.input).expanduser()
    dest = destination_for(args, source_path)
    if not args.output and os.path.isfile(dest) and os.path.getsize(dest) > 0:
        print(dest)
        return
    with source_path.open("rb") as source_file:
        with Image.open(source_file) as source:
            render(args, source, dest)
    print(dest)


if __name__ == "__main__":
    main()
