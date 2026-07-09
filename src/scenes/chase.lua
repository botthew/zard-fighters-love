local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")
local Data = require("data.init")

local Chase = {}
Chase.selectedIndex = 1
Chase.options = {}
Chase.chaseEffects = {}

function Chase:enter(effects)
  self.options = Data.getChaseOptions()
  self.selectedIndex = 1
  self.chaseEffects = effects or {}
end

function Chase:draw()
  love.graphics.clear(0.08, 0.12, 0.1)
  Graphics.begin()

  Graphics.drawCenteredText("CHASE EVENT", 20, nil, {0.9, 0.85, 0.5})
  Graphics.drawCenteredText("The Mudbelly Toad flees deeper into the swamp!", 50, nil, {0.7, 0.75, 0.6})
  Graphics.drawCenteredText("What do you do?", 70, nil, {0.6, 0.65, 0.5})

  for i, opt in ipairs(self.options) do
    local y = 100 + (i - 1) * 55
    local selected = i == self.selectedIndex
    local color = selected and {0.25, 0.32, 0.2} or {0.18, 0.22, 0.15}
    love.graphics.setColor(color)
    love.graphics.rectangle("fill", 80, y, 480, 48, 6, 6)
    if selected then
      love.graphics.setColor(0.7, 0.85, 0.5)
      love.graphics.rectangle("line", 80, y, 480, 48, 6, 6)
    end
    love.graphics.setColor(0.9, 0.85, 0.6)
    love.graphics.print(opt.name, 95, y + 6)
    love.graphics.setColor(0.55, 0.6, 0.5)
    love.graphics.printf(opt.description, 95, y + 24, 450, "left")
  end

  Graphics.drawCenteredText("↑/↓ select | ENTER choose", 330, nil, {0.5, 0.55, 0.45})

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Chase:keypressed(key)
  if key == "up" then
    self.selectedIndex = math.max(1, self.selectedIndex - 1)
  elseif key == "down" then
    self.selectedIndex = math.min(#self.options, self.selectedIndex + 1)
  elseif key == "return" or key == "kpenter" then
    local chosen = self.options[self.selectedIndex]
    G.chaseEffects = chosen.effects
    G.sceneManager:switch("combat", {area = 2, arenaId = "sinking_pond", chaseEffects = chosen.effects})
  end
end

return Chase
