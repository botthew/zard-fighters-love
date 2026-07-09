local Graphics = require("src.systems.graphics")
local Input = require("src.systems.input")
local Save = require("src.systems.save")
local Data = require("data.init")
local Assets = require("src.systems.assets")
local bump = require("src.lib.bump")
local Player = require("src.entities.player")
local Monster = require("src.entities.monster")
local Projectile = require("src.entities.projectile")

local Combat = {}

function Combat:enter(params)
  params = params or {}
  self.area = params.area or 1
  self.arenaId = params.arenaId or "bog_clearing"
  self.chaseEffects = params.chaseEffects or G.chaseEffects or {}
  self.paused = false
  self.camera = {x = 0, y = 0}
  self.projectiles = {}
  self.poisonPuddles = {}
  self.damageNumbers = {}
  self.eventFeed = {}
  self.fleeTimer = 0
  self.fleeText = false
  self.finalPhaseText = false
  self.finalPhaseShown = false
  self.attackWarning = nil
  self.huntResult = nil

  self.arena = Data.getArena(self.arenaId)
  self.monsterDef = Data.getMonster("mudbelly_toad")
  self.attacks = Data.getMonsterAttacks()
  self.staffData = Data.getStaff(Save.data.selectedStaff)
  self.spell1 = Data.getSpell(Save.data.selectedSpells[1])
  self.spell2 = Data.getSpell(Save.data.selectedSpells[2])

  self.world = bump.newWorld(64)

  local ps = self.arena.playerSpawn
  local ms = self.arena.monsterSpawn
  if self.chaseEffects.playerStartOffset then
    ps.x = ps.x + (self.chaseEffects.playerStartOffset.x or 0)
    ps.y = ps.y + (self.chaseEffects.playerStartOffset.y or 0)
  end

  self.player = Player.new(ps.x, ps.y, Save.data, self.staffData)
  self.monster = Monster.new(ms.x, ms.y, self.monsterDef, self.attacks)

  if self.area == 2 and G.monsterHp then
    self.monster.hp = G.monsterHp
    if self.chaseEffects.monsterHeal then
      self.monster.hp = math.min(self.monster.maxHp, self.monster.hp + self.chaseEffects.monsterHeal)
    end
  end

  if self.area == 2 then
    self.monster:enterArea2()
    if self.chaseEffects.monsterSlow then
      self.monster.slowed = self.chaseEffects.monsterSlow
    end
    if self.chaseEffects.playerHeal then
      self.player:heal(self.chaseEffects.playerHeal)
    end
    if self.chaseEffects.revealFirstAttack then
      self.attackWarning = "The toad will open with a Tongue Lash!"
    end
  end

  self.world:add(self.player, self.player.x - 8, self.player.y - 8, 16, 16)
  self.world:add(self.monster, self.monster.x - 40, self.monster.y - 35, 80, 70)

  local bounds = self.arena.boundaries
  self.world:add("wall_top", bounds.x, bounds.y - 10, bounds.w, 10)
  self.world:add("wall_bottom", bounds.x, bounds.y + bounds.h, bounds.w, 10)
  self.world:add("wall_left", bounds.x - 10, bounds.y, 10, bounds.h)
  self.world:add("wall_right", bounds.x + bounds.w, bounds.y, 10, bounds.h)

  for i, obs in ipairs(self.arena.obstacles) do
    self.world:add("obs_" .. i, obs.x, obs.y, obs.w, obs.h)
  end

  Save.data.mudbellyAttempts = (Save.data.mudbellyAttempts or 0) + 1
  Save.updateBestiary("mudbelly_toad", {encountered = true})
  Save.save()

  self:addFeed("Hunt started! Area " .. self.area)
  if self.attackWarning then
    self:addFeed(self.attackWarning)
  end
end

function Combat:addFeed(msg)
  table.insert(self.eventFeed, 1, {text = msg, timer = 4.0})
  if #self.eventFeed > 5 then table.remove(self.eventFeed) end
end

function Combat:addDamageNumber(x, y, amount, color)
  table.insert(self.damageNumbers, {x = x, y = y, amount = amount, timer = 1.0, color = color or {1, 0.3, 0.3}})
end

