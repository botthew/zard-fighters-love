return {
  id = "bog_clearing",
  name = "Bog Clearing",
  biome = "swamp",
  width = 600,
  height = 400,
  playerSpawn = {x = 100, y = 200},
  monsterSpawn = {x = 450, y = 200},
  boundaries = {x = 20, y = 20, w = 560, h = 360},
  obstacles = {
    {x = 200, y = 100, w = 32, h = 32, type = "rock"},
    {x = 350, y = 280, w = 32, h = 32, type = "rock"},
    {x = 150, y = 300, w = 48, h = 16, type = "log"},
    {x = 400, y = 80, w = 32, h = 32, type = "mushroom"},
  },
  mudZones = {
    {x = 250, y = 180, w = 80, h = 60},
    {x = 100, y = 120, w = 60, h = 50},
  },
  poisonZones = {},
}
