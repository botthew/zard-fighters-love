# Zard Fighters (Love2D)

Desktop-native real-time twin-stick wizard monster-hunting game.

**Repo:** https://github.com/botthew/zard-fighters-love

## Requirements

- [Love2D 11.5+](https://love2d.org/)
- macOS (primary dev target)

```bash
brew install love
```

## Run

```bash
love .
```

Open sprite viewer directly:

```bash
love . sprite_viewer
```

## Art Workflow

**Concept-first** — don't jump straight to Aseprite:

1. Generate & refine concepts in `concepts/` (image gen + chat feedback)
2. Lock an approved reference
3. Redraw in Aseprite → export to `assets/sprites/`
4. Validate in Love2D sprite viewer

See [Concept Art Workflow](docs/concept-art-workflow.md). Engine placeholders auto-generate on first run for dev only.

## Asset Factory

```bash
./tools/zf doctor    # check toolchain
./tools/zf validate  # manifest + asset checks
make run             # play game (needs: brew install love)
```

Full factory docs: [docs/factory.md](docs/factory.md)

Cursor agents: skill at `.cursor/skills/zard-asset-factory/`, subagent playbooks in `agents/`.

## Project Structure

```
conf.lua          — Love2D config (1280×720, nearest filter)
main.lua          — Entry point, scene bootstrap
concepts/         — Image-gen design explorations (pre-Aseprite)
docs/             — PRD, art style guide, concept workflow
data/             — Monsters, spells, staffs, missions (Lua tables)
src/scenes/       — Title, hub, combat, loadout, etc.
src/entities/     — Player, monster, projectile
src/systems/      — Graphics, input, save, assets, animation
assets/sprites/   — PNG + Aseprite JSON spritesheets (final art)
tools/            — Placeholder sprite generator (dev only)
```

## Controls

| Key | Action |
|-----|--------|
| WASD | Move |
| Mouse | Aim |
| LMB | Staff attack |
| Q / E | Spell 1 / 2 |
| Space | Dodge |
| Esc | Pause / back |

## Save Location

macOS: `~/Library/Application Support/LOVE/zard-fighters-love/save.dat`

## Hunt Flow

Title → Create Wizard → Camp Hub → Loadout → Mission Board → Area 1 Combat → Chase Choice → Area 2 Combat → Rewards → Hub

## Docs

- [PRD (Love2D)](docs/prd-v2-love2d.md)
- [Art Style Guide](docs/art-style-guide.md)
- [Concept Art Workflow](docs/concept-art-workflow.md)
- [Asset Factory](docs/factory.md)
