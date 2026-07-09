-- Generates placeholder pixel art sprites for development.
-- Run: love tools/generate_sprites
-- Or called automatically on first game launch.

local Generator = {}

local PALETTE = {
  bogBlack = {0.10, 0.12, 0.08},
  swampGreen = {0.24, 0.36, 0.16},
  murkGreen = {0.16, 0.25, 0.12},
  mudBrown = {0.36, 0.25, 0.19},
  wetMud = {0.24, 0.16, 0.12},
  pondBlue = {0.16, 0.29, 0.36},
  poisonGreen = {0.29, 0.55, 0.19},
  slimeGlow = {0.48, 0.80, 0.25},
  toadGreen = {0.29, 0.48, 0.19},
  toadBelly = {0.54, 0.72, 0.28},
  toadWart = {0.23, 0.31, 0.12},
  toadEye = {0.91, 0.19, 0.19},
  tonguePink = {0.85, 0.28, 0.47},
  robePurple = {0.36, 0.23, 0.55},
  skinTone = {0.83, 0.66, 0.47},
  hatBrown = {0.42, 0.29, 0.16},
  magicPink = {0.91, 0.47, 0.78},
  magicOrange = {0.91, 0.47, 0.19},
  magicBlue = {0.47, 0.72, 0.91},
  bogAmber = {0.77, 0.63, 0.19},
}

local function hex(c)
  return c[1], c[2], c[3], 1
end

local function setPixel(data, w, x, y, color)
  if x < 0 or y < 0 or x >= w or y >= data:getHeight() then return end
  data:setPixel(x, y, color[1], color[2], color[3], color[4] or 1)
end

local function fillRect(data, w, x, y, rw, rh, color)
  for py = y, y + rh - 1 do
    for px = x, x + rw - 1 do
      setPixel(data, w, px, py, color)
    end
  end
end

local function fillEllipse(data, w, cx, cy, rx, ry, color)
  for py = cy - ry, cy + ry do
    for px = cx - rx, cx + rx do
      local dx = (px - cx) / rx
      local dy = (py - cy) / ry
      if dx * dx + dy * dy <= 1 then
        setPixel(data, w, px, py, color)
      end
    end
  end
end

local function drawOutline(data, w, h)
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local _, _, _, a = data:getPixel(x, y)
      if a > 0.5 then
        for _, off in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
          local nx, ny = x + off[1], y + off[2]
          if nx >= 0 and ny >= 0 and nx < w and ny < h then
            local _, _, _, na = data:getPixel(nx, ny)
            if na < 0.5 then
              setPixel(data, w, nx, ny, PALETTE.bogBlack)
            end
          end
        end
      end
    end
  end
end

function Generator.drawMudbellyFrame(data, w, frameIdx, animType)
  local h = data:getHeight()
  local cx, cy = w / 2, h / 2 + 10
  local breath = animType == "idle" and math.sin(frameIdx * 1.5) * 3 or 0
  local crouch = (animType == "hop_windup" or animType == "hop_slam") and 8 or 0
  local inflate = (animType == "belly_inflate" or animType == "bellyquake") and frameIdx * 4 or 0

  -- Shadow
  fillEllipse(data, w, cx, h - 12, 40, 8, {0, 0, 0, 0.3})

  -- Hind legs
  fillEllipse(data, w, cx - 28, cy + 20 - crouch, 14, 18, PALETTE.toadGreen)
  fillEllipse(data, w, cx + 28, cy + 20 - crouch, 14, 18, PALETTE.toadGreen)

  -- Body
  fillEllipse(data, w, cx, cy - crouch, 44, 36 + breath + inflate, PALETTE.toadGreen)

  -- Belly
  fillEllipse(data, w, cx, cy + 5 - crouch, 30, 24 + breath + inflate, PALETTE.toadBelly)

  -- Warts
  for _, wart in ipairs({{cx-20, cy-10}, {cx+15, cy-5}, {cx-5, cy+10}, {cx+22, cy+8}}) do
    fillEllipse(data, w, wart[1], wart[2] - crouch, 4, 3, PALETTE.toadWart)
  end

  -- Eyes
  fillEllipse(data, w, cx - 14, cy - 18 - crouch, 6, 5, {1, 1, 1})
  fillEllipse(data, w, cx + 14, cy - 18 - crouch, 6, 5, {1, 1, 1})
  fillEllipse(data, w, cx - 14, cy - 18 - crouch, 3, 3, PALETTE.toadEye)
  fillEllipse(data, w, cx + 14, cy - 18 - crouch, 3, 3, PALETTE.toadEye)

  -- Slime glow
  if animType == "idle" or animType == "belly_inflate" then
    fillEllipse(data, w, cx, cy + 8, 12, 6, {PALETTE.slimeGlow[1], PALETTE.slimeGlow[2], PALETTE.slimeGlow[3], 0.5})
  end

  -- Tongue
  if animType == "tongue_lash" or animType == "tongue_windup" then
    local len = animType == "tongue_windup" and frameIdx * 8 or 50 + frameIdx * 5
    for i = 0, len do
      fillEllipse(data, w, cx + i, cy - 5 - crouch, 4, 3, PALETTE.tonguePink)
    end
  end

  -- Defeated
  if animType == "defeated" then
    fillEllipse(data, w, cx, cy + 15, 50, 20, PALETTE.toadGreen)
    -- X eyes
    for _, ex in ipairs({cx - 14, cx + 14}) do
      setPixel(data, w, ex - 2, cy - 20, PALETTE.bogBlack)
      setPixel(data, w, ex + 2, cy - 20, PALETTE.bogBlack)
      setPixel(data, w, ex, cy - 18, PALETTE.bogBlack)
    end
  end

  drawOutline(data, w, h)