function Combat:isInMud(x, y)
  for _, zone in ipairs(self.arena.mudZones) do
    if x >= zone.x and x <= zone.x + zone.w and y >= zone.y and y <= zone.y + zone.h then
      return true
    end
  end
  return false
end

function Combat:fireStaff()
  if self.player.attackCooldown > 0 then return end
  self.player.attackCooldown = self.staffData.fireRate
  local angle = self.player.aimAngle
  local p = Projectile.new(
    self.player.x + math.cos(angle) * 12,
    self.player.y + math.sin(angle) * 12,
    angle, self.staffData.projectileSpeed, self.staffData.damage, "player",
    {sprite = "projectile_bolt", radius = 4}
  )
  table.insert(self.projectiles, p)
end

function Combat:castSpell(index)
  local spell = index == 1 and self.spell1 or self.spell2
  if self.player.spellCooldowns[index] > 0 then return end
  self.player.spellCooldowns[index] = spell.cooldown

  if spell.type == "healing" then
    self.player:heal(spell.healAmount)
    self:addFeed("Mend restored " .. spell.healAmount .. " HP!")
    self:addDamageNumber(self.player.x, self.player.y - 20, "+" .. spell.healAmount, {0.3, 0.9, 0.3})
    return
  end

  local angle = self.player.aimAngle
  local opts = {
    sprite = spell.id == "fireball" and "projectile_fireball" or "projectile_bolt",
    radius = spell.id == "fireball" and 6 or 5,
    explodes = spell.id == "fireball",
    explodeRadius = spell.areaRadius,
    statusEffect = spell.statusEffect,
    statusDuration = spell.statusDuration,
  }
  local p = Projectile.new(
    self.player.x + math.cos(angle) * 12,
    self.player.y + math.sin(angle) * 12,
    angle, spell.projectileSpeed or 200, spell.damage or 10, "player", opts
  )
  table.insert(self.projectiles, p)
  self.player.animState = "cast"
end

