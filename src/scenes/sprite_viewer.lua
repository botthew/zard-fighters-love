local Graphics = require("src.systems.graphics")
local Assets = require("src.systems.assets")

local SpriteViewer = {}
SpriteViewer.spriteList = {}
SpriteViewer.currentIndex = 1
SpriteViewer.currentAnim = "default"
SpriteViewer.playing = true
SpriteViewer.zoom = 2
SpriteViewer.frameIndex = 1
SpriteViewer.manualFrame = false

function SpriteViewer:enter()
  self:scanSprites()
  self.playing = true
  self.manualFrame = false
end

function SpriteViewer:scanSprites()
  self.spriteList = {}
  local items = love.filesystem.getDirectoryItems("assets/sprites")
  for _, file in ipairs(items) do
    if file:match("%.png$") and not file:match("^icon_") then
      local name = file:gsub("%.png$", "")
      table.insert(self.spriteList, name)
    end
  end
  table.sort(self.spriteList)
  if #self.spriteList == 0 then
    table.insert(self.spriteList, "(no sprites - press G to generate)")
  end
end

function SpriteViewer:update(dt)
  if #self.spriteList == 0 or self.spriteList[1]:match("^%(") then return end
  local name = self.spriteList[self.currentIndex]
  local sprite = Assets.getSprite(name)
  if not sprite then return end

  local anim = sprite.animations[self.currentAnim] or sprite.animations.default
  if anim and self.playing and not self.manualFrame then
    anim:update(dt)
  end
end

function SpriteViewer:draw()
  love.graphics.clear(0.1, 0.12, 0.08)
  Graphics.begin()

  Graphics.drawCenteredText("SPRITE VIEWER", 8, nil, {0.8, 0.9, 0.6})
  Graphics.drawCenteredText("←/→ sprite | ↑/↓ anim | Space play | R reload | G generate | Z zoom | Esc back", 24, nil, {0.5, 0.55, 0.45})

  if #self.spriteList == 0 or self.spriteList[1]:match("^%(") then
    Graphics.drawCenteredText("No sprites found. Press G to generate placeholders.", 160)
    Graphics.finish()
    return
  end

  local name = self.spriteList[self.currentIndex]
  local sprite = Assets.getSprite(name)

  Graphics.drawCenteredText(string.format("[%d/%d] %s", self.currentIndex, #self.spriteList, name), 40)

  if sprite then
    local animNames = {}
    for k, _ in pairs(sprite.animations) do table.insert(animNames, k) end
    table.sort(animNames)
    Graphics.drawCenteredText("Anims: " .. table.concat(animNames, ", "), 52, nil, {0.6, 0.65, 0.5})

    local anim = sprite.animations[self.currentAnim] or sprite.animations.default
    if anim then
      local cx, cy = Graphics.LOGICAL_W / 2, Graphics.LOGICAL_H / 2 + 20
      love.graphics.setColor(1, 1, 1)
      if self.manualFrame then
        anim:gotoFrame(self.frameIndex)
      end
      anim:draw(sprite.image, cx, cy, 0, self.zoom, self.zoom, sprite.width / 2, sprite.height / 2)

      Graphics.drawCenteredText(string.format("Frame %d/%d | Zoom %dx", anim.position, #anim.frames, self.zoom), 320)
    end
  else
    Graphics.drawCenteredText("Failed to load: " .. name, 180)
  end

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function SpriteViewer:keypressed(key)
  if key == "escape" then
    G.sceneManager:switch("title")
  elseif key == "left" then
    self.currentIndex = math.max(1, self.currentIndex - 1)
    self.currentAnim = "default"
    self.manualFrame = false
  elseif key == "right" then
    self.currentIndex = math.min(#self.spriteList, self.currentIndex + 1)
    self.currentAnim = "default"
    self.manualFrame = false
  elseif key == "up" or key == "down" then
    local name = self.spriteList[self.currentIndex]
    local sprite = Assets.getSprite(name)
    if sprite then
      local anims = {}
      for k, _ in pairs(sprite.animations) do table.insert(anims, k) end
      table.sort(anims)
      local idx = 1
      for i, a in ipairs(anims) do
        if a == self.currentAnim then idx = i break end
      end
      if key == "up" then idx = idx - 1 else idx = idx + 1 end
      if idx < 1 then idx = #anims end
      if idx > #anims then idx = 1 end
      self.currentAnim = anims[idx] or "default"
      self.manualFrame = false
    end
  elseif key == "space" then
    self.playing = not self.playing
    self.manualFrame = false
  elseif key == "r" then
    Assets.reload()
    self:scanSprites()
  elseif key == "g" then
    local Generator = require("tools.generate_sprites")
    Generator.generateAll()
    Assets.reload()
    self:scanSprites()
  elseif key == "z" then
    self.zoom = self.zoom == 2 and 4 or 2
  elseif key == "[" then
    self.manualFrame = true
    self.playing = false
    local sprite = Assets.getSprite(self.spriteList[self.currentIndex])
    if sprite then
      local anim = sprite.animations[self.currentAnim] or sprite.animations.default
      if anim then
        self.frameIndex = math.max(1, self.frameIndex - 1)
        anim:gotoFrame(self.frameIndex)
      end
    end
  elseif key == "]" then
    self.manualFrame = true
    self.playing = false
    local sprite = Assets.getSprite(self.spriteList[self.currentIndex])
    if sprite then
      local anim = sprite.animations[self.currentAnim] or sprite.animations.default
      if anim then
        self.frameIndex = math.min(#anim.frames, self.frameIndex + 1)
        anim:gotoFrame(self.frameIndex)
      end
    end
  end
end

return SpriteViewer
