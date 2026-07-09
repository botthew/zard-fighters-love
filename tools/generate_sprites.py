#!/usr/bin/env python3
"""Generate placeholder pixel-art sprites without Love2D (dev only)."""

from __future__ import annotations

import json
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "sprites"
TILESET = ROOT / "assets" / "tilesets"

# Palette as 0-255 RGB
PAL = {
    "bog_black": (26, 31, 20),
    "swamp_green": (61, 92, 42),
    "murk_green": (42, 64, 32),
    "mud_brown": (92, 64, 48),
    "wet_mud": (61, 42, 32),
    "pond_blue": (42, 74, 92),
    "poison_green": (74, 140, 48),
    "slime_glow": (122, 204, 64),
    "toad_green": (74, 122, 48),
    "toad_belly": (138, 184, 72),
    "toad_wart": (58, 80, 32),
    "toad_eye": (232, 48, 48),
    "tongue_pink": (216, 72, 120),
    "robe_purple": (92, 58, 140),
    "skin": (212, 168, 120),
    "hat_brown": (108, 74, 42),
    "magic_pink": (232, 120, 200),
    "magic_orange": (232, 120, 48),
    "magic_blue": (120, 184, 232),
}


def write_png(path: Path, pixels: list[list[tuple[int, int, int, int]]]) -> None:
    """Write RGBA pixels to PNG without external deps (fallback if no PIL)."""
    try:
        from PIL import Image

        h, w = len(pixels), len(pixels[0])
        img = Image.new("RGBA", (w, h))
        flat = [c for row in pixels for c in row]
        img.putdata(flat)
        path.parent.mkdir(parents=True, exist_ok=True)
        img.save(path)
        return
    except ImportError:
        pass

    h, w = len(pixels), len(pixels[0])
    raw = b"".join(
        b"\x00" + bytes(pixels[y][x][:3]) for y in range(h) for x in range(w)
    )
    def chunk(tag: bytes, data: bytes) -> bytes:
        crc = zlib.crc32(tag + data) & 0xFFFFFFFF
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)


def blank(w: int, h: int) -> list[list[tuple[int, int, int, int]]]:
    return [([(0, 0, 0, 0)] * w) for _ in range(h)]


def fill_rect(px, x, y, rw, rh, color):
    h, w = len(px), len(px[0])
    for py in range(max(0, y), min(h, y + rh)):
        for px_x in range(max(0, x), min(w, x + rw)):
            px[py][px_x] = color


def fill_ellipse(px, cx, cy, rx, ry, color):
    h, w = len(px), len(px[0])
    for y in range(max(0, cy - ry), min(h, cy + ry + 1)):
        for x in range(max(0, cx - rx), min(w, cx + rx + 1)):
            dx, dy = (x - cx) / max(rx, 1), (y - cy) / max(ry, 1)
            if dx * dx + dy * dy <= 1:
                px[y][x] = color


def draw_outline(px):
    h, w = len(px), len(px[0])
    outline = (*PAL["bog_black"], 255)
    copy = [row[:] for row in px]
    for y in range(h):
        for x in range(w):
            if copy[y][x][3] > 128:
                for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + ox, y + oy
                    if 0 <= nx < w and 0 <= ny < h and copy[ny][nx][3] < 128:
                        px[ny][nx] = outline