function Combat:update(dt)
  if self.paused or self.fleeText or self.huntResult then return end

  Input.update()
  self.player:update(dt, Input, self.world)

  -- Mud slow
  if self:isInMud(self.player.x, self.player.y) then
    -- handled via slowed in player, apply extra slow
    if self.player.slowed <= 0 then
      self.player.slowed = 0.1
    end
  end

  -- Poison puddles
  for _, puddle in ipairs(self.poisonPuddles) do
    local dx = self.player.x - puddle.x
    local dy = self.player.y - puddle.y
    if dx*dx + dy*dy < puddle.radius * puddle.radius then
      puddle.tick = (puddle.tick or 0) - dt
      if puddle.tick <= 0 then
        self.player:takeDamage(3)
        puddle.tick = 0.5
        self:addFeed("Poison damage!")
      end
    end
  end

  -- Input actions
  if Input.isMouseDown(1) then self:fireStaff() end
  if Input.isDown("q") then self:castSpell(1) end
  if Input.isDown("e") then self:castSpell(2) end
  if Input.isDown("space") then
    local dx, dy = Input.getMovement()
    self.player:dash(dx, dy)
  end

  self.world:update(self.monster, self.monster.x - 40, self.monster.y - 35)
  self.world:update(self.player, self.player.x - 8, self.player.y - 8)

  if not self.monster.fleeing then
    self.monster:update(dt, self.player)
  end

  -- Execute monster attack
  if self.monster.state == "attack" and self.monster.currentAttack and not self.monster.currentAttack.executed then
    self:executeMonsterAttack()
    self.monster.currentAttack.executed = true
    self.monster.animState = self.monster.currentAttack.data.animation
  end

  -- Update telegraph
  if self.monster.telegraph then
    self.monster.telegraph.timer = self.monster.telegraph.timer - dt
  end

  -- Projectiles
  for i = #self.projectiles, 1, -1 do
    local p = self.projectiles[i]
    p:update(dt)
    if not p.alive then
      table.remove(self.projectiles, i)
    elseif p.owner == "player" then
      local mx, my, mw, mh = self.monster:getHitbox()
      local px, py, pw, ph = p:getHitbox()
      if px < mx + mw and px + pw > mx and py < my + mh and py + ph > my then
        local partId = self.monster:getPartAtPoint(p.x, p.y)
        self.monster:takeDamage(p.damage, partId)
        self:addDamageNumber(p.x, p.y, p.damage)
        if partId and self.monster.parts[partId] and self.monster.parts[partId].broken then
          self:addFeed(partId:gsub("_", " ") .. " broken!")
          Save.updateBestiary("mudbelly_toad", {partsBroken = {partId}})
        end
        if p.explodes then
          -- AOE damage already applied on hit for MVP
        end
        if p.statusEffect == "slow" then
          self.monster.slowed = p.statusDuration or 2
        end
        p.alive = false
        table.remove(self.projectiles, i)
      end
    end
  end

  -- Phase checks
  if self.monster:shouldFlee() then
    self.monster.fleeing = true
    self.fleeText = true
    self.fleeTimer = 3.0
    G.monsterHp = self.monster.hp
    self:addFeed("The Mudbelly Toad flees deeper into the swamp!")
  end

  if self.area == 2 and not self.monster.finalPhase then
    if self.monster.hp <= self.monster.maxHp * self.monsterDef.finalPhaseThreshold then
      self.monster:enterFinalPhase()
      if not self.finalPhaseShown then
        self.finalPhaseText = true
        self.finalPhaseTimer = 3.0
        self.finalPhaseShown = true
        self:addFeed("The Mudbelly Toad swells like a cursed balloon!")
      end
    end
  end

  -- Flee transition
  if self.fleeText then
    self.fleeTimer = self.fleeTimer - dt
    if self.fleeTimer <= 0 then
      G.sceneManager:switch("chase")
    end
  end

  if self.finalPhaseText then
    self.finalPhaseTimer = self.finalPhaseTimer - dt
    if self.finalPhaseTimer <= 0 then
      self.finalPhaseText = false
    end
  end

  -- Win/lose
  if not self.monster:isAlive() then
    self:endHunt(true)
  elseif not self.player:isAlive() then
    self:endHunt(false)
  end

  -- Camera follow player
  self.camera.x = self.player.x - Graphics.LOGICAL_W / 2
  self.camera.y = self.player.y - Graphics.LOGICAL_H / 2

  -- Anims
  for name, sprite in pairs(Assets.sprites) do
    if sprite.animations then
      for _, anim in pairs(sprite.animations) do
        -- updated per-draw
      end
    end
  end

  -- Feed timers
  for _, entry in ipairs(self.eventFeed) do
    entry.timer = entry.timer - dt
  end

  for i = #self.damageNumbers, 1, -1 do
    self.damageNumbers[i].timer = self.damageNumbers[i].timer - dt
    self.damageNumbers[i].y = self.damageNumbers[i].y - 20 * dt
    if self.damageNumbers[i].timer <= 0 then
      table.remove(self.damageNumbers, i)
    end
  end
end

function Combat:executeMonsterAttack()
  local atk = self.monster.currentAttack.data
  local atkId = self.monster.currentAttack.id
  Save.updateBestiary("mudbelly_toad", {knownAttacks = {atkId}})

  if atk.type == "line" then
    local dx = self.player.x - self.monster.x
    local dy = self.player.y - self.monster.y
    local dist = math.sqrt(dx*dx + dy*dy)
    local range = atk.range
    if self.monster.parts.tongue and self.monster.parts.tongue.broken then
      range = range * 0.6
    end
    if dist < range then
      local dot = (dx/dist) * math.cos(0) + (dy/dist) * math.sin(0)
      if dist < range then
        self.player:takeDamage(atk.damage)
        self:addDamageNumber(self.player.x, self.player.y, atk.damage, {0.9, 0.3, 0.3})
        if atk.effect == "pull" then
          local pullStr = atk.pullStrength or 80
          local pdx = -dx / dist * pullStr * 0.05
          local pdy = -dy / dist * pullStr * 0.05
          self.player.x = self.player.x + pdx
          self.player.y = self.player.y + pdy
        end
        self:addFeed("Tongue Lash hit!")
      end
    end
  elseif atk.type == "aoe" then
    local tx = self.monster.currentAttack.targetX
    local ty = self.monster.currentAttack.targetY
    local radius = atk.aoeRadius or 35
    if atkId == "croak_push" then
      tx, ty = self.monster.x, self.monster.y
      radius = atk.aoeRadius
    end
    if atkId == "bellyquake" then
      tx, ty = self.monster.x, self.monster.y
      radius = atk.aoeRadius
    end
    local dx = self.player.x - tx
    local dy = self.player.y - ty
    if dx*dx + dy*dy < radius * radius then
      self.player:takeDamage(atk.damage)
      self:addDamageNumber(self.player.x, self.player.y, atk.damage, {0.9, 0.3, 0.3})
      if atk.effect == "knockback" then
        local dist = math.sqrt(dx*dx + dy*dy)
        if dist > 0 then
          self.player.x = self.player.x + (dx/dist) * (atk.knockbackStrength or 80) * 0.05
          self.player.y = self.player.y + (dy/dist) * (atk.knockbackStrength or 80) * 0.05
        end
      end
      self:addFeed(atk.name .. " hit!")
    end
    if atk.effect == "mud_puddle" then
      table.insert(self.poisonPuddles, {x = tx, y = ty, radius = 25, tick = 0})
    end
  elseif atk.type == "projectile" then
    local angle = math.atan2(
      self.player.y - self.monster.y,
      self.player.x - self.monster.x
    )
    local p = Projectile.new(self.monster.x, self.monster.y, angle, 150, atk.damage, "monster",
      {sprite = "projectile_poison", radius = 5, lifetime = 2})
    p.landsAt = {x = self.player.x, y = self.player.y}
    table.insert(self.projectiles, p)
    -- Create poison puddle at player position (predicted)
    table.insert(self.poisonPuddles, {x = self.player.x, y = self.player.y, radius = 20, tick = 0})
  end
