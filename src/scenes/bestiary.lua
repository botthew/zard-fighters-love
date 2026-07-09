local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")

local Bestiary = {}

function Bestiary:enter()
  self.monsterId = "mudbelly_toad"
end

function Bestiary:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  Graphics.drawCenteredText("BESTIARY", 20, nil, {0.9, 0.85, 0.5})

  local entry = Save.data.bestiary[self.monsterId]

  Graphics.drawPanel(60, 55, 520, 280)

  if not entry or not entry.encountered then
    Graphics.drawCenteredText("???", 150, nil, {0.4, 0.4, 0.38})
    Graphics.drawCenteredText("Venture into the swamp to discover monsters.", 180, nil, {0.5, 0.5, 0.45})
  else
    Graphics.drawText("Mudbelly Toad", 80, 70, nil, {0.9, 0.8, 0.4})
    Graphics.drawText("Defeated: " .. (entry.defeated or 0), 80, 95, nil, {0.6, 0.65, 0.5})
    Graphics.drawText("Encounters: " .. (entry.encountered and "Yes" or "No"), 80, 112, nil, {0.6, 0.65, 0.5})

    Graphics.drawText("Known Attacks:", 80, 140, nil, {0.6, 0.7, 0.5})
    local ay = 158
    for _, atk in ipairs(entry.knownAttacks or {}) do
      Graphics.drawText("• " .. atk:gsub("_", " "), 95, ay, nil, {0.7, 0.75, 0.6})
      ay = ay + 14
    end

    Graphics.drawText("Broken Parts:", 300, 140, nil, {0.6, 0.7, 0.5})
    local py = 158
    for _, part in ipairs(entry.partsBroken or {}) do
      Graphics.drawText("• " .. part:gsub("_", " "), 315, py, nil, {0.7, 0.75, 0.6})
      py = py + 14
    end

    Graphics.drawText("Known Rewards:", 80, 220, nil, {0.6, 0.7, 0.5})
    local ry = 238
    for _, r in ipairs(entry.knownRewards or {}) do
      Graphics.drawText("• " .. r:gsub("_", " "), 95, ry, nil, {0.7, 0.75, 0.6})
      ry = ry + 14
    end
  end

  Graphics.drawCenteredText("ESC to go back", 340, nil, {0.5, 0.55, 0.45})
  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Bestiary:keypressed(key)
  if key == "escape" then
    G.sceneManager:switch("hub")
  end
end

return Bestiary