def draw_mudbelly(frame_w: int, frame_h: int, frame_idx: int, anim: str):
    px = blank(frame_w, frame_h)
    cx, cy = frame_w // 2, frame_h // 2 + 10
    breath = int(math.sin(frame_idx * 1.5) * 3) if anim == "idle" else 0
    crouch = 8 if anim in ("hop_windup", "hop_slam") else 0
    inflate = frame_idx * 4 if anim in ("belly_inflate", "bellyquake") else 0

    fill_ellipse(px, cx, cy + 20, 40, 8, (0, 0, 0, 76))
    fill_ellipse(px, cx - 28, cy + 20 - crouch, 14, 18, (*PAL["toad_green"], 255))
    fill_ellipse(px, cx + 28, cy + 20 - crouch, 14, 18, (*PAL["toad_green"], 255))
    fill_ellipse(px, cx, cy - crouch, 44, 36 + breath + inflate, (*PAL["toad_green"], 255))
    fill_ellipse(px, cx, cy + 5 - crouch, 30, 24 + breath + inflate, (*PAL["toad_belly"], 255))
    for wx, wy in ((cx - 20, cy - 10), (cx + 15, cy - 5), (cx - 5, cy + 10), (cx + 22, cy + 8)):
        fill_ellipse(px, wx, wy - crouch, 4, 3, (*PAL["toad_wart"], 255))
    fill_ellipse(px, cx - 14, cy - 18 - crouch, 6, 5, (255, 255, 255, 255))
    fill_ellipse(px, cx + 14, cy - 18 - crouch, 6, 5, (255, 255, 255, 255))
    fill_ellipse(px, cx - 14, cy - 18 - crouch, 3, 3, (*PAL["toad_eye"], 255))
    fill_ellipse(px, cx + 14, cy - 18 - crouch, 3, 3, (*PAL["toad_eye"], 255))

    if anim in ("tongue_lash", "tongue_windup"):
        length = frame_idx * 8 if anim == "tongue_windup" else 50 + frame_idx * 5
        for i in range(length):
            fill_ellipse(px, cx + i, cy - 5 - crouch, 4, 3, (*PAL["tongue_pink"], 255))

    if anim == "defeated":
        fill_ellipse(px, cx, cy + 15, 50, 20, (*PAL["toad_green"], 255))

    draw_outline(px)
    return px


def draw_wizard(frame_w: int, frame_h: int, frame_idx: int, anim: str):
    px = blank(frame_w, frame_h)
    cx, cy = frame_w // 2, frame_h // 2 + 4
    bob = int(math.sin(frame_idx * 2) * 2) if anim == "walk" else 0
    dodge = frame_idx * 4 if anim == "dodge" else 0

    fill_ellipse(px, cx, frame_h - 4, 8, 3, (0, 0, 0, 76))
    fill_ellipse(px, cx - dodge, cy + bob, 10, 12, (*PAL["robe_purple"], 255))
    fill_rect(px, cx - 8 - dodge, cy - 2 + bob, 16, 14, (*PAL["robe_purple"], 255))
    fill_ellipse(px, cx - dodge, cy - 8 + bob, 7, 7, (*PAL["skin"], 255))
    fill_rect(px, cx - 9 - dodge, cy - 18 + bob, 18, 6, (*PAL["hat_brown"], 255))
    fill_rect(px, cx - 6 - dodge, cy - 24 + bob, 12, 8, (*PAL["hat_brown"], 255))
    angle = -0.5 + frame_idx * 0.1
    sx, sy = cx + 10 - dodge, cy + bob
    for i in range(17):
        px_x = int(sx + math.cos(angle) * i)
        py_y = int(sy + math.sin(angle) * i)
        if 0 <= px_x < frame_w and 0 <= py_y < frame_h:
            px[py_y][px_x] = (*PAL["hat_brown"], 255)
    fill_ellipse(px, int(sx + math.cos(angle) * 17), int(sy + math.sin(angle) * 17), 3, 3, (*PAL["magic_pink"], 255))
    draw_outline(px)
    return px


def make_sheet(draw_fn, fw, fh, count, anim) -> list[list[tuple]]:
    return [draw_fn(fw, fh, i + 1, anim) for i in range(count)]


def write_sheet(name: str, frames: list, fw: int, fh: int) -> None:
    count = len(frames)
    sheet_w, sheet_h = fw * count, fh
    sheet = blank(sheet_w, sheet_h)
    for i, frame in enumerate(frames):
        for y in range(fh):
            for x in range(fw):
                sheet[y][i * fw + x] = frame[y][x]
    png_path = OUT / f"{name}.png"
    write_png(png_path, sheet)

    frame_entries = {}
    for i in range(count):
        frame_entries[f"frame_{i}"] = {
            "frame": {"x": i * fw, "y": 0, "w": fw, "h": fh},
            "duration": 100,
        }
    tag_name = name.split("_", 1)[-1] if "_" in name else "default"
    data = {
        "frames": frame_entries,
        "meta": {
            "size": {"w": sheet_w, "h": sheet_h},
            "frameTags": [{"name": tag_name, "from": 0, "to": count - 1, "direction": "forward"}],
        },
    }
    (OUT / f"{name}.json").write_text(json.dumps(data, indent=2) + "\n")


