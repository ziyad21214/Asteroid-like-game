local Utils = {}

Utils.colors = {
    background = {0.05, 0.05, 0.1},
    player = {0.2, 0.7, 1},
    playerOutline = {0.4, 0.9, 1},
    bullet = {1, 1, 0.5},
    enemy = {1, 0.3, 0.3},
    enemyOutline = {1, 0.5, 0.5},
    text = {0.9, 0.9, 0.9},
    ui = {0.3, 0.8, 0.3}
}

function Utils.distance(x1, y1, x2, y2)
    local dx = x2 - x1
    local dy = y2 - y1
    return math.sqrt(dx*dx + dy*dy)
end

function Utils.normalize(x, y)
    local length = math.sqrt(x*x + y*y)
    if length > 0 then
        return x/length, y/length
    end
    return 0, 0
end

function Utils.screenWrap(entity, width, height)
    if entity.x < 0 then entity.x = width end
    if entity.x > width then entity.x = 0 end
    if entity.y < 0 then entity.y = height end
    if entity.y > height then entity.y = 0 end
end

function Utils.checkCollision(entity1, entity2)
    local dx = entity1.x - entity2.x
    local dy = entity1.y - entity2.y
    local distance = math.sqrt(dx*dx + dy*dy)
    return distance < (entity1.size or entity1.radius) + (entity2.size or entity2.radius)
end

return Utils