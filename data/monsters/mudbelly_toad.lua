return {
  id = "mudbelly_toad",
  name = "Mudbelly Toad",
  biome = "swamp",
  maxHealth = 100,
  spritePrefix = "mudbelly",
  fleeThreshold = 0.5,
  finalPhaseThreshold = 0.25,
  parts = {
    {id = "tongue", name = "Tongue", maxDurability = 30, hitZone = "front"},
    {id = "belly_sac", name = "Belly Sac", maxDurability = 40, hitZone = "center"},
    {id = "hind_legs", name = "Hind Legs", maxDurability = 35, hitZone = "rear"},
  },
  attacks = {
  area1 = {"tongue_lash", "hop_slam", "wart_spit"},
    area2 = {"tongue_lash", "hop_slam", "wart_spit", "croak_push"},
    finalPhase = {"bellyquake"},
  },
  phaseThresholds = {flee = 0.5, final = 0.25},
  lootTable = {
    {id = "toad_slime", min = 2, max = 5, chance = 1.0},
    {id = "sticky_tongue", min = 0, max = 1, chance = 0.6},
    {id = "bog_wart", min = 0, max = 2, chance = 0.5},
    {id = "toad_hide", min = 0, max = 1, chance = 0.4},
    {id = "bog_amber", min = 0, max = 1, chance = 0.1},
  },
  unlockRewards = {"mudbelly_hat", "bog_robe"},
}
