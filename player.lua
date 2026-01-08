local Bullet = require("bullet")
local Utils = require("utils")

local Player = {}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    
    self.x = x
    self.y = y
    self.radius = 15
    self.angle = 0
    self.speed = 200
    self.velocity = {x = 0, y = 0}
    self.acceleration = 300
    self.friction = 0.97
    self.cooldown = 0
    self.shootDelay = 0.2
    self.alive = true
    self.invulnerable = 0
    self.blinkTimer = 0
    self.bullets = {}
    
    return self
end

function Player:update(dt, width, height)
    if self.invulnerable > 0 then
        self.invulnerable = self.invulnerable - dt
        self.blinkTimer = self.blinkTimer + dt
    end
    
    if self.cooldown > 0 then
        self.cooldown = self.cooldown - dt
    end
    
    self.velocity.x = self.velocity.x * self.friction
    self.velocity.y = self.velocity.y * self.friction
    
    self.x = self.x + self.velocity.x * dt
    self.y = self.y + self.velocity.y * dt
    
    Utils.screenWrap(self, width, height)
    
    for i = #self.bullets, 1, -1 do
        local bullet = self.bullets[i]
        bullet:update(dt)
        
        if bullet:isOffScreen(width, height) then
            table.remove(self.bullets, i)
        end
    end
end

function Player:draw()
    love.graphics.setColor(Utils.colors.bullet)
    for _, bullet in ipairs(self.bullets) do
        bullet:draw()
    end
    
    if self.alive and (self.invulnerable <= 0 or math.floor(self.blinkTimer * 10) % 2 == 0) then
        love.graphics.setColor(Utils.colors.player)
        love.graphics.circle("fill", self.x, self.y, self.radius)
        love.graphics.setColor(Utils.colors.playerOutline)
        love.graphics.circle("line", self.x, self.y, self.radius)
        
        local tipX = self.x + math.cos(self.angle) * self.radius * 1.5
        local tipY = self.y + math.sin(self.angle) * self.radius * 1.5
        love.graphics.setColor(Utils.colors.playerOutline)
        love.graphics.circle("fill", tipX, tipY, 5)
    end
end

function Player:rotateLeft(dt)
    self.angle = self.angle - 4 * dt
end

function Player:rotateRight(dt)
    self.angle = self.angle + 4 * dt
end

function Player:accelerate(dt)
    self.velocity.x = self.velocity.x + math.cos(self.angle) * self.acceleration * dt
    self.velocity.y = self.velocity.y + math.sin(self.angle) * self.acceleration * dt
end

function Player:shoot()
    if self.cooldown <= 0 and self.alive then
        local bulletSpeed = 400
        local bulletX = self.x + math.cos(self.angle) * (self.radius + 5)
        local bulletY = self.y + math.sin(self.angle) * (self.radius + 5)
        
        local bullet = Bullet.new(
            bulletX,
            bulletY,
            self.angle,
            bulletSpeed + (self.velocity.x * 0.5 + self.velocity.y * 0.5)
        )
        table.insert(self.bullets, bullet)
        
        self.cooldown = self.shootDelay
    end
end

function Player:takeDamage()
    self.invulnerable = 2
    return true
end

function Player:reset(x, y)
    self.x = x
    self.y = y
    self.velocity = {x = 0, y = 0}
    self.angle = 0
    self.alive = true
    self.invulnerable = 1.5
    self.bullets = {}
end

return Player