end

function Combat:endHunt(victory)
  if self.huntResult then return end
  self.huntResult = victory

  local materials = {}
  if victory then
    Save.data.mudbellyVictories = (Save.data.mudbellyVictories or 0) + 1
    materials.toad_slime = math.random(2, 5)
    if math.random() < 0.6 then materials.sticky_tongue = 1 end
    if math.random() < 0.5 then materials.bog_wart = math.random(1, 2) end
    if math.random() < 0.4 then materials.toad_hide = 1 end
    if math.random() < 0.1 then materials.bog_amber = 1 end
    Save.updateBestiary("mudbelly_toad", {
      defeated = 1,
      knownRewards = {"toad_slime", "mudbelly_hat"},
    })
  else
    materials.toad_slime = 1
    Save.updateBestiary("mudbelly_toad", {encountered = true})
  end

  Save.save()
  G.sceneManager:switch("rewards", {victory = victory, materials = materials})
end

function Combat:drawArena()
  local cam = self.camera
  local bounds = self.arena.boundaries

  -- Ground
  love.graphics.setColor(0.2, 0.32, 0.14)
  love.graphics.rectangle("fill", bounds.x - cam.x, bounds.y - cam.y, bounds.w, bounds.h)

  -- Mud zones
  for _, zone in ipairs(self.arena.mudZones) do
    love.graphics.setColor(0.36, 0.25, 0.19, 0.7)
    love.graphics.rectangle("fill", zone.x - cam.x, zone.y - cam.y, zone.w, zone.h)
  end

  -- Poison zones (arena)
  for _, zone in ipairs(self.arena.poisonZones or {}) do
    love.graphics.setColor(0.29, 0.55, 0.19, 0.5)
    love.graphics.rectangle("fill", zone.x - cam.x, zone.y - cam.y, zone.w, zone.h)
  end

  -- Obstacles
  for _, obs in ipairs(self.arena.obstacles) do
    if obs.type == "rock" then
      love.graphics.setColor(0.35, 0.35, 0.32)
      love.graphics.rectangle("fill", obs.x - cam.x, obs.y - cam.y, obs.w, obs.h, 4, 4)
    elseif obs.type == "log" then
      love.graphics.setColor(0.4, 0.28, 0.15)
      love.graphics.rectangle("fill", obs.x - cam.x, obs.y - cam.y, obs.w, obs.h, 2, 2)
    elseif obs.type == "mushroom" then
      love.graphics.setColor(0.7, 0.3, 0.5)
      love.graphics.circle("fill", obs.x + 16 - cam.x, obs.y + 16 - cam.y, 10)
      love.graphics.setColor(0.8, 0.75, 0.6)
      love.graphics.rectangle("fill", obs.x + 13 - cam.x, obs.y + 18 - cam.y, 6, 10)
    end
  end

  -- Dynamic poison puddles
  for _, puddle in ipairs(self.poisonPuddles) do
    love.graphics.setColor(0.29, 0.55, 0.19, 0.6)
    love.graphics.circle("fill", puddle.x - cam.x, puddle.y - cam.y, puddle.radius)
    love.graphics.setColor(0.48, 0.80, 0.25, 0.4)
    love.graphics.circle("fill", puddle.x - cam.x, puddle.y - cam.y, puddle.radius * 0.5)
  end
