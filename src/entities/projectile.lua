local Projectile = {}
Projectile.__index = Projectile

function Projectile.new(x, y, angle, speed, damage, owner, opts)
  local self = setmetatable({}, Projectile)
  self.x = x
  self.y = y
  self.vx = math.cos(angle) * speed
  self.vy = math.sin(angle) * speed
  self.damage = damage
  self.owner = owner
  self.radius = opts and opts.radius or 4
  self.lifetime = opts and opts.lifetime or 3
  self.sprite = opts and opts.sprite or "projectile_bolt"
  self.explodes = opts and opts.explodes or false
  self.explodeRadius = opts and opts.explodeRadius or 0
  self.statusEffect = opts and opts.statusEffect or nil
  self.statusDuration = opts and opts.statusDuration or 0
  self.partBias = opts and opts.partBias or nil
  self.alive = true
  return self
end

function Projectile:update(dt)
  self.x = self.x + self.vx * dt
  self.y = self.y + self.vy * dt
  self.lifetime = self.lifetime - dt
  if self.lifetime <= 0 then self.alive = false end
end

function Projectile:getHitbox()
  return self.x - self.radius, self.y - self.radius, self.radius * 2, self.radius * 2
end

return Projectile