end

function Generator.drawWizardFrame(data, w, frameIdx, animType)
  local h = data:getHeight()
  local cx, cy = w / 2, h / 2 + 4
  local bob = animType == "walk" and math.sin(frameIdx * 2) * 2 or 0
  local dodge = animType == "dodge" and frameIdx * 4 or 0

  fillEllipse(data, w, cx, h - 4, 8, 3, {0, 0, 0, 0.3})

  -- Robe
  fillEllipse(data, w, cx - dodge, cy + bob, 10, 12, PALETTE.robePurple)
  fillRect(data, w, cx - 8 - dodge, cy - 2 + bob, 16, 14, PALETTE.robePurple)

  -- Body/head
  fillEllipse(data, w, cx - dodge, cy - 8 + bob, 7, 7, PALETTE.skinTone)

  -- Hat
  fillRect(data, w, cx - 9 - dodge, cy - 18 + bob, 18, 6, PALETTE.hatBrown)
  fillRect(data, w, cx - 6 - dodge, cy - 24 + bob, 12, 8, PALETTE.hatBrown)

  -- Staff
  local angle = -0.5 + frameIdx * 0.1
  local sx = cx + 10 - dodge
  local sy = cy + bob
  for i = 0, 16 do
    local px = sx + math.cos(angle) * i
    local py = sy + math.sin(angle) * i
    setPixel(data, w, math.floor(px), math.floor(py), PALETTE.hatBrown)
    setPixel(data, w, math.floor(px) + 1, math.floor(py), PALETTE.hatBrown)
  end
  fillEllipse(data, w, sx + math.cos(angle) * 17, sy + math.sin(angle) * 17, 3, 3, PALETTE.magicPink)

  drawOutline(data, w, h)
end

function Generator.drawTile(data, tileType, frame)
  local w = data:getWidth()
  local colors = {
    grass = PALETTE.swampGreen,
    mud = PALETTE.mudBrown,
    water = PALETTE.pondBlue,
    poison = PALETTE.poisonGreen,
    rock = {0.35, 0.35, 0.32},
    mushroom = {0.7, 0.3, 0.5},
  }
  local c = colors[tileType] or PALETTE.swampGreen
  fillRect(data, w, 0, 0, w, w, c)
  if tileType == "grass" then
    for i = 1, 5 do
      setPixel(data, w, math.random(0, w-1), math.random(0, w-1), PALETTE.murkGreen)
    end
  elseif tileType == "mud" then
    fillEllipse(data, w, 16, 20, 8, 4, PALETTE.wetMud)
  elseif tileType == "poison" then
    local alpha = 0.5 + math.sin(frame or 0) * 0.2
    fillEllipse(data, w, 16, 16, 10, 10, {c[1], c[2], c[3], alpha})
    fillEllipse(data, w, 16, 16, 5, 5, PALETTE.slimeGlow)
  elseif tileType == "rock" then
    fillEllipse(data, w, 16, 18, 12, 10, c)
    drawOutline(data, w, w)
  elseif tileType == "mushroom" then
    fillRect(data, w, 14, 16, 4, 12, {0.8, 0.75, 0.6})
    fillEllipse(data, w, 16, 12, 10, 8, c)
  end
