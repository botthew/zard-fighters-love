# Mudbelly Toad — Aseprite Design Spec

Replace placeholder sprites in `assets/sprites/mudbelly_*.png` with art from this spec.

## Source File

`mudbelly_body.ase` — 128×128 canvas per frame

## Silhouette Checklist

- [ ] Squat giant toad body
- [ ] Oversized belly (center mass)
- [ ] Long extendable tongue
- [ ] Warts on back
- [ ] Fat hind legs
- [ ] Magical slime glow on belly

## Color Reference

See `docs/art-style-guide.md` — ToadGreen, ToadBelly, ToadWart, ToadEye, TonguePink, SlimeGlow

## Animation Tags (export each as separate sheet or one combined sheet)

| Tag | Frames | FPS | Notes |
|-----|--------|-----|-------|
| idle | 4 | 6 | Belly breathing, occasional blink |
| tongue_windup | 3 | 8 | Cheeks puff, eyes narrow |
| tongue_lash | 4 | 10 | Tongue extends toward player |
| hop_windup | 3 | 8 | Crouch, compress legs |
| hop_slam | 5 | 12 | Arc up, slam, mud splash frame |
| wart_spit | 4 | 10 | Cheeks inflate, spit forward |
| croak_push | 6 | 8 | Mouth wide, shockwave frame |
| belly_inflate | 4 | 6 | Belly swells, slime glow intensifies |
| bellyquake | 6 | 10 | Shake frames, ground crack overlay |
| flee_leap | 5 | 10 | Turn, big hop |
| defeated | 4 | 6 | Deflate, flop, X eyes |

## Breakable Part Overlays

Draw as separate layers within the same file:

| Part | Position | Broken Visual |
|------|----------|---------------|
| tongue | Front of mouth | Short stub |
| belly_sac | Center belly | Deflated, dark |
| hind_legs | Bottom rear | Cracked, splayed |

## Export

```
File → Export Sprite Sheet
  Sheet type: Horizontal
  Output: assets/sprites/mudbelly_{tag}.png + .json
  JSON format: Hash
```

## Hitbox Data

Manual hitboxes in `data/hitboxes/mudbelly.lua` (optional overlay in sprite viewer):

- Body: 80×70 centered
- Tongue zone: front 30px arc
- Belly zone: center 40×30
- Legs zone: rear bottom 40×20
