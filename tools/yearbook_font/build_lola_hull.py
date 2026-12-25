#!/usr/bin/env python3
"""A hajótest LOLA felirata betűként az évkönyv gombjához (ADR 0059 Addendum 1).

    python tools/yearbook_font/build_lola_hull.py \\
        apps/web/assets/fonts/LolaHull.ttf

Az L, O és A méretei a hajó fotóiról mért arányok, ugyanazok, amikkel az
évkönyv borítója készül (ott: `cim_svg.py`). Egység: a nagybetű-magasság.
A betűközök is mértek: a betűk oldalközeiben vannak, ezért ritkítás nem
kell hozzájuk.

A nagybetű-magasság és a sormetrika a Saira-CondensedBlack-é, így a két
betű azonos méretben egyforma magas, és egy alapvonalon áll.

Kell hozzá: fonttools.
"""

import math
import sys

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen

UNITS_PER_EM = 2048
# A Saira-CondensedBlack mértékei em-ben.
CAP_HEIGHT = 0.688
ASCENT, DESCENT = 1.135, -0.439
CAP = CAP_HEIGHT * UNITS_PER_EM

# L: szélesség, szár, láb magassága, sarkok, a bal alsó nagy ív.
L_WIDTH, L_STEM, L_FOOT, CORNER, L_ARC = 0.4957, 0.3067, 0.1927, 0.0099, 0.1729
# O: szuperellipszis végek; túlnyúlás, majd a belső rés.
O_WIDTH, O_CAP, O_POWER, O_OVERSHOOT = 0.7165, 0.2973, 2.3469, 0.0193
O_SLOT_WIDTH, O_SLOT_HEIGHT, O_SLOT_CAP, O_SLOT_POWER = (
    0.0927,
    0.7070,
    0.0833,
    2.7281,
)
# A: felső és alsó szélesség, talp, a lábköz teteje, a belső ék.
A_TOP, A_WIDTH, A_FOOT, A_NOTCH = 0.4250, 0.7843, 0.3169, 0.3320
A_NOTCH_TOP, A_ARC = 0.8216, 0.1101
A_SLIT_TOP, A_SLIT_BOTTOM = (0.0020, 0.2530), (0.0470, 0.6489)

# (bal, jobb) oldalköz. A párok összege a hajón mért köz: L–O 0,512;
# O–L 0,578; L–A 0,499. Az A köze a szóközzel együtt bővebb ezeknél,
# így a név nem folyik össze a címmel.
BEARINGS = {"L": (0.0, 0.300), "O": (0.212, 0.578), "A": (0.199, 0.300)}
WIDTHS = {"L": L_WIDTH, "O": O_WIDTH, "A": A_WIDTH}


def rounded(points, radii):
    """Lekerekített sokszög: [(művelet, pontok)], y lefelé nő."""
    path = []
    for i, corner in enumerate(points):
        before, after = points[i - 1], points[(i + 1) % len(points)]
        radius = radii[i]
        first = "moveTo" if i == 0 else "lineTo"
        if radius == 0:
            path.append((first, [corner]))
            continue
        units = []
        for other in (before, after):
            length = math.dist(corner, other)
            units.append([(o - c) / length for o, c in zip(other, corner)])
        angle = math.acos(sum(a * b for a, b in zip(*units)))
        cut = radius / math.tan(angle / 2)
        handle = cut - radius * 4 / 3 * math.tan((math.pi - angle) / 4)
        start, end = (
            [c + u * cut for c, u in zip(corner, unit)] for unit in units
        )
        control = [
            [c + u * handle for c, u in zip(corner, unit)] for unit in units
        ]
        path += [(first, [start]), ("curveTo", [*control, end])]
    return path


def pill(center, top, bottom, half_width, cap, power, steps=40):
    """Két szuperellipszis-véggel zárt függőleges alak."""
    arc = []
    for i in range(steps + 1):
        c, s = math.cos(math.pi * i / steps), math.sin(math.pi * i / steps)
        arc.append(
            (
                math.copysign(abs(c) ** (2 / power), c) * half_width,
                abs(s) ** (2 / power) * cap,
            )
        )
    points = [(center + x, top + cap - y) for x, y in arc]
    points += [(center - x, bottom - cap + y) for x, y in arc]
    return rounded(points, [0] * len(points))


