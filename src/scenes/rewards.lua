local Graphics = require("src.systems.graphics")
local Save = require("src.systems.save")

local Rewards = {}
Rewards.timer = 0

function Rewards:enter(result)
  self.result = result or {}
  self.timer = 0
  self.done = false

  if self.result.victory then
    Save.unlock("mudbelly_hat", "Hats")
    Save.data.selectedHat = "mudbelly_hat"
    Save.data.equippedHatAfterVictory = true
    Save.unlock("bog_robe", "Robes")
  end

  for id, amount in pairs(self.result.materials or {}) do
    Save.addMaterial(id, amount)
  end

  Save.save()
end

function Rewards:update(dt)
  self.timer = self.timer + dt
end

function Rewards:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  if self.result.victory then
    Graphics.drawCenteredText("HUNT COMPLETE!", 40, nil, {0.9, 0.85, 0.3})
    Graphics.drawCenteredText("The Mudbelly Toad gives one last bubbling croak", 80, nil, {0.7, 0.75, 0.6})
    Graphics.drawCenteredText("and flops into the mud. Your hat is ruined,", 96, nil, {0.7, 0.75, 0.6})
    Graphics.drawCenteredText("but the hunt is won.", 112, nil, {0.7, 0.75, 0.6})
  else
    Graphics.drawCenteredText("HUNT FAILED", 40, nil, {0.8, 0.4, 0.3})
    Graphics.drawCenteredText("The Mudbelly Toad launches you into the reeds", 80, nil, {0.6, 0.6, 0.55})
    Graphics.drawCenteredText("and escapes with a deeply disrespectful croak.", 96, nil, {0.6, 0.6, 0.55})
  end

  Graphics.drawPanel(120, 140, 400, 160)

  Graphics.drawCenteredText("Materials Earned:", 155, nil, {0.7, 0.75, 0.6})
  local my = 180
  for id, amount in pairs(self.result.materials or {}) do
    Graphics.drawCenteredText(id:gsub("_", " ") .. " x" .. amount, my, nil, {0.8, 0.85, 0.7})
    my = my + 18
  end

  if self.result.victory then
    Graphics.drawCenteredText("UNLOCKED: Mudbelly Hat!", 260, nil, {0.5, 0.9, 0.5})
    Graphics.drawCenteredText("UNLOCKED: Bog Robe!", 280, nil, {0.5, 0.9, 0.5})
  end

  Graphics.drawCenteredText("Press ENTER to return to camp", 320, nil, {0.6, 0.65, 0.5})

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Rewards:keypressed(key)
  if key == "return" or key == "kpenter" or key == "escape" then
    G.sceneManager:switch("hub")
  end
end

return Rewards
