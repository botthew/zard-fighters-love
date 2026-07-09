local anim8 = require("src.lib.anim8")

local Animation = {}

function Animation.loadAseprite(imagePath, jsonPath)
  local image = love.graphics.newImage(imagePath)
  local jsonData = love.filesystem.read(jsonPath)
  if not jsonData then return nil end

  local data = {}
  for frameKey, frameData in jsonData:gmatch('"([^"]+)"%s*:%s*{%s*"frame"%s*:%s*{%s*"x"%s*:%s*(%d+)%s*,%s*"y"%s*:%s*(%d+)%s*,%s*"w"%s*:%s*(%d+)%s*,%s*"h"%s*:%s*(%d+)') do
    data.frames = data.frames or {}
    data.frames[frameKey] = {
      x = tonumber(frameKey:match("(%d+)")) and frameData or nil
    }
  end

  -- Parse JSON manually for frame rects and tags
  local frames = {}
  local frameOrder = {}
  local tags = {}

  for fname, x, y, w, h in jsonData:gmatch('"([^"]+)"%s*:%s*{%s*"frame"%s*:%s*{%s*"x"%s*:%s*(%d+)%s*,%s*"y"%s*:%s*(%d+)%s*,%s*"w"%s*:%s*(%d+)%s*,%s*"h"%s*:%s*(%d+)') do
    frames[fname] = {x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h)}
    table.insert(frameOrder, fname)
  end

  table.sort(frameOrder, function(a, b)
    local na = tonumber(a:match("(%d+)$")) or 0
    local nb = tonumber(b:match("(%d+)$")) or 0
    return na < nb
  end)

  for tagName, from, to, direction in jsonData:gmatch('"name"%s*:%s*"([^"]+)"%s*,%s*"from"%s*:%s*(%d+)%s*,%s*"to"%s*:%s*(%d+)') do
    tags[tagName] = {from = tonumber(from), to = tonumber(to), direction = direction or "forward"}
  end

  local imgW = image:getWidth()
  local imgH = image:getHeight()

  local function makeQuads(frameNames)
    local quads = {}
    for _, fname in ipairs(frameNames) do
      local f = frames[fname]
      if f then
        table.insert(quads, love.graphics.newQuad(f.x, f.y, f.w, f.h, imgW, imgH))
      end
    end
    return quads
  end

  local animations = {}
  if next(tags) then
    for tagName, tag in pairs(tags) do
      local tagFrames = {}
      for i = tag.from, tag.to do
        for _, fname in ipairs(frameOrder) do
          if fname:match("(%d+)$") == tostring(i) or fname == tagName .. "_" .. i then
            table.insert(tagFrames, fname)
          end
        end
      end
      if #tagFrames == 0 then
        for idx = tag.from, tag.to do
          for _, fname in ipairs(frameOrder) do
            local num = tonumber(fname:match("(%d+)$"))
            if num == idx then
              table.insert(tagFrames, fname)
            end
          end
        end
      end
      if #tagFrames > 0 then
        animations[tagName] = anim8.newAnimation(makeQuads(tagFrames), 0.15)
      end
    end
  end

  if not next(animations) and #frameOrder > 0 then
    animations["default"] = anim8.newAnimation(makeQuads(frameOrder), 0.15)
  end

  return {
    image = image,
    frames = frames,
    frameOrder = frameOrder,
    tags = tags,
    animations = animations,
    width = frames[frameOrder[1]] and frames[frameOrder[1]].w or 32,
    height = frames[frameOrder[1]] and frames[frameOrder[1]].h or 32,
  }
end

function Animation.loadGrid(imagePath, frameW, frameH, frameCount, fps)
  local image = love.graphics.newImage(imagePath)
  local grid = anim8.newGrid(frameW, frameH, image:getWidth(), image:getHeight())
  local frames = {}
  for i = 1, frameCount do
    table.insert(frames, grid(i, 1))
  end
  return {
    image = image,
    animations = { default = anim8.newAnimation(frames, 1 / (fps or 8)) },
    width = frameW,
    height = frameH,
  }
end

return Animation
