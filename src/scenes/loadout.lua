local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")
local Data = require("data.init")

local Loadout = {}
Loadout.category = "staff"
Loadout.categories = {"staff", "spell1", "spell2", "hat", "robe"}
Loadout.catIndex = 1
Loadout.items = {}
Loadout.selectedIndex = 1

function Loadout:enter()
  self.catIndex = 1
  self.category = self.categories[1]
  self:loadItems()
end

function Loadout:loadItems()
  self.items = {}
  local save = Save.data

  if self.category == "staff" then
    for _, staff in ipairs(Data.getAllStaffs()) do
      local unlocked = false
      for _, id in ipairs(save.unlockedStaffs) do
        if id == staff.id then unlocked = true break end
      end
      table.insert(self.items, {data = staff, unlocked = unlocked})
    end
  elseif self.category == "spell1" or self.category == "spell2" then
    for _, spell in ipairs(Data.getAllSpells()) do
      local unlocked = false
      for _, id in ipairs(save.unlockedSpells) do
        if id == spell.id then unlocked = true break end
      end
      table.insert(self.items, {data = spell, unlocked = unlocked})
    end
  elseif self.category == "hat" then
    for _, item in ipairs(Data.getAllCosmetics("hat")) do
      local unlocked = false
      for _, id in ipairs(save.unlockedHats) do
        if id == item.id then unlocked = true break end
      end
      table.insert(self.items, {data = item, unlocked = unlocked})
    end
  elseif self.category == "robe" then
    for _, item in ipairs(Data.getAllCosmetics("robe")) do
      local unlocked = false
      for _, id in ipairs(save.unlockedRobes) do
        if id == item.id then unlocked = true break end
      end
      table.insert(self.items, {data = item, unlocked = unlocked})
    end
  end

  self.selectedIndex = 1
end

function Loadout:selectCurrent()
  local item = self.items[self.selectedIndex]
  if not item or not item.unlocked then return end
  local save = Save.data
  if self.category == "staff" then
    save.selectedStaff = item.data.id
  elseif self.category == "spell1" then
    save.selectedSpells[1] = item.data.id
  elseif self.category == "spell2" then
    save.selectedSpells[2] = item.data.id
  elseif self.category == "hat" then
    save.selectedHat = item.data.id
  elseif self.category == "robe" then
    save.selectedRobe = item.data.id
  end
  Save.save()
end

function Loadout:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  Graphics.drawCenteredText("LOADOUT", 20, nil, {0.9, 0.85, 0.5})

  -- Category tabs
  for i, cat in ipairs(self.categories) do
    local tx = 30 + (i - 1) * 115
    local selected = i == self.catIndex
    Graphics.drawButton(tx, 50, 105, 28, cat:upper(), false)
    if selected then
      love.graphics.setColor(1, 1, 0.5)
      love.graphics.rectangle("line", tx, 50, 105, 28, 3, 3)
    end
  end

  -- Items list
  local startY = 100
  for i, item in ipairs(self.items) do
    local y = startY + (i - 1) * 40
    local selected = i == self.selectedIndex
    local color = item.unlocked and {0.2, 0.25, 0.15} or {0.15, 0.15, 0.12}
    love.graphics.setColor(color)
    love.graphics.rectangle("fill", 60, y, 520, 36, 4, 4)
    if selected then
      love.graphics.setColor(0.8, 0.9, 0.5)
      love.graphics.rectangle("line", 60, y, 520, 36, 4, 4)
    end
    local nameColor = item.unlocked and {0.9, 0.9, 0.85} or {0.4, 0.4, 0.38}
    love.graphics.setColor(nameColor)
    local label = item.data.name
    if not item.unlocked then label = label .. " [LOCKED]" end
    love.graphics.print(label, 75, y + 10)

    -- Show if currently equipped
    local save = Save.data
    local equipped = false
    if self.category == "staff" and save.selectedStaff == item.data.id then equipped = true
    elseif self.category == "spell1" and save.selectedSpells[1] == item.data.id then equipped = true
    elseif self.category == "spell2" and save.selectedSpells[2] == item.data.id then equipped = true
    elseif self.category == "hat" and save.selectedHat == item.data.id then equipped = true
    elseif self.category == "robe" and save.selectedRobe == item.data.id then equipped = true
    end
    if equipped then
      love.graphics.setColor(0.5, 0.9, 0.5)
      love.graphics.print("EQUIPPED", 480, y + 10)
    end
  end

  Graphics.drawCenteredText("↑/↓ select | ENTER equip | TAB category | ESC back", 340, nil, {0.5, 0.55, 0.45})

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Loadout:keypressed(key)
  if key == "escape" then
    G.sceneManager:switch("hub")
  elseif key == "up" then
    self.selectedIndex = math.max(1, self.selectedIndex - 1)
  elseif key == "down" then
    self.selectedIndex = math.min(#self.items, self.selectedIndex + 1)
  elseif key == "return" or key == "kpenter" then
    self:selectCurrent()
  elseif key == "tab" then
    self.catIndex = self.catIndex % #self.categories + 1
    self.category = self.categories[self.catIndex]
    self:loadItems()
  end
end

return Loadout
