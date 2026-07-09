local Data = {}

function Data.getStaff(id)
  return require("data.staffs." .. id)
end

function Data.getAllStaffs()
  return {
    Data.getStaff("twig_staff"),
    Data.getStaff("spark_staff"),
    Data.getStaff("beam_staff"),
    Data.getStaff("slime_staff"),
  }
end

function Data.getSpell(id)
  return require("data.spells." .. id)
end

function Data.getAllSpells()
  local spells = require("data.spells.init")
  local result = {}
  for _, spell in pairs(spells) do
    table.insert(result, spell)
  end
  return result
end

function Data.getCosmetic(id)
  local cosmetics = require("data.cosmetics.init")
  return cosmetics[id]
end

function Data.getAllCosmetics(slot)
  local cosmetics = require("data.cosmetics.init")
  local result = {}
  for _, item in pairs(cosmetics) do
    if not slot or item.slot == slot then
      table.insert(result, item)
    end
  end
  return result
end

function Data.getMonster(id)
  return require("data.monsters." .. id)
end

function Data.getMonsterAttacks()
  return require("data.monsters.mudbelly_attacks")
end

function Data.getArena(id)
  return require("data.arenas." .. id)
end

function Data.getMission(id)
  return require("data.missions." .. id)
end

function Data.getChaseOptions()
  return {
    {
      id = "follow_fast",
      name = "Follow Fast",
      description = "Monster does not heal. You start in a riskier position.",
      effects = {monsterHeal = 0, playerStartOffset = {x = 80, y = 0}},
    },
    {
      id = "gather_herbs",
      name = "Gather Glow Herbs",
      description = "Restore 20 HP. Monster heals 10 HP.",
      effects = {playerHeal = 20, monsterHeal = 10},
    },
    {
      id = "vine_snare",
      name = "Set Vine Snare",
      description = "Monster starts slowed for 3 seconds.",
      effects = {monsterSlow = 3.0},
    },
    {
      id = "study_trail",
      name = "Study Slime Trail",
      description = "Warning about monster's first attack in final arena.",
      effects = {revealFirstAttack = true},
    },
  }
end

return Data
