#!/usr/bin/env python3
"""Validate Zard Fighters assets and regenerate manifest.json."""

from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPRITES = ROOT / "assets" / "sprites"
CONCEPTS = ROOT / "concepts"
SOURCE = ROOT / "source" / "aseprite"
MANIFEST = ROOT / "assets" / "manifest.json"

# {entity}_{anim}.png + optional .json
SPRITE_RE = re.compile(r"^[a-z][a-z0-9_]*\.(png|json)$")
NAMING_RE = re.compile(
    r"^(mudbelly|wizard|projectile|icon|vfx|prop|ui)_[a-z0-9_]+\.(png|json)$"
)


def load_json(path: Path) -> dict | None:
    try:
        return json.loads(path.read_text())
    except (json.JSONDecodeError, OSError) as e:
        return {"__error__": str(e)}


def validate_sprites() -> list[str]:
    errors: list[str] = []
    warnings: list[str] = []

    if not SPRITES.exists():
        errors.append("assets/sprites/ does not exist")
        return errors

    pngs = sorted(SPRITES.glob("*.png"))
    for png in pngs:
        name = png.name
        if not NAMING_RE.match(name):
            warnings.append(f"Naming convention: {name} (expected entity_anim.png)")

        json_path = png.with_suffix(".json")
        if json_path.exists():
            data = load_json(json_path)
            if isinstance(data, dict) and "__error__" in data:
                errors.append(f"Invalid JSON: {json_path.name} — {data['__error__']}")
            elif data:
                frames = data.get("frames", {})
                meta = data.get("meta", {})
                if not frames:
                    warnings.append(f"No frames in {json_path.name}")
                size = meta.get("size", {})
                if size and png.exists():
                    # Basic sanity — don't fail on size mismatch for trimmed sheets
                    pass
        else:
            if not name.startswith("icon_"):
                warnings.append(f"Missing JSON sheet data for {name}")

    # Orphan JSON files
    for j in SPRITES.glob("*.json"):
        if not j.with_suffix(".png").exists():
            errors.append(f"Orphan JSON (no PNG): {j.name}")

    for w in warnings:
        print(f"  WARN: {w}")
    return errors


def build_manifest() -> dict:
    sprites_dir = SPRITES
    concepts_dir = CONCEPTS
    source_dir = SOURCE

    sprites = []
    if sprites_dir.exists():
        for png in sorted(sprites_dir.glob("*.png")):
            entry = {
                "id": png.stem,
                "path": str(png.relative_to(ROOT)),
                "hasJson": png.with_suffix(".json").exists(),
                "bytes": png.stat().st_size,
            }
            sprites.append(entry)

    concepts = []
    if concepts_dir.exists():
        for entity_dir in sorted(concepts_dir.iterdir()):
            if not entity_dir.is_dir():
                continue
            for img in sorted(entity_dir.glob("*.png")):
                concepts.append({
                    "entity": entity_dir.name,
                    "file": str(img.relative_to(ROOT)),
                    "version": img.stem,
                })

    sources = []
    if source_dir.exists():
        for f in sorted(source_dir.glob("*")):
            if f.suffix in (".ase", ".aseprite"):
                sources.append(str(f.relative_to(ROOT)))

    return {
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "project": "zard-fighters-love",
        "pipeline": "concept → aseprite → export → validate → viewer",
        "sprites": sprites,
        "concepts": concepts,
        "asepriteSources": sources,
        "requiredAnimations": {
            "mudbelly_toad": [
                "idle", "tongue_windup", "tongue_lash", "hop_windup", "hop_slam",
                "wart_spit", "croak_push", "belly_inflate", "bellyquake",
                "flee_leap", "defeated",
            ],
            "wizard": ["idle", "walk", "cast", "dodge"],
        },
    }


def check_coverage(manifest: dict) -> list[str]:
    warnings = []
    present = {s["id"] for s in manifest["sprites"]}
    for anim in manifest["requiredAnimations"].get("mudbelly_toad", []):
        key = f"mudbelly_{anim}"
        if key not in present:
            warnings.append(f"Missing sprite: {key}")
    for anim in manifest["requiredAnimations"].get("wizard", []):
        key = f"wizard_{anim}"
        if key not in present:
            warnings.append(f"Missing sprite: {key}")
    return warnings


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Zard Fighters assets")
    parser.add_argument("--manifest-only", action="store_true")
    args = parser.parse_args()

    print("[validate] Zard Fighters asset factory")

    manifest = build_manifest()
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST.write_text(json.dumps(manifest, indent=2) + "\n")
    print(f"  Manifest: {MANIFEST.relative_to(ROOT)} ({len(manifest['sprites'])} sprites, {len(manifest['concepts'])} concepts)")

    if args.manifest_only:
        return 0

    errors = validate_sprites()
    warnings = check_coverage(manifest)

    for w in warnings:
        print(f"  WARN: {w}")
    for e in errors:
        print(f"  ERROR: {e}")

    if errors:
        print(f"\n[validate] FAILED ({len(errors)} error(s))")
        return 1

    print(f"\n[validate] OK ({len(manifest['sprites'])} sprites)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
