#!/usr/bin/env python3
"""Render a door/window drawing SVG to a PNG image.

Usage: python3 svg_to_png.py drawing.svg [drawing.png] [--width 1600] [--transparent]

The pixel size comes from the SVG's viewBox (the drawings carry no width/height).
Tries, in order: cairosvg, rsvg-convert, inkscape, headless Chrome/Chromium, ImageMagick.
If none is installed: pip install cairosvg
"""
import argparse
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile


def sized_svg(svg, width, transparent):
    """Return (svg with explicit pixel size and optional white background, width, height)."""
    root = re.search(r"<svg\b[^>]*>", svg)
    if not root:
        sys.exit("error: no <svg> element found")
    tag = root.group(0)
    box = re.search(r'viewBox\s*=\s*["\']([^"\']+)["\']', tag)
    if not box:
        sys.exit("error: the <svg> element has no viewBox")
    try:
        x, y, w, h = (float(n) for n in re.split(r"[\s,]+", box.group(1).strip()))
    except ValueError:
        sys.exit("error: viewBox must be four numbers")
    if w <= 0 or h <= 0:
        sys.exit("error: viewBox width and height must be positive")
    height = max(1, round(width * h / w))
    new_tag = re.sub(r'\s(?:width|height)\s*=\s*["\'][^"\']*["\']', "", tag)
    new_tag = new_tag[:4] + f' width="{width}" height="{height}"' + new_tag[4:]
    background = "" if transparent else f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#ffffff"/>'
    return svg[: root.start()] + new_tag + background + svg[root.end():], width, height


def with_cairosvg(src, out, w, h):
    import cairosvg  # noqa: PLC0415 (optional dependency)

    cairosvg.svg2png(url=src, write_to=out, output_width=w, output_height=h)


def with_rsvg(src, out, w, h):
    subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h), "-o", out, src], check=True, capture_output=True)


def with_inkscape(src, out, w, h):
    subprocess.run(
        ["inkscape", src, "--export-type=png", f"--export-filename={out}", "-w", str(w), "-h", str(h)],
        check=True, capture_output=True,
    )


def chrome_binary():
    for name in ("chromium", "chromium-browser", "google-chrome", "google-chrome-stable", "chrome"):
        if shutil.which(name):
            return shutil.which(name)
    candidates = [
        os.environ.get("CHROME_PATH", ""),
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
        "/opt/pw-browsers/chromium",
        *sorted(glob.glob(os.path.expanduser("~/.cache/ms-playwright/chromium-*/chrome-linux*/chrome"))),
        *sorted(glob.glob("/opt/pw-browsers/chromium-*/chrome-linux*/chrome")),
    ]
    return next((c for c in candidates if c and os.path.isfile(c) and os.access(c, os.X_OK)), None)


def with_chrome(src, out, w, h):
    binary = chrome_binary()
    if not binary:
        raise FileNotFoundError("chrome")
    page = src + ".html"
    with open(src, encoding="utf-8") as f:
        svg = f.read()
    with open(page, "w", encoding="utf-8") as f:
        f.write(f"<!doctype html><style>html,body{{margin:0;background:transparent}}svg{{display:block}}</style>{svg}")
    subprocess.run(
        [binary, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
         "--default-background-color=00000000", f"--window-size={w},{h}", f"--screenshot={out}", "file://" + page],
        check=True, capture_output=True, timeout=120,
    )


def with_imagemagick(src, out, w, h):
    binary = shutil.which("magick") or shutil.which("convert")
    if not binary:
        raise FileNotFoundError("imagemagick")
    subprocess.run([binary, "-background", "none", src, "-resize", f"{w}x{h}!", out], check=True, capture_output=True)


BACKENDS = [
    ("cairosvg", with_cairosvg),
    ("rsvg-convert", with_rsvg),
    ("inkscape", with_inkscape),
    ("chrome", with_chrome),
    ("imagemagick", with_imagemagick),
]


def main():
    parser = argparse.ArgumentParser(description="Render a door/window drawing SVG to PNG.")
    parser.add_argument("svg", help="input SVG file")
    parser.add_argument("png", nargs="?", help="output PNG file (default: input name with .png)")
    parser.add_argument("--width", type=int, default=1600, help="output width in pixels (default 1600)")
    parser.add_argument("--transparent", action="store_true", help="keep the background transparent (default: white)")
    parser.add_argument("--backend", choices=[name for name, _ in BACKENDS], help="force one renderer")
    args = parser.parse_args()
    if args.width < 1:
        sys.exit("error: --width must be positive")

    out = os.path.abspath(args.png or os.path.splitext(args.svg)[0] + ".png")
    with open(args.svg, encoding="utf-8") as f:
        svg, w, h = sized_svg(f.read(), args.width, args.transparent)

    errors = []
    with tempfile.TemporaryDirectory() as tmp:
        src = os.path.join(tmp, "drawing.svg")
        with open(src, "w", encoding="utf-8") as f:
            f.write(svg)
        for name, render in BACKENDS:
            if args.backend and name != args.backend:
                continue
            try:
                if os.path.exists(out):
                    os.remove(out)
                render(src, out, w, h)
                if os.path.exists(out) and os.path.getsize(out) > 0:
                    print(f"{out} ({w}x{h} px, {name})")
                    return
                errors.append(f"{name}: produced no file")
            except (ImportError, FileNotFoundError):
                errors.append(f"{name}: not installed")
            except subprocess.CalledProcessError as e:
                errors.append(f"{name}: {e.stderr.decode(errors='replace').strip()[:200]}")
            except Exception as e:  # noqa: BLE001 (try the next renderer)
                errors.append(f"{name}: {e}")
    sys.exit("error: no SVG renderer worked. Run: pip install cairosvg\n  " + "\n  ".join(errors))


if __name__ == "__main__":
    main()
