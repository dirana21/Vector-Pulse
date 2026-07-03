from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "skins"
FRAME = 128
SCALE = 3
COLS = 4
ROWS = 4


SKINS = [
    ("skin_vanguard_matrix", "shield", (24, 255, 255), (44, 94, 255), (255, 255, 255)),
    ("skin_phantom_void", "phantom", (234, 128, 252), (62, 12, 105), (255, 255, 255)),
    ("skin_helios_core", "solar", (255, 109, 0), (255, 214, 64), (255, 255, 255)),
    ("skin_ricochet_prism", "prism", (255, 64, 129), (0, 229, 255), (255, 255, 255)),
    ("skin_vector_neon", "vector", (0, 229, 255), (178, 255, 89), (255, 255, 255)),
    ("skin_valkyrie_chrome", "rail", (225, 245, 254), (64, 196, 255), (255, 255, 255)),
    ("skin_obsidian_lava", "obsidian", (255, 171, 64), (255, 61, 0), (255, 236, 179)),
    ("skin_technomancer_hive", "hive", (100, 255, 218), (0, 200, 83), (255, 255, 255)),
    ("skin_terawatt_storm", "storm", (255, 215, 64), (64, 196, 255), (255, 255, 255)),
    ("skin_singular_event", "singular", (124, 77, 255), (0, 229, 255), (255, 255, 255)),
    ("skin_bastion_emerald", "bastion", (0, 230, 118), (105, 240, 174), (255, 255, 255)),
    ("skin_oracle_sapphire", "oracle", (68, 138, 255), (64, 196, 255), (255, 255, 255)),
    ("skin_orbiter_jade", "orbiter", (178, 255, 89), (118, 255, 3), (255, 255, 255)),
    ("skin_quasar_gamma", "quasar", (255, 255, 0), (255, 109, 0), (255, 255, 255)),
    ("skin_sapper_hazard", "hazard", (255, 23, 68), (255, 214, 0), (255, 255, 255)),
    ("skin_chronos_afterimage", "chronos", (204, 255, 144), (178, 255, 89), (255, 255, 255)),
    ("skin_atlas_impact", "atlas", (255, 61, 0), (255, 23, 68), (255, 236, 179)),
]


def rgba(color: tuple[int, int, int], alpha: int) -> tuple[int, int, int, int]:
    return color[0], color[1], color[2], alpha


def pt(cx: float, cy: float, radius: float, angle: float) -> tuple[float, float]:
    return cx + math.cos(angle) * radius, cy + math.sin(angle) * radius


def polygon(cx: float, cy: float, radius: float, sides: int, rotation: float = 0.0, squash: float = 1.0):
    return [
        (cx + math.cos(rotation + i * math.tau / sides) * radius,
         cy + math.sin(rotation + i * math.tau / sides) * radius * squash)
        for i in range(sides)
    ]


def star(cx: float, cy: float, outer: float, inner: float, points: int, rotation: float = 0.0):
    pts = []
    for i in range(points * 2):
        radius = outer if i % 2 == 0 else inner
        angle = rotation + i * math.pi / points
        pts.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
    return pts


def layer(size: int) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img, "RGBA")


def draw_glow(base: Image.Image, color: tuple[int, int, int], cx: float, cy: float, radius: float, strength: int):
    glow, gd = layer(base.size[0])
    for step, alpha in enumerate((strength, int(strength * 0.58), int(strength * 0.3))):
        grow = radius * (1.0 + step * 0.7)
        gd.ellipse((cx - grow, cy - grow, cx + grow, cy + grow), fill=rgba(color, alpha))
    glow = glow.filter(ImageFilter.GaussianBlur(radius * 0.24))
    base.alpha_composite(glow)


def draw_rotated_poly(draw: ImageDraw.ImageDraw, cx: float, cy: float, radius: float, sides: int, color, outline, width: int, angle: float):
    pts = polygon(cx, cy, radius, sides, angle)
    draw.polygon(pts, fill=color)
    draw.line(pts + [pts[0]], fill=outline, width=width, joint="curve")


