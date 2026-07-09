local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")
local Assets = require("src.systems.assets")

local Hub = {}
Hub.buttons = {}

function Hub:enter()
  self.buttons = {
    {label = "Mission Board", x = 40, y = 200, w = 130, h = 36, action = "mission"},
    {label = "Loadout", x = 40, y = 250, w = 130, h = 36, action = "loadout"},
    {label = "Bestiary", x = 40, y = 300, w = 130, h = 36, action = "bestiary"},
    {label = "Sprite Viewer", x = 40, y = 350, w = 130, h = 36, action = "viewer"},
  }
end

function Hub:draw()
  love.graphics.clear(0.12, 0.14, 0.08)
  Graphics.begin()

  -- Camp background
  love.graphics.setColor(0.15, 0.22, 0.1)
  love.graphics.rectangle("fill", 0, 200, 640, 160)
  love.graphics.setColor(0.2, 0.28, 0.14)
  love.graphics.rectangle("fill", 0, 0, 640, 200)

  -- Campfire glow
  local flicker = math.sin(love.timer.getTime() * 4) * 0.1 + 0.9
  love.graphics.setColor(0.9 * flicker, 0.5 * flicker, 0.1 * flicker, 0.6)
  love.graphics.circle("fill", 400, 280, 30)
  love.graphics.setColor(0.9, 0.4, 0.1)
  love.graphics.circle("fill", 400, 285, 10)

  -- Tent
  love.graphics.setColor(0.45, 0.3, 0.2)
  love.graphics.polygon("fill", 500, 260, 560, 200, 620, 260)
  love.graphics.setColor(0.35, 0.22, 0.15)
  love.graphics.polygon("fill", 510, 260, 560, 210, 610, 260)

  -- Staff rack
  love.graphics.setColor(0.4, 0.28, 0.15)
  love.graphics.rectangle("fill", 300, 220, 8, 60)
  love.graphics.rectangle("fill", 330, 220, 8, 60)

  Graphics.drawCenteredText("WIZARD CAMP", 20, nil, {0.9, 0.85, 0.5})
  Graphics.drawText(Save.data.wizardName .. " — " .. (Save.data.title or "Apprentice Beastmancer"), 20, 50, nil, {0.7, 0.75, 0.6})

  -- Wizard avatar
  local hatId = Save.data.selectedHat
  if Save.data.equippedHatAfterVictory then
    hatId = "mudbelly_hat"
  end
  if Assets.getSprite("wizard_idle") then
    Assets.drawSprite("wizard_idle", "default", 200, 280, false)
  end
  if hatId == "mudbelly_hat" and Assets.getImage("icon_mudbelly_hat") then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(Assets.getImage("icon_mudbelly_hat"), 185, 240, 0, 0.8, 0.8)
  end

  for _, btn in ipairs(self.buttons) do
    Graphics.drawButton(btn.x, btn.y, btn.w, btn.h, btn.label, Graphics.isMouseOver(btn.x, btn.y, btn.w, btn.h))
  end

  -- Materials display
  local matY = 100
  Graphics.drawText("Materials:", 400, matY, nil, {0.6, 0.65, 0.5})
  matY = matY + 18
  local count = 0
  for id, amount in pairs(Save.data.materials) do
    Graphics.drawText(id:gsub("_", " ") .. ": " .. amount, 400, matY, nil, {0.7, 0.75, 0.6})
    matY = matY + 14
    count = count + 1
    if count > 5 then break end
  end

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Hub:mousepressed(x, y, button)
  if button ~= 1 then return end
  local lx, ly = Graphics.screenToLogical(x, y)
  for _, btn in ipairs(self.buttons) do
    if lx >= btn.x and lx <= btn.x + btn.w and ly >= btn.y and ly <= btn.y + btn.h then
      if btn.action == "mission" then
        G.sceneManager:switch("mission_board")
      elseif btn.action == "loadout" then
        G.sceneManager:switch("loadout")
      elseif btn.action == "bestiary" then
        G.sceneManager:switch("bestiary")
      elseif btn.action == "viewer" then
        G.sceneManager:switch("sprite_viewer")
      end
    end
  end
end

function Hub:keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end

return Hub
