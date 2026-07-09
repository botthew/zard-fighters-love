local Monster = {}
Monster.__index = Monster

function Monster.new(x, y, def, attacks)
  local self = setmetatable({}, Monster)
  self.x = x
  self.y = y
  self.w = 80
  self.h = 70
  self.def = def
  self.attacks = attacks
  self.maxHp = def.maxHealth
  self.hp = def.maxHealth
  self.facingRight = false
  self.state = "idle"
  self.stateTimer = 0
  self.attackCooldowns = {}
  self.currentAttack = nil
  self.telegraph = nil
  self.parts = {}
  for _, part in ipairs(def.parts) do
    self.parts[part.id] = {durability = part.maxDurability, max = part.maxDurability, broken = false}
  end
  self.slowed = 0
  self.stunned = 0
  self.area = 1
  self.finalPhase = false
  self.fleeing = false
  self.attackList = def.attacks.area1
  self.animState = "idle"
  self.knockbackVx = 0
  self.knockbackVy = 0
  return self
end

function Monster:update(dt, player)
  self.slowed = math.max(0, self.slowed - dt)
  self.stunned = math.max(0, self.stunned - dt)

  for id, _ in pairs(self.attackCooldowns) do
    self.attackCooldowns[id] = math.max(0, self.attackCooldowns[id] - dt)
  end

  if self.fleeing then return end
  if self.stunned > 0 then return end

  local dx = player.x - self.x
  self.facingRight = dx > 0

  if self.state == "idle" then
    self.stateTimer = self.stateTimer - dt
    if self.stateTimer <= 0 then
      self:pickAttack(player)
    end
    local moveSpeed = 30 * (self.slowed > 0 and 0.5 or 1)
    local dist = math.sqrt(dx*dx + (player.y - self.y)^2)
    if dist > 100 then
      local len = dist
      self.x = self.x + (dx/len) * moveSpeed * dt
      self.y = self.y + ((player.y - self.y)/len) * moveSpeed * dt
    end
  elseif self.state == "windup" then
    self.stateTimer = self.stateTimer - dt
    if self.stateTimer <= 0 then
      self.state = "attack"
      self.stateTimer = self.currentAttack.duration or 0.5
      self.telegraph = nil
    end
  elseif self.state == "attack" then
    self.stateTimer = self.stateTimer - dt
    if self.stateTimer <= 0 then
      self.state = "idle"
      self.stateTimer = 1.0 + math.random() * 1.5
      self.currentAttack = nil
    end
  end

  self.x = self.x + self.knockbackVx * dt
  self.y = self.y + self.knockbackVy * dt
  self.knockbackVx = self.knockbackVx * 0.9
  self.knockbackVy = self.knockbackVy * 0.9
end

function Monster:pickAttack(player)
  local available = {}
  for _, atkId in ipairs(self.attackList) do
    local atk = self.attacks[atkId]
    if atk and (self.attackCooldowns[atkId] or 0) <= 0 then
      if atkId == "bellyquake" and not self.finalPhase then
        -- skip
      elseif self.parts.tongue and self.parts.tongue.broken and atkId == "tongue_lash" then
        -- reduced frequency handled by longer cooldown
        if math.random() > 0.3 then
          table.insert(available, atkId)
        end
      else
        table.insert(available, atkId)
      end
    end
  end

  if self.finalPhase then
  for _, atkId in ipairs(self.def.attacks.finalPhase or {}) do
      local atk = self.attacks[atkId]
      if atk and (self.attackCooldowns[atkId] or 0) <= 0 then
        table.insert(available, atkId)
      end
    end
  end

  if #available == 0 then
    self.stateTimer = 0.5
    return
  end

  local chosen = available[math.random(#available)]
  self:startAttack(chosen, player)
end

function Monster:startAttack(atkId, player)
  local atk = self.attacks[atkId]
  if not atk then return end

  self.currentAttack = {
    id = atkId,
    data = atk,
    duration = 0.5,
    targetX = player.x,
    targetY = player.y,
    executed = false,
  }
  self.state = "windup"
  self.stateTimer = atk.telegraphDuration
  self.attackCooldowns[atkId] = atk.cooldown
  self.animState = atk.windupAnimation or atk.animation

  self.telegraph = {
    type = atk.type,
    x = self.x,
    y = self.y,
    targetX = player.x,
    targetY = player.y,
    radius = atk.aoeRadius or atk.range,
    timer = atk.telegraphDuration,
    attack = atk,
  }
end

function Monster:takeDamage(amount, partId)
  self.hp = math.max(0, self.hp - amount)
  if partId and self.parts[partId] and not self.parts[partId].broken then
    self.parts[partId].durability = self.parts[partId].durability - amount
    if self.parts[partId].durability <= 0 then
      self.parts[partId].broken = true
    end
  end
end

function Monster:shouldFlee()
  return self.area == 1 and self.hp <= self.maxHp * self.def.fleeThreshold and not self.fleeing
end

function Monster:enterArea2()
  self.area = 2
  self.attackList = self.def.attacks.area2
end

function Monster:enterFinalPhase()
  self.finalPhase = true
end

function Monster:getHitbox()
  return self.x - self.w/2, self.y - self.h/2, self.w, self.h
end

function Monster:getPartAtPoint(px, py)
  local mx, my = self.x, self.y
  local dx, dy = px - mx, py - my
  if dy < -10 and dy > -40 then
    if self.facingRight and dx > 10 then return "tongue"
    elseif not self.facingRight and dx < -10 then return "tongue" end
  end
  if dy > -10 and dy < 20 then return "belly_sac" end
  if dy > 15 then return "hind_legs" end
  return nil
end

function Monster:isAlive()
  return self.hp > 0
end

return Monster