end

function Combat:drawEntity(spriteName, x, y, flipX, animName)
  local sprite = Assets.getSprite(spriteName)
  if sprite then
    local anim = sprite.animations[animName or "default"]
    if anim then
      anim:update(love.timer.getDelta())
      local sx = flipX and -1 or 1
      anim:draw(sprite.image, x - self.camera.x, y - self.camera.y, 0, sx, 1, sprite.width/2, sprite.height/2)
    end
  else
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.circle("fill", x - self.camera.x, y - self.camera.y, 8)
  end
end

function Combat:draw()
  love.graphics.clear(0.08, 0.1, 0.06)
  Graphics.begin()

  self:drawArena()

  -- Telegraphs
  if self.monster.telegraph and self.monster.telegraph.timer > 0 then
    local tg = self.monster.telegraph
    local atk = tg.attack
    if tg.type == "line" then
      love.graphics.setColor(0.9, 0.3, 0.4, 0.5)
      local dx = tg.targetX - tg.x
      local dy = tg.targetY - tg.y
      local len = math.sqrt(dx*dx + dy*dy)
      if len > 0 then
        love.graphics.line(tg.x - self.camera.x, tg.y - self.camera.y,
          tg.x - self.camera.x + dx/len * atk.range, tg.y - self.camera.y + dy/len * atk.range)
      end
    elseif tg.type == "aoe" or tg.type == "projectile" then
      love.graphics.setColor(0.9, 0.3, 0.3, 0.3)
      local tx = tg.targetX or tg.x
      local ty = tg.targetY or tg.y
      local r = atk.aoeRadius or 35
      love.graphics.circle("fill", tx - self.camera.x, ty - self.camera.y, r)
    end
  end

  -- Monster
  local mAnim = self.monster.animState or "idle"
  local mSprite = "mudbelly_" .. mAnim
  if not Assets.getSprite(mSprite) then mSprite = "mudbelly_idle" end
  self:drawEntity(mSprite, self.monster.x, self.monster.y, not self.monster.facingRight, "default")

  -- Player
  local pAnim = self.player.animState or "idle"
  local pSprite = "wizard_" .. pAnim
  if not Assets.getSprite(pSprite) then pSprite = "wizard_idle" end
  self:drawEntity(pSprite, self.player.x, self.player.y, not self.player.facingRight, "default")

  -- Aim line
  love.graphics.setColor(1, 1, 1, 0.2)
  local ax = self.player.x + math.cos(self.player.aimAngle) * 30
  local ay = self.player.y + math.sin(self.player.aimAngle) * 30
  love.graphics.line(self.player.x - self.camera.x, self.player.y - self.camera.y,
    ax - self.camera.x, ay - self.camera.y)

  -- Projectiles
  for _, p in ipairs(self.projectiles) do
    local sprite = Assets.getSprite(p.sprite)
    if sprite then
      love.graphics.setColor(1, 1, 1)
      love.graphics.draw(sprite.image, p.x - self.camera.x, p.y - self.camera.y, 0, 1, 1,
        sprite.width/2, sprite.height/2)
    else
      love.graphics.setColor(0.9, 0.5, 0.9)
      love.graphics.circle("fill", p.x - self.camera.x, p.y - self.camera.y, p.radius)
    end
  end

  -- Damage numbers
  for _, dn in ipairs(self.damageNumbers) do
    love.graphics.setColor(dn.color)
    love.graphics.print(tostring(dn.amount), dn.x - self.camera.x, dn.y - self.camera.y)
  end

  -- HUD
  self:drawHUD()

  -- Overlays
  if self.fleeText then
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", 0, 0, Graphics.LOGICAL_W, Graphics.LOGICAL_H)
    Graphics.drawCenteredText("The Mudbelly Toad lets out a furious croak,", 140, nil, {0.9, 0.85, 0.6})
    Graphics.drawCenteredText("splashes through the reeds, and escapes", 160, nil, {0.9, 0.85, 0.6})
    Graphics.drawCenteredText("deeper into the swamp.", 180, nil, {0.9, 0.85, 0.6})
  end

  if self.finalPhaseText then
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, Graphics.LOGICAL_W, Graphics.LOGICAL_H)
    Graphics.drawCenteredText("The Mudbelly Toad swells like a cursed balloon.", 150, nil, {0.9, 0.5, 0.3})
    Graphics.drawCenteredText("The whole pond starts to shake.", 170, nil, {0.9, 0.5, 0.3})
  end

  if self.paused then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, Graphics.LOGICAL_W, Graphics.LOGICAL_H)
    Graphics.drawCenteredText("PAUSED", 160, nil, {1, 1, 1})
    Graphics.drawCenteredText("ESC to resume", 190, nil, {0.7, 0.7, 0.7})
  end

  love.graphics.setColor(1, 1, 1)
  Graphics.finish()