end

function Generator.createSheet(frameW, frameH, frameCount, drawFn)
  local sheetW = frameW * frameCount
  local sheetH = frameH
  local sheetData = love.image.newImageData(sheetW, sheetH)
  for i = 0, frameCount - 1 do
    local frameData = love.image.newImageData(frameW, frameH)
    drawFn(frameData, frameW, i + 1)
    sheetData:paste(frameData, i * frameW, 0, 0, 0, frameW, frameH)
  end
  return sheetData
end

function Generator.writeAsepriteJSON(path, frameW, frameH, frameCount, tags)
  local frames = {}
  for i = 0, frameCount - 1 do
    local name = string.format("frame_%d", i)
    frames[name] = {
      frame = {x = i * frameW, y = 0, w = frameW, h = frameH},
      rotated = false,
      trimmed = false,
      spriteSourceSize = {x = 0, y = 0, w = frameW, h = frameH},
      sourceSize = {w = frameW, h = frameH},
      duration = 100
    }
  end

  local meta = {
    app = "ZardFighters Generator",
    version = "1.0",
    format = "RGBA8888",
    size = {w = frameW * frameCount, h = frameH},
    scale = "1",
    frameTags = tags or {{
      name = "default",
      from = 0,
      to = frameCount - 1,
      direction = "forward"
    }}
  }

  local function serialize(t, indent)
    indent = indent or 0
    local sp = string.rep("  ", indent)
    if type(t) ~= "table" then
      if type(t) == "string" then return '"' .. t .. '"'
      else return tostring(t) end
    end
    local isArray = #t > 0 and t[1] ~= nil
    local parts = {}
    if isArray then
      for _, v in ipairs(t) do
        table.insert(parts, serialize(v, indent + 1))
      end
      return "[\n" .. sp .. "  " .. table.concat(parts, ",\n" .. sp .. "  ") .. "\n" .. sp .. "]"
    else
      for k, v in pairs(t) do
        local key = type(k) == "number" and k or '"' .. k .. '"'
        table.insert(parts, sp .. "  " .. key .. ": " .. serialize(v, indent + 1))
      end
      return "{\n" .. table.concat(parts, ",\n") .. "\n" .. sp .. "}"
    end
  end

  local output = {frames = frames, meta = meta}
  local json = require("src.lib.json")
  local lines = {'{'}
  table.insert(lines, '  "frames": {')
  local frameParts = {}
  for name, fdata in pairs(frames) do
    table.insert(frameParts, string.format(
      '    "%s": {"frame":{"x":%d,"y":%d,"w":%d,"h":%d},"duration":%d}',
      name, fdata.frame.x, fdata.frame.y, fdata.frame.w, fdata.frame.h, fdata.duration
    ))
  end
  table.insert(lines, table.concat(frameParts, ",\n"))
  table.insert(lines, '  },')
  table.insert(lines, '  "meta": {')
  table.insert(lines, string.format('    "size": {"w": %d, "h": %d},', frameW * frameCount, frameH))
  table.insert(lines, '    "frameTags": [')
  local tagParts = {}
  for _, tag in ipairs(meta.frameTags) do
    table.insert(tagParts, string.format(
      '      {"name":"%s","from":%d,"to":%d,"direction":"forward"}',
      tag.name, tag.from, tag.to
    ))
  end
  table.insert(lines, table.concat(tagParts, ",\n"))
  table.insert(lines, '    ]')
  table.insert(lines, '  }')
  table.insert(lines, '}')
  love.filesystem.write(path, table.concat(lines, "\n"))
end

