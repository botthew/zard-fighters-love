return {
  id = "sinking_pond",
  name = "Sinking Pond",
  biome = "swamp",
  width = 600,
  height = 400,
  playerSpawn = {x = 80, y = 200},
  monsterSpawn = {x = 480, y = 200},
  boundaries = {x = 10, y = 10, w = 580, h = 380},
  obstacles = {
    {x = 180, y = 80, w = 32, h = 32, type = "rock"},
    {x = 300, y = 300, w = 32, h = 32, type = "rock"},
    {x = 420, y = 120, w = 32, h = 32, type = "rock"},
    {x = 250, y = 200, w = 32, h = 32, type = "mushroom"},
    {x = 100, y = 320, w = 48, h = 16, type = "log"},
  },
  mudZones = {
    {x = 200, y = 150, w = 100, h = 80},
    {x = 350, y = 250, w = 90, h = 70},
    {x = 80, y = 180, w = 70, h = 60},
  },
  poisonZones = {
    {x = 300, y = 100, w = 60, h = 50},
    {x = 450, y = 300, w = 50, h = 40},
  },
}
