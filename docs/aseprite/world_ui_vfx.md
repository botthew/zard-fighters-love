# World, UI & VFX — Aseprite Design Spec

## Swamp Tileset

File: `swamp_tileset.ase` — 256×256, 32×32 tiles in grid

| Tile | Animation | Notes |
|------|-----------|-------|
| grass | static | SwampGreen with MurkGreen dots |
| mud | static | MudBrown with WetMud puddle |
| water | static | PondBlue with edge variants |
| poison | 2 frames | Pulsing PoisonGreen + SlimeGlow |
| rock | static | Gray obstacle |
| mushroom | static | Glowing pink cap |

Export: `assets/tilesets/swamp.png` (replace generated tileset)

## Props (individual sprites)

- `prop_rock.png` — 32×32
- `prop_log.png` — 48×16
- `prop_mushroom.png` — 32×32
- `prop_reeds.png` — 16×32

## Spell VFX

| File | Size | Notes |
|------|------|-------|
| projectile_bolt.png | 8×8, 2f | Pink magic bolt |
| projectile_fireball.png | 12×12, 3f | Orange fire |
| projectile_poison.png | 10×10, 2f | Green blob |
| vfx_frost_burst.png | 32×32, 4f | Blue ice puff |
| vfx_explosion.png | 32×32, 4f | Fireball impact |

## Telegraph Overlays (drawn in-engine for MVP; art optional)

- `telegraph_line.png` — tongue lash indicator
- `telegraph_circle.png` — hop slam danger zone
- `telegraph_ring.png` — croak push shockwave

## HUD Elements

File: `ui_kit.ase`

| Element | Size |
|---------|------|
| hp_bar_frame | 104×14 |
| hp_bar_fill | 100×10 |
| spell_slot | 44×20 |
| dodge_slot | 50×20 |
| button_normal | 120×36 |
| button_hover | 120×36 |

## Menu Screens (full illustrations)

| Screen | Size | Notes |
|--------|------|-------|
| hub_camp.png | 640×360 | Cozy camp scene with hotspot zones |
| mission_board.png | 520×230 | Wooden board frame |
| chase_cards.png | 480×48 each | Choice card backgrounds |
| victory_banner.png | 400×80 | Hunt complete |
| failure_banner.png | 400×80 | Hunt failed |

## Hub Camp Hotspots (click regions in hub.lua)

| Zone | Approx Position | Action |
|------|-----------------|--------|
| Mission Board | 40, 200 | mission_board |
| Loadout | 40, 250 | loadout |
| Bestiary | 40, 300 | bestiary |
| Campfire | 400, 280 | decorative |
| Tent | 500, 200 | decorative |

## Font

Download [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) → `assets/fonts/press_start_2p.ttf`