function Generator.generateAll()
  local sprites = {
    {name = "mudbelly_idle", w = 96, h = 80, count = 4, anim = "idle"},
    {name = "mudbelly_tongue_windup", w = 96, h = 80, count = 3, anim = "tongue_windup"},
    {name = "mudbelly_tongue_lash", w = 96, h = 80, count = 4, anim = "tongue_lash"},
    {name = "mudbelly_hop_windup", w = 96, h = 80, count = 3, anim = "hop_windup"},
    {name = "mudbelly_hop_slam", w = 96, h = 80, count = 5, anim = "hop_slam"},
    {name = "mudbelly_wart_spit", w = 96, h = 80, count = 4, anim = "idle"},
    {name = "mudbelly_croak_push", w = 96, h = 80, count = 6, anim = "idle"},
    {name = "mudbelly_belly_inflate", w = 96, h = 80, count = 4, anim = "belly_inflate"},
    {name = "mudbelly_bellyquake", w = 96, h = 80, count = 6, anim = "bellyquake"},
    {name = "mudbelly_flee_leap", w = 96, h = 80, count = 5, anim = "hop_slam"},
    {name = "mudbelly_defeated", w = 96, h = 80, count = 4, anim = "defeated"},
    {name = "wizard_idle", w = 32, h = 32, count = 4, anim = "idle", fn = "wizard"},
    {name = "wizard_walk", w = 32, h = 32, count = 6, anim = "walk", fn = "wizard"},
    {name = "wizard_cast", w = 32, h = 32, count = 4, anim = "idle", fn = "wizard"},
    {name = "wizard_dodge", w = 32, h = 32, count = 3, anim = "dodge", fn = "wizard"},
    {name = "projectile_bolt", w = 8, h = 8, count = 2, anim = "idle", fn = "projectile"},
    {name = "projectile_fireball", w = 12, h = 12, count = 3, anim = "idle", fn = "fireball"},
    {name = "projectile_poison", w = 10, h = 10, count = 2, anim = "idle", fn = "poison"},
  }

  for _, s in ipairs(sprites) do
    local sheetData
    if s.fn == "wizard" then
      sheetData = Generator.createSheet(s.w, s.h, s.count, function(data, w, idx)
        Generator.drawWizardFrame(data, w, idx, s.anim)
      end)
    elseif s.fn == "projectile" then
      sheetData = Generator.createSheet(s.w, s.h, s.count, function(data, w, idx)
        fillEllipse(data, w, w/2, w/2, w/2-1, w/2-1, PALETTE.magicPink)
      end)
    elseif s.fn == "fireball" then
      sheetData = Generator.createSheet(s.w, s.h, s.count, function(data, w, idx)
        fillEllipse(data, w, w/2, w/2, w/2-1, w/2-1, PALETTE.magicOrange)
      end)
    elseif s.fn == "poison" then
      sheetData = Generator.createSheet(s.w, s.h, s.count, function(data, w, idx)
        fillEllipse(data, w, w/2, w/2, w/2-1, w/2-1, PALETTE.poisonGreen)
      end)
    else
      sheetData = Generator.createSheet(s.w, s.h, s.count, function(data, w, idx)
        Generator.drawMudbellyFrame(data, w, idx, s.anim)
      end)
    end

    local pngPath = "assets/sprites/" .. s.name .. ".png"
    local pngData = sheetData:encode("png")
    love.filesystem.write(pngPath, pngData)

    Generator.writeAsepriteJSON("assets/sprites/" .. s.name .. ".json", s.w, s.h, s.count, {{
      name = s.anim or "default",
      from = 0,
      to = s.count - 1,
    }})
  end

  -- Tileset
  local tileTypes = {"grass", "mud", "water", "poison", "rock", "mushroom"}
  local tileSheet = love.image.newImageData(32 * #tileTypes, 32)
  for i, ttype in ipairs(tileTypes) do
    local tileData = love.image.newImageData(32, 32)
    Generator.drawTile(tileData, ttype, 0)
    tileSheet:paste(tileData, (i-1) * 32, 0, 0, 0, 32, 32)
  end
  love.filesystem.write("assets/tilesets/swamp.png", tileSheet:encode("png"))

  -- UI icons
  local icons = {
    {name = "icon_fireball", color = PALETTE.magicOrange},
    {name = "icon_mend", color = PALETTE.slimeGlow},
    {name = "icon_frost", color = PALETTE.magicBlue},
    {name = "icon_twig_staff", color = PALETTE.hatBrown},
    {name = "icon_mudbelly_hat", color = PALETTE.toadGreen},
    {name = "icon_toad_slime", color = PALETTE.slimeGlow},
  }
  for _, icon in ipairs(icons) do
    local data = love.image.newImageData(32, 32)
    fillRect(data, 32, 4, 4, 24, 24, icon.color)
    drawOutline(data, 32, 32)
    love.filesystem.write("assets/sprites/" .. icon.name .. ".png", data:encode("png"))
  end

  print("Generated all placeholder sprites.")
end

return Generator
