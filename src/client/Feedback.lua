local SoundService = game:GetService("SoundService")

local Feedback = {}
Feedback.__index = Feedback

local CREAM = Color3.fromRGB(255, 239, 202)
local GOLD = Color3.fromRGB(229, 185, 91)
local INK = Color3.fromRGB(110, 79, 56)
local supported = { Hit = true, Block = true, Parry = true, Counter = true, Evade = true }

function Feedback.new(config, parent)
    local self = setmetatable({
        config = config, pool = {}, active = {}, sounds = {}, seen = {}, seenOrder = {},
        low = false, freezeUntil = 0, impulse = 0,
    }, Feedback)
    for i = 1, 48 do
        local part = Instance.new("Part")
        part.Name = "ImpactShape"
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.SmoothPlastic
        part.Transparency = 1
        part.Size = Vector3.new(0.1, 0.1, 0.1)
        part.Parent = parent
        self.pool[i] = part
    end
    for name, assetId in pairs(config.Audio) do
        if assetId ~= "" then
            local sound = Instance.new("Sound")
            sound.Name = name
            sound.SoundId = assetId
            sound.Volume = 0.55
            sound.Parent = SoundService
            self.sounds[name] = sound
        end
    end
    return self
end

function Feedback:clear()
    for _, part in ipairs(self.pool) do part.Transparency = 1 end
    table.clear(self.active)
    table.clear(self.seen)
    table.clear(self.seenOrder)
    self.freezeUntil, self.impulse = 0, 0
    for _, sound in pairs(self.sounds) do sound:Stop() end
end

-- Offsets and lengths are in studs in the contact plane. The plane faces the viewing
-- camera at emission so both combatants can read the same mark from opposite sides.
function Feedback:stroke(plane, angle, radius, travel, length, width, tangent, color, start, duration)
    for _, part in ipairs(self.pool) do
        if not self.active[part] then
            self.active[part] = {
                axis = plane * CFrame.Angles(0, 0, angle),
                radius = radius, travel = travel, length = length, width = width,
                rotation = tangent and CFrame.Angles(0, 0, math.pi / 2) or CFrame.identity,
                start = start, duration = duration,
            }
            part.Color = color
            return
        end
    end
end

function Feedback:emit(event, origin, now)
    if not supported[event.kind] or not event.x or not event.z or self.seen[event.id] then return end
    self.seen[event.id] = true
    table.insert(self.seenOrder, event.id)
    if #self.seenOrder > 128 then self.seen[table.remove(self.seenOrder, 1)] = nil end

    local kind = event.kind
    local center = origin + Vector3.new(event.x, 3.2, event.z)
    local camera = workspace.CurrentCamera
    if not camera then return end
    local plane = CFrame.new(center) * camera.CFrame.Rotation
    local duration = self.config.Feedback.SparkClear
    if kind == "Parry" then
        -- The cross survives reduced effects. The full variant adds a broken gold ring.
        for _, angle in ipairs({math.pi / 4, -math.pi / 4}) do
            self:stroke(plane, angle, 0, 0, 1.12, 0.13, false, CREAM, now, 0.075)
        end
        if not self.low then
            for i = 0, 7 do
                self:stroke(plane, i * math.pi / 4, 0.22, 0.60, 0.36, 0.09, true,
                    GOLD, now + 0.025, duration - 0.025)
            end
        end
    else
        local count = self.low and 2 or (kind == "Counter" and 6 or 4)
        local color = kind == "Evade" and INK or (kind == "Counter" and GOLD or CREAM)
        local distance = kind == "Block" and 0.52 or 1.15
        for i = 1, count do
            local angle = i * 2 * math.pi / count + event.id * 0.33
            self:stroke(plane, angle, 0.12, distance, 0.44, 0.10, false, color, now, duration)
        end
    end
    local strong = kind == "Parry" or kind == "Counter" or (kind == "Hit" and event.grade == "Perfect")
    if not self.low and kind ~= "Evade" then
        self.impulse = strong and 0.12 or 0.055
        if strong then self.freezeUntil = now + self.config.Feedback.HitStop end
    end
    local sound = self.sounds[kind]
    if sound then sound:Stop(); sound:Play() end
end

function Feedback:step(now, dt)
    self.impulse *= math.exp(-22 * dt)
    for part, effect in pairs(self.active) do
        local t = (now - effect.start) / effect.duration
        if t >= 1 then
            part.Transparency = 1
            self.active[part] = nil
        elseif t >= 0 then
            local progress = 1 - (1 - t) ^ 2
            part.CFrame = effect.axis * CFrame.new(effect.radius + progress * effect.travel, 0, 0) * effect.rotation
            part.Size = Vector3.new(effect.length * (1 - 0.45 * t), effect.width * (1 - 0.65 * t), 0.055)
            part.Transparency = math.clamp((t - 0.35) / 0.65, 0, 1)
        end
    end
end

function Feedback:destroy()
    self:clear()
    for _, part in ipairs(self.pool) do part:Destroy() end
    for _, sound in pairs(self.sounds) do sound:Destroy() end
end

return Feedback