def letter_l():
    return [
        rounded(
            [
                (0, 0),
                (L_STEM, 0),
                (L_STEM, 1 - L_FOOT),
                (L_WIDTH, 1 - L_FOOT),
                (L_WIDTH, 1),
                (0, 1),
            ],
            [CORNER, CORNER, 0, CORNER, CORNER, L_ARC],
        )
    ]


def letter_o():
    center, slot = O_WIDTH / 2, O_SLOT_HEIGHT / 2
    return [
        pill(center, -O_OVERSHOOT, 1 + O_OVERSHOOT, center, O_CAP, O_POWER),
        pill(
            center,
            0.5 - slot,
            0.5 + slot,
            O_SLOT_WIDTH / 2,
            O_SLOT_CAP,
            O_SLOT_POWER,
        ),
    ]


def letter_a():
    center = A_WIDTH / 2
    outer = rounded(
        [
            (center - A_TOP / 2, 0),
            (center + A_TOP / 2, 0),
            (A_WIDTH, 1),
            (A_WIDTH - A_FOOT, 1),
            (A_WIDTH - A_NOTCH, A_NOTCH_TOP),
            (A_NOTCH, A_NOTCH_TOP),
            (A_FOOT, 1),
            (0, 1),
        ],
        [CORNER, CORNER, A_ARC, CORNER, 0, 0, CORNER, A_ARC],
    )
    (top, top_y), (bottom, bottom_y) = A_SLIT_TOP, A_SLIT_BOTTOM
    slit = [
        (center - top, top_y),
        (center + top, top_y),
        (center + bottom, bottom_y),
        (center - bottom, bottom_y),
    ]
    return [outer, rounded(slit, [0] * len(slit))]


def signed_area(path):
    points = [points[-1] for _, points in path]
    pairs = zip(points, points[1:] + points[:1])
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in pairs)


def reversed_path(path):
    """Ugyanaz a kontúr visszafelé; csak egyenes oldalúakra kell."""
    points = [points[-1] for _, points in path][::-1]
    return rounded(points, [0] * len(points))


def glyph(letter, contours):
    pen = TTGlyphPen(None)
    quadratic = Cu2QuPen(pen, max_err=0.4)
    left = BEARINGS[letter][0]
    for i, path in enumerate(contours):
        # A lyuk a külső kontúrral ellentétes irányú, különben betelik.
        if (signed_area(path) > 0) != (i == 0):
            path = reversed_path(path)
        for operation, points in path:
            getattr(quadratic, operation)(
                *(((x + left) * CAP, (1 - y) * CAP) for x, y in points)
            )
        quadratic.closePath()
    return pen.glyph()


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    contours = {"L": letter_l(), "O": letter_o(), "A": letter_a()}
    glyphs = {name: glyph(name, paths) for name, paths in contours.items()}
    glyphs[".notdef"] = TTGlyphPen(None).glyph()
    metrics = {
        name: (
            round((sum(BEARINGS[name]) + WIDTHS[name]) * CAP),
            round(BEARINGS[name][0] * CAP),
        )
        for name in contours
    }
    metrics[".notdef"] = (UNITS_PER_EM // 2, 0)
    ascent, descent = (round(v * UNITS_PER_EM) for v in (ASCENT, DESCENT))

    font = FontBuilder(UNITS_PER_EM, isTTF=True)
    font.setupGlyphOrder([".notdef", "A", "L", "O"])
    font.setupCharacterMap({ord(name): name for name in contours})
    font.setupGlyf(glyphs)
    font.setupHorizontalMetrics(metrics)
    font.setupHorizontalHeader(ascent=ascent, descent=descent)
    font.setupOS2(
        version=4,
        sTypoAscender=ascent,
        sTypoDescender=descent,
        sTypoLineGap=0,
        usWinAscent=ascent,
        usWinDescent=-descent,
        sCapHeight=round(CAP),
        usWeightClass=900,
        fsSelection=0xC0,
    )
    font.setupNameTable(
        {
            "familyName": "Lola Hull",
            "styleName": "Regular",
            "uniqueFontIdentifier": "LolaHull;foretack",
            "fullName": "Lola Hull",
            "psName": "LolaHull",
            "version": "Version 1.0",
        }
    )
    font.setupPost()
    # Rögzített idő: ugyanabból a forrásból bájtra ugyanaz a fájl lesz.
    font.font["head"].created = font.font["head"].modified = 0
    font.font.recalcTimestamp = False
    font.save(sys.argv[1])


if __name__ == "__main__":
    main()
