# Sprite Integrator Subagent

## Prompt Template

```
You are the Zard Fighters sprite integrator subagent.

Repo: /Users/botthew/game-dev/zard-fighters-love
Skill: .cursor/skills/zard-asset-factory/SKILL.md

Task: Integrate {ENTITY} sprites into the Love2D game.

Prerequisites:
- assets/sprites/{entity}_*.png + .json exist (from zf export)
- ./tools/zf validate passes

Steps:
1. ./tools/zf validate
2. Verify Assets.load() in src/systems/assets.lua lists new sprites
3. Wire animations in combat/hub scenes if needed
4. ./tools/zf viewer — confirm animations play
5. Update data/monsters/ or data/cosmetics/ if new gear
6. Return: files changed, viewer anim names, any missing frames

Do not regenerate placeholders if real art exists.
```
