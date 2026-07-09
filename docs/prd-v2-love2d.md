# Zard Fighters — Real-Time Twin-Stick Top-Down MVP (Love2D)

## Product Summary

Build a **desktop-native Love2D game (macOS first)**: a real-time, top-down 2D wizard monster-hunting game.

This is not a turn-based game. This is not a tactical grid game. This is not a card battler. This is a live action top-down twin-stick-style monster hunt game.

The player controls a wizard in real time, moves around a swamp arena, aims spells, dodges attacks, fights a large monster, earns monster parts, unlocks wizard gear, and returns to a cozy wizard camp hub with progress saved.

The first playable vertical slice should focus on one complete hunt:

Create wizard → enter wizard camp → choose staff + two spells → start Mudbelly Toad hunt → fight in real time → monster flees → chase event → final arena fight → defeat monster → earn parts → unlock hat/robe/staff → return to hub with saved progress.

## Core Fantasy

You are a goofy little wizard monster hunter.

Before a hunt, you choose:

- 1 staff
- 2 active spells
- 1 hat
- 1 robe

Then you enter a dangerous biome and fight a huge colorful monster in real-time top-down combat.

The vibe is: **Monster Hunter meets silly wizard arcade combat.**

Players should feel like they are running around, dodging, firing spells, kiting a monster, breaking monster parts, and earning ridiculous wizard fashion.

## Critical Combat Direction

The game must use real-time top-down movement and combat.

The player should be able to:

- move freely around the arena
- aim attacks manually
- fire staff projectiles
- cast spells with cooldowns
- dodge or dash away from attacks
- avoid monster projectiles and area attacks
- damage specific monster parts
- win through positioning, timing, and spell choice

Do not build combat as: turn-based, grid-based, tile-based tactics, menu-driven combat, card combat, or dice combat.

The combat should feel closer to: a top-down arcade action game, a twin-stick shooter, a real-time boss fight, or a simple 2D action RPG arena fight.

## Target Platform

**Primary:** macOS desktop app via Love2D 11.x

**Secondary (post-MVP):** Windows/Linux builds packaged for itch.io

**Window:** 1280×720 default, resizable, integer-scaled pixel art (no blurry upscale)

**Out of scope for MVP:** browser, mobile touch controls, native mobile app

## Control Scheme

**Primary: keyboard + mouse**

- WASD / Arrow Keys: move wizard
- Mouse cursor: aim
- Left click: staff attack
- Q: Spell 1
- E: Spell 2
- Space: dodge/dash
- Esc: pause/menu

**Nice-to-have:** gamepad twin-stick via Love2D `joystick` API (not MVP blocker)

## Tech Stack

