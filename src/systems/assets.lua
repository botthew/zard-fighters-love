local Assets = {}
Assets.images = {}
Assets.sprites = {}
Assets.tileset = nil
Assets.loaded = false

function Assets.load()
  if Assets.loaded then return end

  local function tryLoadImage(path)
    if love.filesystem.getInfo(path) then
      return love.graphics.newImage(path)
    end
    return nil
  end

  Assets.tileset = tryLoadImage("assets/tilesets/swamp.png")

  local spriteList = {
    "mudbelly_idle", "mudbelly_tongue_windup", "mudbelly_tongue_lash",
    "mudbelly_hop_windup", "mudbelly_hop_slam", "mudbelly_wart_spit",
    "mudbelly_croak_push", "mudbelly_belly_inflate", "mudbelly_bellyquake",
    "mudbelly_flee_leap", "mudbelly_defeated",
    "wizard_idle", "wizard_walk", "wizard_cast", "wizard_dodge",
    "projectile_bolt", "projectile_fireball", "projectile_poison",
    "icon_fireball", "icon_mend", "icon_frost", "icon_twig_staff",
    "icon_mudbelly_hat", "icon_toad_slime",
  }

  for _, name in ipairs(spriteList) do
    local img = tryLoadImage("assets/sprites/" .. name .. ".png")
    if img then
      Assets.images[name] = img
      local jsonPath = "assets/sprites/" .. name .. ".json"
      if love.filesystem.getInfo(jsonPath) then
        Assets.sprites[name] = Assets.loadSpriteSheet(name, img, jsonPath)
      else
        local fw, fh = img:getWidth(), img:getHeight()
        local count = math.max(1, math.floor(fw / 32))
        if name:match("mudbelly") then count = math.max(1, math.floor(fw / 96)) end
        Assets.sprites[name] = Assets.loadGridSheet(name, img, count)
      end
    end
  end

  Assets.loaded = true
end

function Assets.reload()
  Assets.loaded = false
  Assets.images = {}
  Assets.sprites = {}
  Assets.load()
end

function Assets.loadGridSheet(name, image, frameCount)
  local anim8 = require("src.lib.anim8")
  local fw = image:getWidth() / frameCount
  local fh = image:getHeight()
  local grid = anim8.newGrid(fw, fh, image:getWidth(), image:getHeight())
  local frames = {}
  for i = 1, frameCount do
    table.insert(frames, grid(i, 1))
  end
  return {
    image = image,
    width = fw,
    height = fh,
    animations = {default = anim8.newAnimation(frames, 0.12)},
    frameCount = frameCount,
    frameW = fw,
    frameH = fh,
  }
end

function Assets.loadSpriteSheet(name, image, jsonPath)
  local anim8 = require("src.lib.anim8")
  local jsonData = love.filesystem.read(jsonPath)
  local frames = {}
  local frameOrder = {}
  local tags = {}

  for fname, x, y, w, h in jsonData:gmatch('"([^"]+)"%s*:%s*{%s*"frame"%s*:%s*{%s*"x"%s*:%s*(%d+)%s*,%s*"y"%s*:%s*(%d+)%s*,%s*"w"%s*:%s*(%d+)%s*,%s*"h"%s*:%s*(%d+)') do
    frames[fname] = {x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h)}
    table.insert(frameOrder, fname)
  end

  table.sort(frameOrder, function(a, b)
    return (tonumber(a:match("(%d+)$")) or 0) < (tonumber(b:match("(%d+)$")) or 0)
  end)

  for tagName, from, to in jsonData:gmatch('"name"%s*:%s*"([^"]+)"%s*,%s*"from"%s*:%s*(%d+)%s*,%s*"to"%s*:%s*(%d+)') do
    tags[tagName] = {from = tonumber(from), to = tonumber(to)}
  end

  local imgW, imgH = image:getWidth(), image:getHeight()
  local fw = frames[frameOrder[1]] and frames[frameOrder[1]].w or 32
  local fh = frames[frameOrder[1]] and frames[frameOrder[1]].h or 32

  local function makeQuads(indices)
    local quads = {}
    for _, idx in ipairs(indices) do
      local fname = frameOrder[idx + 1]
      if fname and frames[fname] then
        local f = frames[fname]
        table.insert(quads, love.graphics.newQuad(f.x, f.y, f.w, f.h, imgW, imgH))
      end
    end
    return quads
  end

  local animations = {}
  if next(tags) then
    for tagName, tag in pairs(tags) do
      local indices = {}
      for i = tag.from, tag.to do table.insert(indices, i) end
      local quads = makeQuads(indices)
      if #quads > 0 then
        animations[tagName] = anim8.newAnimation(quads, 0.12)
      end
    end
  end

  if not next(animations) then
    local quads = {}
    for _, fname in ipairs(frameOrder) do
      local f = frames[fname]
      table.insert(quads, love.graphics.newQuad(f.x, f.y, f.w, f.h, imgW, imgH))
    end
    animations.default = anim8.newAnimation(quads, 0.12)
  end

  return {
    image = image,
    width = fw,
    height = fh,
    animations = animations,
    frameCount = #frameOrder,
    frameW = fw,
    frameH = fh,
    tags = tags,
  }
end

function Assets.getSprite(name)
  return Assets.sprites[name]
end

function Assets.getImage(name)
  return Assets.images[name]
end

function Assets.drawSprite(name, animName, x, y, flipX)
  local sprite = Assets.sprites[name]
  if not sprite then return end
  local anim = sprite.animations[animName] or sprite.animations.default
  if not anim then return end
  local sx = flipX and -1 or 1
  anim:draw(sprite.image, x, y, 0, sx, 1, sprite.width / 2, sprite.height / 2)
end

return Assets
