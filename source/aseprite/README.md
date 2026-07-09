# Aseprite Source Files

Place `.aseprite` / `.ase` files here. The factory exports them to `assets/sprites/`.

## Workflow

1. Approve concept in `concepts/<entity>/`
2. Create/redraw in Aseprite using `docs/aseprite/` spec
3. Save source file here: `source/aseprite/mudbelly_body.aseprite`
4. Tag animations (idle, tongue_lash, etc.) per spec
5. Export:

```bash
./tools/zf export
./tools/zf validate
./tools/zf viewer
```

## CLI (manual)

Options **before** the file path:

```bash
aseprite -b \
  --split-tags \
  --sheet-type horizontal \
  --sheet assets/sprites/mudbelly_body.png \
  --data assets/sprites/mudbelly_body.json \
  --format json-hash \
  source/aseprite/mudbelly_body.aseprite
```

Or use `./tools/zf export` to batch all files in this folder.

## Naming

Match output to game loader expectations:

- `mudbelly_idle.aseprite` → `assets/sprites/mudbelly_idle.png`
- Or one file with tags → split-tags exports per tag (configure in export script)

See `tools/zf export` for current batch behavior.
