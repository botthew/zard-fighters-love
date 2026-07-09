---
name: zard-asset-factory
description: >-
  Zard Fighters Love2D asset and design factory. Use when creating game art,
  concepts, sprites, Aseprite exports, validating assets, running the sprite
  viewer, or spawning subagents for mudbelly/wizard/biome/UI work. Triggers on
  zard fighters, love2d sprites, concept art, aseprite export, asset pipeline,
  mudbelly toad design, sprite viewer, or ./tools/zf commands.
---

# Zard Fighters Asset Factory

Operate this repo as a **concept → refine → pixel → validate → preview** factory.

## Read First

| Doc | When |
|-----|------|
| [docs/concept-art-workflow.md](../../docs/concept-art-workflow.md) | Any new visual |
| [docs/art-style-guide.md](../../docs/art-style-guide.md) | Palette, 32px scale |
| [docs/aseprite/](../../docs/aseprite/) | Entity-specific specs |
| [agents/](../../agents/) | Subagent task templates |

## Factory CLI

Always prefer `./tools/zf` over ad-hoc commands:

```bash
./tools/zf doctor          # toolchain check
./tools/zf concept mudbelly_toad idle   # scaffold concept slot
./tools/zf export        # Aseprite → assets/sprites/
./tools/zf validate      # naming + manifest + coverage
./tools/zf viewer        # Love2D animation QA
./tools/zf run           # play game
./tools/zf watch         # auto-validate on file change
./tools/zf pack          # build .love
```

## Pipeline Stages

### 1. Concept (image gen — NOT final art)

- Run `./tools/zf concept <entity> <pose>` to scaffold version slot
- GenerateImage → save to `concepts/<entity>/<pose>_vN.png`
- Update `concepts/<entity>/LOG.md` status column
- **Do not** export to `assets/sprites/` until user approves

### 2. Aseprite (final pixel art)

- Approved concept as reference layer in Aseprite
- Source files: `source/aseprite/<entity>.aseprite`
- Export via `./tools/zf export` (not manual File→Export unless debugging)

### 3. Validate + Preview

```bash
./tools/zf export && ./tools/zf validate && ./tools/zf viewer
```

Press **R** in viewer to hot-reload after re-export.

## Naming Rules

```
assets/sprites/{entity}_{animation}.png
assets/sprites/{entity}_{animation}.json
```

Prefixes: `mudbelly_`, `wizard_`, `projectile_`, `icon_`, `vfx_`, `prop_`, `ui_`

## Subagent Delegation

Use Task tool with prompts from `agents/`:

| Task | Template file |
|------|---------------|
| New concept round | `agents/concept-artist.md` |
| Aseprite spec update | `agents/pixel-spec.md` |
| Sprite integration | `agents/sprite-integrator.md` |
| Combat feel pass | `agents/combat-feel.md` |

Always pass: entity name, PRD refs, palette hex values, approved concept path.

## Image Gen Prompts (Mudbelly)

Base template — adapt per pose:

```
Pixel art game boss, top-down 3/4 view, 32px style. Mudbelly Toad:
squat body, oversized glowing green slime belly, long pink tongue,
tiny angry red eyes, warty green back, fat hind legs. Gross, funny, dangerous.
Swamp background. Pose: {POSE}. No text.
```

## Data Integration

New gear/monsters → add Lua table under `data/`, register in `data/init.lua`.
Never hardcode stats in `src/scenes/combat.lua`.

## Install Toolchain (macOS)

```bash
brew install love
# Aseprite: https://www.aseprite.org/ (GUI app, CLI included)
brew install fswatch   # optional, for zf watch
```

## Anti-Patterns

- ❌ Skip concept approval → jump to Aseprite
- ❌ Put concepts directly in `assets/sprites/`
- ❌ Commit `.aseprite` to wrong folder (use `source/aseprite/`)
- ❌ Use linear filtering on pixel art
- ❌ Run `tools/generate_sprites` after real art exists (dev placeholders only)