- **Engine:** Love2D 11.5+
- **Language:** Lua 5.1 (Love2D's embedded LuaJIT)
- **Art:** Aseprite → PNG spritesheets + JSON frame data
- **Animation:** `anim8` library
- **Collision:** `bump.lua` (AABB) for arena/obstacles
- **State machine:** lightweight scene manager
- **Save:** JSON + `love.filesystem`
- **Audio (nice-to-have):** `.ogg` via `love.audio`

## Art Pipeline

- Base pixel unit: **32px**
- **Concept-first:** image gen → refine loop → Aseprite → Love2D viewer (see `docs/concept-art-workflow.md`)
- Export convention: `{entity}_{anim}.png` + `{entity}_{anim}.json` (Aseprite JSON data format)
- Naming: `mudbelly_idle`, `wizard_walk`, `ui_button_hover`, etc.
- Color palette: shared 32–48 color master palette (swamp/wizard theme)
- Preview: Love2D `sprite_viewer` scene hot-reloads assets from `assets/sprites/`

## Repository Layout

```
zard-fighters-love/
├── main.lua
├── conf.lua
├── docs/
│   ├── prd-v2-love2d.md
│   └── art-style-guide.md
├── assets/
│   ├── sprites/
│   ├── tilesets/
│   ├── fonts/
│   └── audio/
├── data/
├── src/
│   ├── scenes/
│   ├── entities/
│   ├── systems/
│   └── lib/
└── tools/
```

## Design Pillars

1. **Real-time wizard action** — active, immediate, kinetic
2. **Simple loadout, not complex inventory** — 1 staff, 2 spells, 1 hat, 1 robe
3. **Monsters are the content** — strong silhouettes, readable attacks, breakable parts
4. **Visible progression** — cosmetics unlock after hunts
5. **Expandable content system** — data-driven configs for all content types
6. **Fast hunt loop** — hub to action quickly

## Game Structure

1. Title screen
2. Wizard creation
3. Cozy wizard camp hub
4. Loadout screen
5. Mission board
6. Real-time Mudbelly Toad hunt
7. Chase event
8. Final arena fight
9. Victory/failure screen
10. Reward unlock screen
11. Persistent save/load
12. Sprite preview scene (animation QA)

## Wizard Creation

Required: wizard name, robe color, starter hat, simple avatar/portrait preview.

Starting title: **Apprentice Beastmancer**

Starting items: Twig Staff, Bent Starter Hat, Plain Apprentice Robe

Starting spell pool: Fireball, Mend, Frost Puff (choose 2 active before hunt)

## Loadout System

Before each hunt: 1 Staff, 2 Active Spells, 1 Hat, 1 Robe

### Staffs

- **Twig Staff** (starter): single magic bolt, medium speed/damage — fully implemented
- **Spark Staff** (locked preview): fast low-damage sparks
- **Beam Staff** (locked preview): piercing beam projectile
- **Slime Staff** (unlock): basic attack may slow enemies

### Spells

- **Fireball** (damage): slow projectile, explodes on impact, area damage
- **Mend** (healing): restores wizard HP
- **Frost Puff** (control): short-range icy burst, slows monster briefly

## Hub

Clickable cozy wizard camp with: Mission Board, Loadout, Hat Chest, Robe Rack, Staff Stand, Bestiary, Trophy Shelf.

MVP priority: Mission Board, Loadout, Bestiary, basic unlock display.

## Mission Board

**Mission: Mudbelly Toad** — Swamp, ★★, Pursuit Hunt, 2 arenas, 10–20 min

Rewards: Toad Slime, Sticky Tongue, Bog Wart, Toad Hide, Rare Bog Amber

Unlocks: Mudbelly Hat, Bog Robe, Slime Staff

## Real-Time Combat System

Combat is live, real-time, top-down. Includes: free movement, aiming, projectiles, spell cooldowns, dodge/dash, monster telegraphs, monster AI, player/monster HP, breakable parts, victory/failure states.

Arena: irregular swamp clearing, obstacles, mud zones (slow), poison puddles (DoT).

## Monster: Mudbelly Toad

Giant swamp monster — huge belly, long tongue, tiny angry eyes, warty back, magical slime glow.

**Health:** 100 HP total. Area 1 ends at 50 HP. Final phase at 25% HP in Area 2.

### Breakable Parts

- **Tongue** — reduces Tongue Lash; Sticky Tongue reward; Toadbreaker Cap
- **Belly Sac** — weakens poison; Bog Wart/Amber rewards; Bog Robe
- **Hind Legs** — reduces Hop Slam; Toad Hide rewards

### Attacks

1. **Tongue Lash** — line telegraph, pull on hit
2. **Hop Slam** — circular danger zone, mud puddles on impact
3. **Wart Spit** — poison blobs create DoT puddles
4. **Croak Push** (Area 2) — expanding shockwave, knockback
5. **Bellyquake** (final phase) — ground eruptions, heavy damage

## Hunt Structure

**Area 1: Bog Clearing** — Tongue Lash, Hop Slam, Wart Spit. Flee at 50% HP.

**Chase Event** — choice screen (implement 2+ of: Follow Fast, Gather Glow Herbs, Vine Snare, Study Slime Trail)

**Area 2: Sinking Pond** — larger arena, Croak Push, Bellyquake at 25% HP.

## Victory / Failure

Victory: Mudbelly reaches 0 HP. Rewards materials + unlocks.

Failure: wizard reaches 0 HP. Small consolation rewards, no progress deletion.

## Save System

Progress persists via `save.dat` using Love2D `love.filesystem`.

macOS save path: `~/Library/Application Support/LOVE/zard-fighters-love/`

Saves: wizard name, loadout, unlocks, materials, bestiary, hunt stats.

## Scalable Content Architecture

Data-driven Lua tables in `data/` for: monsters, attacks, parts, biomes, arenas, missions, staffs, spells, hats, robes, materials, rewards, status effects.

See `data/` directory for schema implementations.

## Prototype Scope

### Must Have

- Love2D desktop build (macOS)
- Sprite preview scene for animation QA
- Real-time top-down movement, aiming, attacking
- Staff projectile attack, 2+ active spells, dodge/dash
- Mudbelly Toad boss fight with telegraphed attacks
- Two-area pursuit hunt, chase choice screen
- Victory/failure, reward screen, at least one visible unlock
- Persistent progress, hub, mission board, loadout screen
- Scalable content/data structure

### Should Have

- Breakable monster parts, bestiary updates, spell cooldown UI
- Damage numbers, health bars, simple VFX
- Mud slowing, poison puddles, locked preview items

### Nice to Have

- Gamepad support, Golden Mudbelly variant, sound/particle effects
- Screen shake, multiple staffs/cosmetics, replay hunt button

### Out of Scope

- Browser, mobile touch, turn-based/grid combat, multiplayer
- Multiple monsters/biomes, procedural generation, complex inventory
- Deep crafting, online matchmaking

## First Playable Milestone

1. Start game → 2. Create wizard → 3. Enter camp → 4. Open loadout → 5. Choose Twig Staff → 6. Choose two spells → 7. Open Mission Board → 8. Start hunt → 9–12. Real-time combat → 13. Reduce to 50% HP → 14. Mudbelly flees → 15. Chase choice → 16. Final arena → 17. Win or fail → 18. Receive materials → 19. Unlock Mudbelly Hat → 20. Return to hub wearing hat → 21. Quit and relaunch game → 22. Progress persists

## Success Criteria

1. Clearly real-time action on macOS desktop
2. Responsive movement, aiming, shooting, dodging
3. Mudbelly Toad feels like a real boss
4. Attacks are readable and avoidable
5. Loadout choices feel meaningful
6. Victory unlocks visible reward
7. Hub is simple and stylish
8. Saved progress works across sessions
9. Codebase supports adding content via data files

## Developer Note

**Art-first:** sprites finalized in Aseprite (or placeholder pipeline) before combat integration. Use `sprite_viewer` scene to validate animations.

Prioritize feel over content volume. One fun real-time monster hunt beats five shallow screens. The central experience is live top-down wizard combat: move, aim, shoot, cast, dodge, survive, harvest, upgrade.