def draw_tile(ttype: str) -> list:
    px = blank(32, 32)
    colors = {
        "grass": PAL["swamp_green"],
        "mud": PAL["mud_brown"],
        "water": PAL["pond_blue"],
        "poison": PAL["poison_green"],
        "rock": (89, 89, 82),
        "mushroom": (179, 77, 128),
    }
    fill_rect(px, 0, 0, 32, 32, (*colors.get(ttype, PAL["swamp_green"]), 255))
    if ttype == "mud":
        fill_ellipse(px, 16, 20, 8, 4, (*PAL["wet_mud"], 255))
    elif ttype == "rock":
        fill_ellipse(px, 16, 18, 12, 10, (*colors["rock"], 255))
        draw_outline(px)
    elif ttype == "mushroom":
        fill_rect(px, 14, 16, 4, 12, (204, 191, 153, 255))
        fill_ellipse(px, 16, 12, 10, 8, (*colors["mushroom"], 255))
    return px


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    TILESET.mkdir(parents=True, exist_ok=True)

    sprites = [
        ("mudbelly_idle", 96, 80, 4, "idle", "mudbelly"),
        ("mudbelly_tongue_windup", 96, 80, 3, "tongue_windup", "mudbelly"),
        ("mudbelly_tongue_lash", 96, 80, 4, "tongue_lash", "mudbelly"),
        ("mudbelly_hop_windup", 96, 80, 3, "hop_windup", "mudbelly"),
        ("mudbelly_hop_slam", 96, 80, 5, "hop_slam", "mudbelly"),
        ("mudbelly_wart_spit", 96, 80, 4, "idle", "mudbelly"),
        ("mudbelly_croak_push", 96, 80, 6, "idle", "mudbelly"),
        ("mudbelly_belly_inflate", 96, 80, 4, "belly_inflate", "mudbelly"),
        ("mudbelly_bellyquake", 96, 80, 6, "bellyquake", "mudbelly"),
        ("mudbelly_flee_leap", 96, 80, 5, "hop_slam", "mudbelly"),
        ("mudbelly_defeated", 96, 80, 4, "defeated", "mudbelly"),
        ("wizard_idle", 32, 32, 4, "idle", "wizard"),
        ("wizard_walk", 32, 32, 6, "walk", "wizard"),
        ("wizard_cast", 32, 32, 4, "idle", "wizard"),
        ("wizard_dodge", 32, 32, 3, "dodge", "wizard"),
    ]

    for name, fw, fh, count, anim, kind in sprites:
        if kind == "mudbelly":
            frames = make_sheet(draw_mudbelly, fw, fh, count, anim)
        else:
            frames = make_sheet(draw_wizard, fw, fh, count, anim)
        write_sheet(name, frames, fw, fh)
        print(f"  {name}.png ({count} frames)")

    # Projectiles
    for name, size, color in [
        ("projectile_bolt", 8, PAL["magic_pink"]),
        ("projectile_fireball", 12, PAL["magic_orange"]),
        ("projectile_poison", 10, PAL["poison_green"]),
    ]:
        frames = []
        for _ in range(2 if size < 12 else 3):
            px = blank(size, size)
            fill_ellipse(px, size // 2, size // 2, size // 2 - 1, size // 2 - 1, (*color, 255))
            frames.append(px)
        write_sheet(name, frames, size, size)

    # Icons
    for name, color in [
        ("icon_fireball", PAL["magic_orange"]),
        ("icon_mend", PAL["slime_glow"]),
        ("icon_frost", PAL["magic_blue"]),
        ("icon_twig_staff", PAL["hat_brown"]),
        ("icon_mudbelly_hat", PAL["toad_green"]),
        ("icon_toad_slime", PAL["slime_glow"]),
    ]:
        px = blank(32, 32)
        fill_rect(px, 4, 4, 24, 24, (*color, 255))
        draw_outline(px)
        write_png(OUT / f"{name}.png", px)

    # Tileset
    tiles = ["grass", "mud", "water", "poison", "rock", "mushroom"]
    sheet = blank(32 * len(tiles), 32)
    for i, t in enumerate(tiles):
        tile = draw_tile(t)
        for y in range(32):
            for x in range(32):
                sheet[y][i * 32 + x] = tile[y][x]
    write_png(TILESET / "swamp.png", sheet)

    print(f"\nGenerated {len(list(OUT.glob('*.png')))} sprites → {OUT}")


if __name__ == "__main__":
    main()
