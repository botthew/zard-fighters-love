local json = require("src.lib.json")

local Save = {}
local SAVE_FILE = "save.dat"

local function defaultSave()
  return {
    wizardName = "",
    robeColor = {0.36, 0.23, 0.55},
    selectedStaff = "twig_staff",
    selectedSpells = {"fireball", "mend"},
    selectedHat = "bent_starter_hat",
    selectedRobe = "plain_apprentice_robe",
    unlockedStaffs = {"twig_staff"},
    unlockedSpells = {"fireball", "mend", "frost_puff"},
    unlockedHats = {"bent_starter_hat"},
    unlockedRobes = {"plain_apprentice_robe"},
    materials = {},
    mudbellyAttempts = 0,
    mudbellyVictories = 0,
    mudbellyPartsBroken = {},
    bestiary = {},
    title = "Apprentice Beastmancer",
    wizardCreated = false,
    equippedHatAfterVictory = false,
  }
end

Save.data = defaultSave()

function Save.load()
  if love.filesystem.getInfo(SAVE_FILE) then
    local contents = love.filesystem.read(SAVE_FILE)
    if contents then
      local ok, data = pcall(json.decode, contents)
      if ok and data then
        for k, v in pairs(data) do
          Save.data[k] = v
        end
      end
    end
  end
  return Save.data
end

function Save.save()
  love.filesystem.write(SAVE_FILE, json.encode(Save.data))
end

function Save.reset()
  Save.data = defaultSave()
  Save.save()
end

function Save.addMaterial(id, amount)
  Save.data.materials[id] = (Save.data.materials[id] or 0) + amount
end

function Save.unlock(id, category)
  local list = Save.data["unlocked" .. category]
  if list then
    for _, v in ipairs(list) do
      if v == id then return end
    end
    table.insert(list, id)
  end
end

function Save.updateBestiary(monsterId, updates)
  Save.data.bestiary[monsterId] = Save.data.bestiary[monsterId] or {
    encountered = false,
    defeated = 0,
    partsBroken = {},
    knownAttacks = {},
    knownRewards = {},
  }
  for k, v in pairs(updates) do
    if k == "partsBroken" or k == "knownAttacks" or k == "knownRewards" then
      for _, item in ipairs(v) do
        local found = false
        for _, existing in ipairs(Save.data.bestiary[monsterId][k]) do
          if existing == item then found = true break end
        end
        if not found then table.insert(Save.data.bestiary[monsterId][k], item) end
      end
    elseif k == "defeated" and type(v) == "number" then
      Save.data.bestiary[monsterId].defeated = Save.data.bestiary[monsterId].defeated + v
    else
      Save.data.bestiary[monsterId][k] = v
    end
  end
end

return Save
