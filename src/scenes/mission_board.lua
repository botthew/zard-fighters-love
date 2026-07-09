local Graphics = require("src.systems.graphics")
local Data = require("data.init")

local MissionBoard = {}
MissionBoard.buttons = {}

function MissionBoard:enter()
  self.mission = Data.getMission("mudbelly_hunt")
  self.buttons = {
    {label = "Start Hunt", x = 200, y = 300, w = 120, h = 36, action = "start"},
    {label = "View Bestiary", x = 340, y = 300, w = 130, h = 36, action = "bestiary"},
    {label = "Change Loadout", x = 200, y = 345, w = 140, h = 36, action = "loadout"},
    {label = "Back to Camp", x = 360, y = 345, w = 120, h = 36, action = "back"},
  }
end

function MissionBoard:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  Graphics.drawCenteredText("MISSION BOARD", 20, nil, {0.9, 0.85, 0.5})

  Graphics.drawPanel(60, 55, 520, 230)

  local m = self.mission
  Graphics.drawText(m.name, 80, 70, nil, {0.9, 0.8, 0.4})
  Graphics.drawText("Biome: Swamp", 80, 95, nil, {0.6, 0.7, 0.5})
  Graphics.drawText("Difficulty: " .. string.rep("★", m.difficulty), 80, 112, nil, {0.8, 0.7, 0.3})
  Graphics.drawText("Hunt Type: " .. m.huntType:gsub("^%l", string.upper), 80, 129, nil, {0.6, 0.65, 0.5})
  Graphics.drawText("Areas: " .. #m.areas .. " real-time arenas", 80, 146, nil, {0.6, 0.65, 0.5})
  Graphics.drawText("Est. Time: " .. m.estimatedTime, 80, 163, nil, {0.6, 0.65, 0.5})

  Graphics.drawText("Rewards:", 300, 95, nil, {0.6, 0.7, 0.5})
  local ry = 112
  for _, r in ipairs(m.rewardTable) do
    Graphics.drawText("• " .. r:gsub("_", " "), 300, ry, nil, {0.7, 0.75, 0.6})
    ry = ry + 14
  end

  love.graphics.setColor(0.55, 0.6, 0.5)
  love.graphics.printf(m.description, 80, 190, 480, "left")

  for _, btn in ipairs(self.buttons) do
    Graphics.drawButton(btn.x, btn.y, btn.w, btn.h, btn.label, Graphics.isMouseOver(btn.x, btn.y, btn.w, btn.h))
  end

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function MissionBoard:mousepressed(x, y, button)
  if button ~= 1 then return end
  local lx, ly = Graphics.screenToLogical(x, y)
  for _, btn in ipairs(self.buttons) do
    if lx >= btn.x and lx <= btn.x + btn.w and ly >= btn.y and ly <= btn.y + btn.h then
      self:doAction(btn.action)
    end
  end
end

function MissionBoard:doAction(action)
  if action == "start" then
    G.sceneManager:switch("combat", {area = 1, arenaId = "bog_clearing"})
  elseif action == "bestiary" then
    G.sceneManager:switch("bestiary")
  elseif action == "loadout" then
    G.sceneManager:switch("loadout")
  elseif action == "back" then
    G.sceneManager:switch("hub")
  end
end

function MissionBoard:keypressed(key)
  if key == "escape" then
    G.sceneManager:switch("hub")
  elseif key == "return" then
    self:doAction("start")
  end
end

return MissionBoard