def draw_skin_frame(skin_id: str, kind: str, primary, secondary, accent, frame_index: int) -> Image.Image:
    size = FRAME * SCALE
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")
    cx = cy = size / 2
    phase = frame_index / (COLS * ROWS) * math.tau
    breathe = 1.0 + math.sin(phase) * 0.055
    spin = phase * 0.8

    draw_glow(img, primary, cx, cy, 21 * SCALE * breathe, 62)
    d.ellipse(
        (cx - 27 * SCALE, cy + 30 * SCALE, cx + 27 * SCALE, cy + 43 * SCALE),
        fill=(0, 0, 0, 70),
    )

    for i in range(4):
        a = spin + i * math.tau / 4
        start = pt(cx, cy, 34 * SCALE, a)
        end = pt(cx, cy, (43 + math.sin(phase + i) * 3) * SCALE, a + 0.12)
        d.line((start, end), fill=rgba(primary, 78), width=2 * SCALE)

    core_r = 17 * SCALE * breathe

    if kind == "shield":
        for i in range(4):
            a = spin + i * math.pi / 2
            p1 = pt(cx, cy, 29 * SCALE, a - 0.28)
            p2 = pt(cx, cy, 43 * SCALE, a)
            p3 = pt(cx, cy, 29 * SCALE, a + 0.28)
            d.polygon([p1, p2, p3], fill=rgba(secondary, 92), outline=rgba(primary, 230))
        draw_rotated_poly(d, cx, cy, core_r, 8, rgba((5, 18, 28), 230), rgba(primary, 255), 3 * SCALE, spin * 0.55)
        d.ellipse((cx - 7 * SCALE, cy - 7 * SCALE, cx + 7 * SCALE, cy + 7 * SCALE), fill=rgba(accent, 245))

    elif kind == "phantom":
        for trail in range(3):
            dx = math.sin(phase - trail * 0.5) * (8 + trail * 6) * SCALE
            alpha = 70 - trail * 16
            d.ellipse((cx - 18 * SCALE + dx, cy - 21 * SCALE, cx + 18 * SCALE + dx, cy + 21 * SCALE), fill=rgba(secondary, alpha))
        hood = [(cx, cy - 31 * SCALE), (cx + 21 * SCALE, cy + 2 * SCALE), (cx + 8 * SCALE, cy + 26 * SCALE), (cx - 8 * SCALE, cy + 26 * SCALE), (cx - 21 * SCALE, cy + 2 * SCALE)]
        d.polygon(hood, fill=(7, 5, 13, 235), outline=rgba(primary, 255))
        for side in (-1, 1):
            blade = [(cx + side * 18 * SCALE, cy - 3 * SCALE), (cx + side * 42 * SCALE, cy - 16 * SCALE), (cx + side * 31 * SCALE, cy + 13 * SCALE)]
            d.polygon(blade, fill=rgba(primary, 190), outline=rgba(accent, 190))

    elif kind == "solar":
        for i in range(10):
            a = spin + i * math.tau / 10
            d.polygon([pt(cx, cy, 19 * SCALE, a - 0.09), pt(cx, cy, 44 * SCALE + math.sin(phase + i) * 3 * SCALE, a), pt(cx, cy, 19 * SCALE, a + 0.09)], fill=rgba(secondary, 95))
        d.ellipse((cx - core_r, cy - core_r, cx + core_r, cy + core_r), fill=rgba(primary, 225), outline=rgba(accent, 255), width=3 * SCALE)
        d.ellipse((cx - 7 * SCALE, cy - 7 * SCALE, cx + 7 * SCALE, cy + 7 * SCALE), fill=rgba(accent, 230))

    elif kind == "prism":
        draw_rotated_poly(d, cx, cy, 26 * SCALE, 6, rgba(secondary, 70), rgba(primary, 255), 2 * SCALE, spin)
        for i in range(5):
            a = spin * 1.4 + i * math.tau / 5
            d.line((pt(cx, cy, 5 * SCALE, a + 0.7), pt(cx, cy, 44 * SCALE, a)), fill=rgba(primary if i % 2 else secondary, 150), width=2 * SCALE)
        d.polygon(star(cx, cy, 22 * SCALE, 9 * SCALE, 5, -spin), fill=rgba(primary, 160), outline=rgba(accent, 230))

    elif kind == "vector":
        for offset in range(3):
            alpha = 95 - offset * 25
            shift = offset * 10 * SCALE
            arrow = [(cx - 28 * SCALE - shift, cy - 13 * SCALE), (cx + 14 * SCALE - shift, cy - 13 * SCALE), (cx + 14 * SCALE - shift, cy - 24 * SCALE), (cx + 43 * SCALE - shift, cy), (cx + 14 * SCALE - shift, cy + 24 * SCALE), (cx + 14 * SCALE - shift, cy + 13 * SCALE), (cx - 28 * SCALE - shift, cy + 13 * SCALE)]
            d.polygon(arrow, fill=rgba(primary if offset == 0 else secondary, alpha), outline=rgba(accent, alpha))
        d.ellipse((cx - 8 * SCALE, cy - 8 * SCALE, cx + 8 * SCALE, cy + 8 * SCALE), fill=rgba(accent, 220))

    elif kind == "rail":
        for side in (-1, 1):
            wing = [(cx - 6 * SCALE, cy + side * 9 * SCALE), (cx + 31 * SCALE, cy + side * 23 * SCALE), (cx + 20 * SCALE, cy + side * 5 * SCALE)]
            d.polygon(wing, fill=rgba(secondary, 105), outline=rgba(primary, 220))
        d.rounded_rectangle((cx - 39 * SCALE, cy - 8 * SCALE, cx + 35 * SCALE, cy + 8 * SCALE), radius=5 * SCALE, fill=rgba((15, 21, 28), 240), outline=rgba(primary, 255), width=2 * SCALE)
        d.line((cx - 35 * SCALE, cy, cx + 47 * SCALE, cy), fill=rgba(secondary, 170), width=3 * SCALE)
        d.ellipse((cx - 11 * SCALE, cy - 11 * SCALE, cx + 11 * SCALE, cy + 11 * SCALE), fill=rgba(accent, 230))

    elif kind == "obsidian":
        for i in range(7):
            a = -math.pi / 2 + (i - 3) * 0.28 + math.sin(phase + i) * 0.04
            spike = [pt(cx, cy, 13 * SCALE, a - 0.09), pt(cx, cy, 43 * SCALE, a), pt(cx, cy, 13 * SCALE, a + 0.09)]
            d.polygon(spike, fill=rgba((30, 12, 8), 235), outline=rgba(primary if i % 2 else secondary, 210))
        d.polygon(polygon(cx, cy + 3 * SCALE, 24 * SCALE, 6, spin * 0.4, 1.15), fill=rgba((18, 10, 8), 245), outline=rgba(primary, 255))
        d.line((cx - 10 * SCALE, cy - 7 * SCALE, cx + 5 * SCALE, cy + 12 * SCALE, cx + 14 * SCALE, cy - 3 * SCALE), fill=rgba(secondary, 220), width=2 * SCALE)

    elif kind == "hive":
        draw_rotated_poly(d, cx, cy, core_r, 6, rgba((8, 22, 18), 230), rgba(primary, 255), 2 * SCALE, spin)
        for i in range(6):
            a = spin * 1.7 + i * math.tau / 6
            p = pt(cx, cy, (36 + math.sin(phase + i) * 4) * SCALE, a)
            d.regular_polygon((p, 5 * SCALE), 6, rotation=a, fill=rgba(secondary, 185), outline=rgba(accent, 180))
            d.line((cx, cy, p[0], p[1]), fill=rgba(primary, 72), width=SCALE)

    elif kind == "storm":
        draw_rotated_poly(d, cx, cy, 24 * SCALE, 3, rgba((20, 15, 2), 210), rgba(primary, 255), 3 * SCALE, spin)
        for i in range(5):
            a = phase * 2 + i * math.tau / 5
            p1 = pt(cx, cy, 14 * SCALE, a)
            p2 = pt(cx, cy, 42 * SCALE, a + 0.18)
            mid = ((p1[0] + p2[0]) / 2 + math.sin(phase + i) * 6 * SCALE, (p1[1] + p2[1]) / 2)
            d.line((p1, mid, p2), fill=rgba(accent if i % 2 else secondary, 210), width=2 * SCALE)
        d.ellipse((cx - 8 * SCALE, cy - 8 * SCALE, cx + 8 * SCALE, cy + 8 * SCALE), fill=rgba(accent, 240))

    elif kind == "singular":
        d.ellipse((cx - 24 * SCALE, cy - 24 * SCALE, cx + 24 * SCALE, cy + 24 * SCALE), fill=(2, 0, 8, 245), outline=rgba(primary, 240), width=3 * SCALE)
        for i in range(3):
            box = (cx - (34 + i * 5) * SCALE, cy - (18 + i * 2) * SCALE, cx + (34 + i * 5) * SCALE, cy + (18 + i * 2) * SCALE)
            d.arc(box, start=math.degrees(spin + i), end=math.degrees(spin + i + 260), fill=rgba(primary if i != 1 else secondary, 170), width=3 * SCALE)
        d.ellipse((cx - 8 * SCALE, cy - 8 * SCALE, cx + 8 * SCALE, cy + 8 * SCALE), fill=(0, 0, 0, 255))

    elif kind == "bastion":
        for i in range(8):
            a = spin * 0.4 + i * math.tau / 8
            p = pt(cx, cy, 32 * SCALE, a)
            d.rounded_rectangle((p[0] - 8 * SCALE, p[1] - 4 * SCALE, p[0] + 8 * SCALE, p[1] + 4 * SCALE), radius=2 * SCALE, fill=rgba(primary, 105), outline=rgba(accent, 180))
        draw_rotated_poly(d, cx, cy, 25 * SCALE, 8, rgba((4, 20, 12), 240), rgba(primary, 255), 3 * SCALE, math.pi / 8)
        d.ellipse((cx - 10 * SCALE, cy - 10 * SCALE, cx + 10 * SCALE, cy + 10 * SCALE), fill=rgba(accent, 230))

    elif kind == "oracle":
        eye = [(cx - 39 * SCALE, cy), (cx - 15 * SCALE, cy - 18 * SCALE), (cx + 15 * SCALE, cy - 18 * SCALE), (cx + 39 * SCALE, cy), (cx + 15 * SCALE, cy + 18 * SCALE), (cx - 15 * SCALE, cy + 18 * SCALE)]
        d.polygon(eye, fill=rgba((4, 8, 20), 235), outline=rgba(primary, 255))
        d.ellipse((cx - 15 * SCALE, cy - 15 * SCALE, cx + 15 * SCALE, cy + 15 * SCALE), fill=rgba(secondary, 170), outline=rgba(accent, 220), width=2 * SCALE)
        d.ellipse((cx - 5 * SCALE, cy - 5 * SCALE, cx + 5 * SCALE, cy + 5 * SCALE), fill=rgba(accent, 250))
        for a in (0, math.pi / 2):
            d.line((pt(cx, cy, 25 * SCALE, a), pt(cx, cy, 45 * SCALE, a)), fill=rgba(primary, 120), width=SCALE)
            d.line((pt(cx, cy, 25 * SCALE, a + math.pi), pt(cx, cy, 45 * SCALE, a + math.pi)), fill=rgba(primary, 120), width=SCALE)

    elif kind == "orbiter":
        for i in range(3):
            box = (cx - (31 + i * 4) * SCALE, cy - (14 + i * 2) * SCALE, cx + (31 + i * 4) * SCALE, cy + (14 + i * 2) * SCALE)
            d.arc(box, start=math.degrees(spin + i * 1.2), end=math.degrees(spin + i * 1.2 + 300), fill=rgba(primary if i % 2 else secondary, 180), width=2 * SCALE)
        d.ellipse((cx - 16 * SCALE, cy - 16 * SCALE, cx + 16 * SCALE, cy + 16 * SCALE), fill=rgba((6, 18, 8), 230), outline=rgba(primary, 255), width=2 * SCALE)
        for i in range(4):
            p = pt(cx, cy, 38 * SCALE, spin + i * math.tau / 4)
            d.ellipse((p[0] - 4 * SCALE, p[1] - 4 * SCALE, p[0] + 4 * SCALE, p[1] + 4 * SCALE), fill=rgba(accent, 230))

    elif kind == "quasar":
        d.polygon(star(cx, cy, 32 * SCALE, 12 * SCALE, 6, spin), fill=rgba(primary, 150), outline=rgba(accent, 230))
        for i in range(6):
            d.line((pt(cx, cy, 8 * SCALE, i * math.tau / 6 + spin), pt(cx, cy, 47 * SCALE, i * math.tau / 6 + spin)), fill=rgba(secondary, 120), width=2 * SCALE)
        d.ellipse((cx - 12 * SCALE, cy - 12 * SCALE, cx + 12 * SCALE, cy + 12 * SCALE), fill=rgba(accent, 235))

    elif kind == "hazard":
        draw_rotated_poly(d, cx, cy, 25 * SCALE, 6, rgba((24, 6, 8), 235), rgba(primary, 255), 3 * SCALE, math.pi / 6)
        for i in range(6):
            p = pt(cx, cy, 38 * SCALE, spin + i * math.tau / 6)
            d.line((cx, cy, p[0], p[1]), fill=rgba(secondary, 115), width=2 * SCALE)
            d.ellipse((p[0] - 5 * SCALE, p[1] - 5 * SCALE, p[0] + 5 * SCALE, p[1] + 5 * SCALE), fill=rgba(primary, 180), outline=rgba(accent, 210))
        d.polygon(star(cx, cy, 13 * SCALE, 5 * SCALE, 3, -math.pi / 2), fill=rgba(secondary, 235))

    elif kind == "chronos":
        for r in (19, 30, 40):
            box = (cx - r * SCALE, cy - r * SCALE, cx + r * SCALE, cy + r * SCALE)
            d.arc(box, start=math.degrees(spin * (1 + r / 40)), end=math.degrees(spin * (1 + r / 40) + 240), fill=rgba(primary if r != 30 else secondary, 150), width=2 * SCALE)
        d.polygon([(cx, cy - 24 * SCALE), (cx + 12 * SCALE, cy), (cx, cy + 24 * SCALE), (cx - 12 * SCALE, cy)], fill=rgba((10, 22, 8), 230), outline=rgba(primary, 255))
        d.line((cx, cy - 18 * SCALE, cx, cy + 18 * SCALE), fill=rgba(accent, 180), width=2 * SCALE)

    elif kind == "atlas":
        rock = polygon(cx, cy + 2 * SCALE, 27 * SCALE, 7, spin * 0.2, 1.08)
        d.polygon(rock, fill=rgba((36, 12, 8), 245), outline=rgba(primary, 255))
        for i in range(5):
            a = -math.pi / 2 + (i - 2) * 0.35
            d.line((cx, cy, *pt(cx, cy, (18 + i * 4) * SCALE, a + math.sin(phase + i) * 0.1)), fill=rgba(secondary if i % 2 else accent, 170), width=2 * SCALE)
        for i in range(5):
            p = pt(cx, cy, 40 * SCALE, spin + i * math.tau / 5)
            d.ellipse((p[0] - 3 * SCALE, p[1] - 3 * SCALE, p[0] + 3 * SCALE, p[1] + 3 * SCALE), fill=rgba(primary, 150))

    else:
        d.ellipse((cx - core_r, cy - core_r, cx + core_r, cy + core_r), fill=rgba(primary, 210), outline=rgba(accent, 255), width=3 * SCALE)

    for i in range(6):
        a = -phase * 1.3 + i * math.tau / 6
        p = pt(cx, cy, (49 + math.sin(phase + i) * 2) * SCALE, a)
        d.ellipse((p[0] - 1.6 * SCALE, p[1] - 1.6 * SCALE, p[0] + 1.6 * SCALE, p[1] + 1.6 * SCALE), fill=rgba(accent if i % 2 else primary, 150))

    img = img.resize((FRAME, FRAME), Image.Resampling.LANCZOS)
    return img


def build_sheet(skin_id: str, kind: str, primary, secondary, accent) -> Image.Image:
    sheet = Image.new("RGBA", (FRAME * COLS, FRAME * ROWS), (0, 0, 0, 0))
    for frame_index in range(COLS * ROWS):
        frame = draw_skin_frame(skin_id, kind, primary, secondary, accent, frame_index)
        x = (frame_index % COLS) * FRAME
        y = (frame_index // COLS) * FRAME
        sheet.alpha_composite(frame, (x, y))
    return sheet


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for skin_id, kind, primary, secondary, accent in SKINS:
        sheet = build_sheet(skin_id, kind, primary, secondary, accent)
        sheet.save(OUT_DIR / f"{skin_id}.png")
        print(f"generated {OUT_DIR / f'{skin_id}.png'}")


if __name__ == "__main__":
    main()
