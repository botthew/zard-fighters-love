local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")

local WizardCreate = {}
WizardCreate.name = ""
WizardCreate.robeIndex = 1
WizardCreate.robeColors = {
  {name = "Purple", color = {0.36, 0.23, 0.55}},
  {name = "Blue", color = {0.23, 0.36, 0.55}},
  {name = "Red", color = {0.55, 0.23, 0.23}},
}

function WizardCreate:enter()
  self.name = ""
  self.robeIndex = 1
end

function WizardCreate:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  Graphics.drawCenteredText("CREATE YOUR WIZARD", 30, nil, {0.9, 0.85, 0.5})

  Graphics.drawPanel(120, 70, 400, 260)

  Graphics.drawText("Name:", 140, 90)
  love.graphics.setColor(0.15, 0.18, 0.12)
  love.graphics.rectangle("fill", 200, 86, 280, 24, 3, 3)
  love.graphics.setColor(1, 1, 1)
  local displayName = self.name .. (love.timer.getTime() % 1 < 0.5 and "_" or "")
  love.graphics.print(displayName, 208, 92)

  Graphics.drawText("Robe Color:", 140, 130)
  for i, robe in ipairs(self.robeColors) do
    local rx = 200 + (i - 1) * 90
    love.graphics.setColor(robe.color)
    love.graphics.rectangle("fill", rx, 126, 70, 30, 4, 4)
    if i == self.robeIndex then
      love.graphics.setColor(1, 1, 0.5)
      love.graphics.rectangle("line", rx - 2, 124, 74, 34, 4, 4)
    end
    love.graphics.setColor(0.8, 0.8, 0.8)
    love.graphics.printf(robe.name, rx, 160, 70, "center")
  end

  -- Avatar preview
  love.graphics.setColor(0.15, 0.2, 0.12)
  love.graphics.rectangle("fill", 260, 190, 120, 100, 6, 6)
  local rc = self.robeColors[self.robeIndex].color
  love.graphics.setColor(rc)
  love.graphics.rectangle("fill", 295, 230, 50, 40, 4, 4)
  love.graphics.setColor(0.83, 0.66, 0.47)
  love.graphics.circle("fill", 320, 220, 12)
  love.graphics.setColor(0.42, 0.29, 0.16)
  love.graphics.rectangle("fill", 305, 200, 30, 12, 2, 2)

  Graphics.drawCenteredText("Title: Apprentice Beastmancer", 300, nil, {0.6, 0.65, 0.5})

  if #self.name >= 2 then
    Graphics.drawCenteredText("Press ENTER to begin your hunt", 340, nil, {0.8, 0.9, 0.6})
  else
    Graphics.drawCenteredText("Type a name (2+ chars)", 340, nil, {0.5, 0.5, 0.45})
  end

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function WizardCreate:keypressed(key)
  if key == "backspace" then
    self.name = self.name:sub(1, -2)
  elseif key == "return" or key == "kpenter" then
    if #self.name >= 2 then
      Save.data.wizardName = self.name
      Save.data.robeColor = self.robeColors[self.robeIndex].color
      Save.data.wizardCreated = true
      Save.save()
      G.sceneManager:switch("hub")
    end
  elseif key == "left" then
    self.robeIndex = math.max(1, self.robeIndex - 1)
  elseif key == "right" then
    self.robeIndex = math.min(#self.robeColors, self.robeIndex + 1)
  end
end

function WizardCreate:textinput(text)
  if #self.name < 16 and text:match("^[%a%s]+$") then
    self.name = self.name .. text
  end
end

return WizardCreate
