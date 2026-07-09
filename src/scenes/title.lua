local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")

local Title = {}

function Title:enter()
  self.timer = 0
  self.blinkOn = true
end

function Title:update(dt)
  self.timer = self.timer + dt
  if self.timer > 0.6 then
    self.timer = 0
    self.blinkOn = not self.blinkOn
  end
end

function Title:draw()
  love.graphics.clear(0.08, 0.1, 0.06)
  Graphics.begin()

  Graphics.drawCenteredText("ZARD FIGHTERS", 100, nil, {0.9, 0.85, 0.4})
  Graphics.drawCenteredText("Real-Time Wizard Monster Hunting", 130, nil, {0.6, 0.7, 0.5})

  love.graphics.setColor(0.2, 0.3, 0.15)
  love.graphics.rectangle("fill", 200, 160, 240, 80, 8, 8)
  love.graphics.setColor(0.4, 0.5, 0.3)
  love.graphics.rectangle("line", 200, 160, 240, 80, 8, 8)
  Graphics.drawCenteredText("A goofy wizard enters", 175, nil, {0.7, 0.75, 0.6})
  Graphics.drawCenteredText("the swamp...", 195, nil, {0.7, 0.75, 0.6})

  if self.blinkOn then
    Graphics.drawCenteredText("Press ENTER to start", 280, nil, {1, 1, 0.8})
  end

  Graphics.drawCenteredText("V: Sprite Viewer", 330, nil, {0.45, 0.5, 0.4})

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Title:keypressed(key)
  if key == "return" or key == "kpenter" then
    Save.load()
    if Save.data.wizardCreated then
      G.sceneManager:switch("hub")
    else
      G.sceneManager:switch("wizard_create")
    end
  elseif key == "v" then
    G.sceneManager:switch("sprite_viewer")
  end
end

return Title
