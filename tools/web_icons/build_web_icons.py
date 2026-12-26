#!/usr/bin/env python3
"""Az archívum böngésző-ikonjai az app-ikonból (ADR 0047 Addendum 6).

    python tools/web_icons/build_web_icons.py

A forrás a `docs/design/app-icon.svg`; a kimenet az `apps/web/web/`
mappába kerül, ahonnan a `flutter build web` a kiadásba másolja:

    favicon.svg           a fülre, lekerekített sarokkal
    favicon.ico           ugyanaz 16, 32 és 48 px-en, a Safarinak
    apple-touch-icon.png  180 px, teli négyzet: az iOS maga kerekít

Kell hozzá: rsvg-convert (Arch: librsvg).
"""

import pathlib
import struct
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "docs/design/app-icon.svg"
TARGET = ROOT / "apps/web/web"

# A forrás 108-as rácsának látható része, ahogy a launcher is mutatja.
OPENING = 'width="108" height="108" viewBox="0 0 108 108">'
VISIBLE = 'viewBox="18 18 72 72">'
# A sarok sugara a 72 egységhez mérve: 22%, mint az iOS ikonjain.
CORNER_RADIUS = 16
ICO_SIZES = (16, 32, 48)
APPLE_TOUCH_SIZE = 180


def visible_part(source):
    """Az ikon a középső 72 egységre vágva, teli négyzetként."""
    if source.count(OPENING) != 1:
        sys.exit(f"Váratlan SVG-fejléc: {SOURCE}")
    return source.replace(OPENING, VISIBLE)


def rounded(svg):
    """Ugyanaz lekerekített, átlátszó sarkokkal."""
    corners = (
        '<clipPath id="corners"><rect x="18" y="18" width="72" '
        f'height="72" rx="{CORNER_RADIUS}"/></clipPath>'
    )
    group = '<g clip-path="url(#corners)">'
    head, body = svg.split(VISIBLE)
    body = body.replace("</svg>", "</g>\n</svg>")
    return f"{head}{VISIBLE}\n  {corners}\n  {group}{body}"


def png(svg, size):
    """Az SVG egy `size` px-es PNG-ként."""
    command = ["rsvg-convert", "-w", str(size), "-h", str(size)]
    return subprocess.run(
        command, input=svg.encode(), stdout=subprocess.PIPE, check=True
    ).stdout


def ico(images):
    """ICO a (méret, PNG) párokból; a PNG-ket tömörítve tárolja."""
    entries, offset = b"", 6 + 16 * len(images)
    for size, data in images:
        entries += struct.pack(
            "<BBBBHHII", size, size, 0, 0, 1, 32, len(data), offset
        )
        offset += len(data)
    header = struct.pack("<HHH", 0, 1, len(images))
    return header + entries + b"".join(data for _, data in images)


def main():
    square = visible_part(SOURCE.read_text(encoding="utf-8"))
    tab = rounded(square)
    icon = ico([(size, png(tab, size)) for size in ICO_SIZES])
    (TARGET / "favicon.svg").write_text(tab, encoding="utf-8")
    (TARGET / "favicon.ico").write_bytes(icon)
    (TARGET / "apple-touch-icon.png").write_bytes(png(square, APPLE_TOUCH_SIZE))


if __name__ == "__main__":
    main()