end

function Combat:drawHUD()
  -- Player HP
  love.graphics.setColor(0.15, 0.15, 0.12, 0.8)
  love.graphics.rectangle("fill", 10, 10, 104, 14, 3, 3)
  love.graphics.setColor(0.3, 0.8, 0.3)
  love.graphics.rectangle("fill", 12, 12, 100 * (self.player.hp / self.player.maxHp), 10, 2, 2)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("HP " .. math.floor(self.player.hp), 14, 11)

  -- Monster HP
  love.graphics.setColor(0.15, 0.15, 0.12, 0.8)
  love.graphics.rectangle("fill", Graphics.LOGICAL_W - 154, 10, 144, 14, 3, 3)
  love.graphics.setColor(0.8, 0.3, 0.3)
  love.graphics.rectangle("fill", Graphics.LOGICAL_W - 152, 12, 140 * (self.monster.hp / self.monster.maxHp), 10, 2, 2)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Mudbelly " .. math.floor(self.monster.hp), Graphics.LOGICAL_W - 150, 11)

  -- Spell cooldowns
  local spellNames = {self.spell1.name, self.spell2.name}
  for i = 1, 2 do
    local bx = 10 + (i - 1) * 50
    local cd = self.player.spellCooldowns[i]
    local ready = cd <= 0
    love.graphics.setColor(ready and {0.3, 0.4, 0.25} or {0.2, 0.2, 0.18})
    love.graphics.rectangle("fill", bx, 30, 44, 20, 3, 3)
    love.graphics.setColor(1, 1, 1)
    local label = (i == 1 and "Q:" or "E:") .. spellNames[i]:sub(1, 4)
    love.graphics.print(label, bx + 3, 35)
    if cd > 0 then
      love.graphics.setColor(0.8, 0.3, 0.3)
      love.graphics.print(string.format("%.1f", cd), bx + 20, 35)
    end
  end

  -- Dodge cooldown
  local dodgeReady = self.player.dashCooldown <= 0
  love.graphics.setColor(dodgeReady and {0.3, 0.4, 0.25} or {0.2, 0.2, 0.18})
  love.graphics.rectangle("fill", 110, 30, 50, 20, 3, 3)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("SPC", 118, 35)

  -- Part status
  local py = 55
  for id, part in pairs(self.monster.parts) do
    local color = part.broken and {0.8, 0.3, 0.3} or {0.5, 0.7, 0.5}
    love.graphics.setColor(color)
    love.graphics.print(id:sub(1, 4):upper() .. (part.broken and " X" or ""), Graphics.LOGICAL_W - 80, py)
    py = py + 12
  end

  -- Event feed
  local fy = Graphics.LOGICAL_H - 70
  for _, entry in ipairs(self.eventFeed) do
    if entry.timer > 0 then
      love.graphics.setColor(1, 1, 1, math.min(1, entry.timer))
      love.graphics.print(entry.text, 10, fy)
      fy = fy + 14
    end
  end

  -- Controls hint
  love.graphics.setColor(0.5, 0.55, 0.45)
  love.graphics.print("WASD move | Mouse aim | LMB staff | Q/E spells | Space dodge | Esc pause", 10, Graphics.LOGICAL_H - 16)
end

function Combat:keypressed(key)
  if key == "escape" then
    self.paused = not self.paused
  end
end

return Combat
