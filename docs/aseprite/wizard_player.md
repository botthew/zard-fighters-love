# Wizard Player — Aseprite Design Spec

## Source File

`wizard_layers.ase` — 32×32 canvas per frame

## Layers (composited at draw time)

| Layer | File suffix | Notes |
|-------|-------------|-------|
| Body | wizard_body | Skin, face — not tintable |
| Robe | wizard_robe | Tintable via robe color selection |
| Hat | wizard_hat | Swappable per hat item |
| Staff | wizard_staff | Rotates to aim angle at runtime |

## Animations

| Tag | Frames | Notes |
|-----|--------|-------|
| idle | 4 | Subtle bob |
| walk | 6 | 4-direction or single dir + flip |
| cast | 4 | Staff forward, magic glow |
| dodge | 3 | Lean/slide blur |
| hurt | 2 | Flash white |
| victory | 4 | Staff raised |

## Starter Gear Visuals

- **Bent Starter Hat** — crooked brown cone
- **Plain Apprentice Robe** — simple purple (tintable)
- **Twig Staff** — crooked brown stick, pink orb tip
- **Mudbelly Hat** (unlock) — green toad-face hat with eyes

## Export

```
assets/sprites/wizard_{anim}.png
assets/sprites/wizard_{anim}.json
```

Layer exports for cosmetics:
```
assets/sprites/hat_{id}.png
assets/sprites/robe_{id}.png
assets/sprites/staff_{id}.png
```

## Robe Colors

Player selects at creation: Purple `#5c3a8c`, Blue `#3a5c8c`, Red `#8c3a3a`

Apply as `love.graphics.setColor(r, g, b)` multiply on robe layer only.
