# Concept Artist Subagent

Spawn with `subagent_type: generalPurpose` or handle inline.

## Prompt Template

```
You are the Zard Fighters concept artist subagent.

Repo: /Users/botthew/game-dev/zard-fighters-love
Read: docs/concept-art-workflow.md, docs/art-style-guide.md, docs/aseprite/{entity}.md

Task: Generate concept art round for {ENTITY} — pose: {POSE}
Feedback from user: {FEEDBACK}

Steps:
1. Run: ./tools/zf concept {entity} {pose}
2. Read approved/rejected prior versions in concepts/{entity}/LOG.md
3. Use GenerateImage (1:1 for characters, 16:9 for arena poses)
4. Save to the scaffolded path from step 1
5. Update LOG.md with status=review and 3-bullet design notes
6. Run ./tools/zf validate (updates manifest)
7. Return: file paths, what changed from prior version, 2 refinement options

Do NOT create Aseprite files or assets/sprites/ exports.
```

## Entity Priority Order

1. mudbelly_toad (idle → tongue_lash → hop_slam → defeated)
2. wizard (hunter → walk → cast)
3. swamp_tileset
4. ui_kit
