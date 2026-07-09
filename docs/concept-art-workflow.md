# Concept Art Workflow

Design before pixels. **No Aseprite exports until a concept is approved.**

## Pipeline

```
Image Gen concepts → Review & refine loop → Approved reference → Aseprite pixel art → Love2D sprite viewer
```

| Stage | Tool | Output |
|-------|------|--------|
| 1. Explore | Image generation (Cursor) | `concepts/{entity}/v{N}_*.png` |
| 2. Refine | Chat iteration — "more warts", "bigger belly", etc. | New concept versions |
| 3. Lock | Mark one concept `APPROVED` in this doc | Reference sheet |
| 4. Pixel | Aseprite manual trace/redraw | `assets/sprites/*.png` + `.json` |
| 5. Validate | `./tools/zf validate` + Love2D sprite viewer | Animation QA |

**Factory CLI:** `./tools/zf concept <entity> <pose>` scaffolds slots. See [factory.md](factory.md).

**Do not** run `tools/generate_sprites.lua` or commit placeholder sprites once real art begins for an entity. Placeholders exist only to unblock engine dev.

## Refinement Loop

1. Generate 1–3 concept variants per entity/pose
2. Review against silhouette checklist (see entity spec in `docs/aseprite/`)
3. Give feedback: what to keep, change, exaggerate
4. Regenerate until satisfied
5. Record approved version below
6. Only then open Aseprite

Typical iteration count: 2–5 rounds per entity.

## Folder Structure

```
concepts/
├── mudbelly_toad/
│   ├── idle_v1.png
│   ├── tongue_lash_v1.png
│   └── APPROVED.md          ← notes on locked design
├── wizard/
│   └── ...
└── README.md                ← this file (symlink or copy)
```

## Mudbelly Toad — Concept Log

| Version | File | Status | Notes |
|---------|------|--------|-------|
| v1 idle | `concepts/mudbelly_toad/idle_v1.png` | **review** | Initial silhouette explore |
| v1 tongue | `concepts/mudbelly_toad/tongue_lash_v1.png` | **review** | Attack readability test |

### Silhouette Checklist (from PRD)

- [ ] Squat giant toad
- [ ] Oversized belly with slime glow
- [ ] Long tongue (readable at small size)
- [ ] Warts on back
- [ ] Fat hind legs
- [ ] Tiny angry eyes
- [ ] Gross + funny, not scary-realistic

## Wizard — Concept Log

| Version | File | Status | Notes |
|---------|------|--------|-------|
| v1 | `concepts/wizard/hunter_v1.png` | **review** | Starter loadout explore |

## Feedback Prompts (copy-paste to refine)

**Mudbelly:**
- "Bigger belly, more slime glow"
- "Tongue needs to read at 128px — make it thicker"
- "More warts, angrier eyes"
- "Less realistic, more chunky pixel silhouette"

**Wizard:**
- "Hat more crooked and silly"
- "Robe color reads better as purple"
- "Staff orb needs to pop for aim direction"

## After Approval

1. Copy approved concept into Aseprite as reference layer (50% opacity)
2. Redraw at 32px grid (wizard) or 128px canvas (Mudbelly)
3. Export per `docs/art-style-guide.md`
4. Preview in Love2D sprite viewer
