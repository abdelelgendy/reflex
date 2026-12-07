local AssetService = game:GetService("AssetService")
local SoundService = game:GetService("SoundService")
local art = require(script.Parent.CombatEffects)

local Feedback = {}
Feedback.__index = Feedback

local UP = Vector3.yAxis
local ZERO = Vector3.zero
local CHEST = UP * 2.8
-- The top of the one-stud arena slab is at y=0.5.
local FEET = UP * 0.89
local contactEvents = {Hit = true, Block = true, Parry = true, Counter = true, Evade = true, Miss = true}

local function createAtlas()
    local image
    local ok, content = pcall(function()
        local size = Vector2.new(art.width, art.height)
        image = AssetService:CreateEditableImage({Size = size})
        if not image then return nil end
        local colors = {}
        for i = 1, #art.palette, 8 do
            local r = tonumber(art.palette:sub(i, i + 1), 16)
            local g = tonumber(art.palette:sub(i + 2, i + 3), 16)
            local b = tonumber(art.palette:sub(i + 4, i + 5), 16)
            local a = tonumber(art.palette:sub(i + 6, i + 7), 16)
            colors[(i - 1) / 8] = r + g * 256 + b * 65536 + a * 16777216
        end
        local pixels = buffer.create(art.width * art.height * 4)
        local cursor = 0
        for i = 1, #art.runs, 4 do
            local count = tonumber(art.runs:sub(i, i + 1), 16)
            local color = colors[tonumber(art.runs:sub(i + 2, i + 3), 16)]
            if color ~= 0 then
                for j = cursor, cursor + count - 1 do buffer.writeu32(pixels, j * 4, color) end
            end
            cursor += count
        end
        assert(cursor == art.width * art.height)
        image:WritePixelsBuffer(Vector2.zero, size, pixels)
        return Content.fromObject(image)
    end)
    if not ok or not content then
        if image then image:Destroy() end
        return nil, nil
    end
    return image, content
end

-- Native equivalents keep the same cues when the device cannot allocate an EditableImage.
-- Each tuple is center x/y, width, height, and rotation in the square sprite.
local golden = Color3.fromRGB(255, 203, 115)
local cream = Color3.fromRGB(255, 240, 211)
local indigo = Color3.fromRGB(159, 139, 187)
local sand = Color3.fromRGB(209, 174, 147)
local native = {
    wedge = {golden, {0.49,0.51,0.68,0.08,-8}, {0.42,0.44,0.42,0.095,25}, {0.39,0.61,0.37,0.07,-30}},
    flash = {cream, {0.5,0.5,0.80,0.09,-44}, {0.5,0.5,0.76,0.08,44}, {0.5,0.5,0.52,0.055,-8}},
    ticks = {cream, {0.30,0.54,0.085,0.21,-45}, {0.50,0.41,0.085,0.25,0}, {0.70,0.54,0.085,0.21,45}},
    arrow = {golden, {0.46,0.5,0.68,0.07,-4}, {0.67,0.45,0.27,0.07,27}, {0.67,0.56,0.27,0.07,-27}},
    lines = {cream, {0.47,0.48,0.64,0.045,-18}, {0.56,0.59,0.44,0.036,-18}},
    swipe = {indigo, {0.37,0.54,0.41,0.08,-30}, {0.62,0.45,0.30,0.08,-4}, {0.72,0.49,0.15,0.08,35}},
    dust = {sand, {0.30,0.55,0.22,0.15,-24}, {0.52,0.45,0.32,0.25,-22}, {0.72,0.56,0.22,0.14,20}},
    chips = {sand, {0.25,0.63,0.12,0.075,30}, {0.52,0.41,0.16,0.12,-25}, {0.76,0.63,0.11,0.065,-30}},
    ring = {golden},
}
for i = 0, 11 do
    local angle = (i + 0.5) * math.pi / 6
    table.insert(native.ring, {0.5 + 0.35 * math.cos(angle), 0.5 + 0.35 * math.sin(angle),
        i % 3 == 0 and 0.09 or 0.15, 0.05, math.deg(angle) + 90})
end

local function buildNative(frame, key)
    local pieces, shape = {}, native[key]
    for i = 2, #shape do
        local p = shape[i]
        local mark = Instance.new("Frame")
        mark.Name = key
        mark.AnchorPoint = Vector2.new(0.5, 0.5)
        mark.Position = UDim2.fromScale(p[1], p[2])
        mark.Size = UDim2.fromScale(p[3], p[4])
        mark.Rotation = p[5]
        mark.BorderSizePixel = 0
        mark.BackgroundColor3 = shape[1]
        mark.Parent = frame
        pieces[#pieces + 1] = mark
    end
    return pieces
end

local function makeSlot(parent, content)
    local part = Instance.new("Part")
    part.Name = "WorldEffectAnchor"
    part.Size = Vector3.one * 0.1
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Transparency = 1
    part.Parent = parent

    local gui = Instance.new("BillboardGui")
    gui.Name = "Effect"
    gui.Adornee = part
    gui.LightInfluence = 0
    gui.AlwaysOnTop = false
    gui.Enabled = false
    gui.ClipsDescendants = false
    gui.Parent = part

    local sprite
    if content then
        local image = Instance.new("ImageLabel")
        if pcall(function() image.ImageContent = content end) then
            image.ImageRectSize = Vector2.new(art.tile, art.tile)
            sprite = image
        else
            image:Destroy()
        end
    end
    local layer = sprite or Instance.new("Frame")
    layer.Size = UDim2.fromScale(1, 1)
    layer.AnchorPoint = Vector2.new(0.5, 0.5)
    layer.Position = UDim2.fromScale(0.5, 0.5)
    layer.BackgroundTransparency = 1
    layer.BorderSizePixel = 0
    layer.Parent = gui
    return {part = part, gui = gui, layer = layer, image = sprite, shapes = {}}
end

function Feedback.new(config, parent)
    local atlas, content = createAtlas()
    local self = setmetatable({
        config = config, atlas = atlas, pool = {}, active = {}, sounds = {}, seen = {}, seenOrder = {},
        low = false, freezeUntil = 0, impulse = 0,
    }, Feedback)
    for i = 1, 32 do self.pool[i] = makeSlot(parent, content) end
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
    for slot in pairs(self.active) do slot.gui.Enabled = false end
    table.clear(self.active)
    table.clear(self.seen)
    table.clear(self.seenOrder)
    self.freezeUntil, self.impulse = 0, 0
    for _, sound in pairs(self.sounds) do sound:Stop() end
end

-- Travel is in world studs. An optional direction keeps the drawn edge aimed along
-- the world-space action as the duel camera orbits. The image itself stays legible.
function Feedback:layer(key, position, travel, aim, size, endSize, start, duration, settings)
    local opts = settings or {}
    if self.low and opts.optional then return end
    for _, slot in ipairs(self.pool) do
        if self.active[slot] then continue end
        slot.gui.Enabled = false
        slot.gui.Name = key
        if slot.image then
            local rect = art.tiles[key]
            slot.image.ImageRectOffset = Vector2.new(rect[1], rect[2])
        else
            if slot.visibleShape then
                for _, piece in ipairs(slot.visibleShape) do piece.Visible = false end
            end
            if not slot.shapes[key] then slot.shapes[key] = buildNative(slot.layer, key) end
            slot.visibleShape = slot.shapes[key]
            for _, piece in ipairs(slot.visibleShape) do piece.Visible = true end
        end
        self.active[slot] = {
            position = position, travel = travel, aim = aim, size = size, endSize = endSize,
            start = start, duration = duration, rotate = opts.rotate or 0, spin = opts.spin or 0,
            arc = opts.arc or 0, opacity = opts.opacity or 1, optional = opts.optional,
        }
        return
    end
end

local function findFighter(fighters, id)
    for _, fighter in ipairs(fighters or {}) do
        if fighter.id == id then return fighter end
    end
    return nil
end

local function ground(fighter, origin)
    return fighter and origin + Vector3.new(fighter.x, 0, fighter.z)
end

local function unit(vector, fallback)
    if vector and vector.Magnitude > 0.001 then return vector.Unit end
    return fallback
end

function Feedback:dust(foot, direction, start, size, optional)
    self:layer("dust", foot + FEET, direction * (size * 0.34) + UP * 0.18, nil,
        size * 0.52, size, start, self.config.Feedback.DustClear,
        {optional = optional, opacity = 0.77, spin = 5, arc = 0.10})
end

function Feedback:contact(kind, event, from, to, marked, start)
    local direction = unit(from and to and to - from, Vector3.zAxis)
    local spark = self.config.Feedback.SparkClear
    -- Use the confirmed contact point for impacts. A whiff stops at blade reach,
    -- including when an evading opponent has already moved in the latest snapshot.
    if kind == "Miss" or kind == "Evade" then
        if from then
            local blade = from + CHEST + direction * 1.5
            self:layer("swipe", blade, direction * 0.72 + UP * 0.10, direction,
                1.30, 2.05, start, 0.13, {opacity = 0.74, spin = 13})
        end
        return
    end
    if not marked then return end
    local center = marked + CHEST
    local foot = to or marked
    if kind == "Parry" then
        self:layer("flash", center, ZERO, nil, 1.09, 2.03, start, 0.13, {spin = 7})
        self:layer("ring", center, ZERO, nil, 0.76, 2.75, start + 0.024,
            spark - 0.024, {optional = true, spin = 24})
    elseif kind == "Block" then
        local glance = (direction + UP * 1.4).Unit
        self:layer("lines", center, glance * 0.82, glance, 1.18, 0.72, start, 0.13)
        self:layer("chips", center, glance * 0.66, nil, 0.64, 1.05, start + 0.014,
            spark - 0.014, {optional = true, arc = 0.25, spin = 25})
    elseif kind == "Counter" then
        self:layer("arrow", center - direction * 0.92, direction * 2.24,
            direction, 1.96, 2.81, start, spark)
        self:layer("ticks", center, UP * 0.32, nil, 0.85, 1.57, start + 0.018,
            spark - 0.018, {optional = true})
        self:dust(foot, direction, start, 1.62, true)
    else
        local perfect = event.grade == "Perfect"
        self:layer("wedge", center - direction * 0.25, direction * (perfect and 1.09 or 0.72),
            direction, perfect and 1.76 or 1.32, perfect and 2.62 or 1.87, start, spark)
        if perfect then
            self:layer("ticks", center + UP * 0.17, UP * 0.53, nil, 1.02, 1.78, start + 0.02,
                spark - 0.02, {optional = true})
        end
        self:dust(foot, direction, start, perfect and 1.61 or 1.22, true)
    end
end

function Feedback:emit(event, origin, now, fighters)
    local kind = event.kind
    if not contactEvents[kind] and kind ~= "Dodge" and kind ~= "Result" then return end
    if kind == "Result" and event.reason ~= "Knockout" then return end
    if not event.id or self.seen[event.id] then return end
    self.seen[event.id] = true
    table.insert(self.seenOrder, event.id)
    if #self.seenOrder > 128 then self.seen[table.remove(self.seenOrder, 1)] = nil end

    -- Allow one snapshot of delivery jitter before advancing into the animation.
    -- Old replayed packets never create new hitstop or replay a finished effect.
    local age = math.max(0, now - (event.at or now) - 0.08)
    if age >= self.config.Feedback.DustClear then return end
    local start = now - age
    local from = ground(findFighter(fighters, event.actor), origin)
    local to = ground(findFighter(fighters, event.target), origin)
    local marked = event.x and event.z and origin + Vector3.new(event.x, 0, event.z)
    if kind == "Dodge" then
        local takeoff = marked or from
        if not takeoff then return end
        local direction = unit(event.dx and event.dz and Vector3.new(event.dx, 0, event.dz), Vector3.zAxis)
        self:layer("swipe", takeoff + UP * 1.35, direction * 1.43, direction, 1.75, 2.56,
            start, self.config.Feedback.SparkClear, {opacity = 0.82, spin = -8})
        self:layer("lines", takeoff + UP * 1.09 - direction * 0.51, direction * 0.76,
            direction, 1.51, 0.88, start + 0.024, 0.13, {opacity = 0.74, optional = true})
        self:dust(takeoff, -direction, start, 1.53, true)
    elseif kind == "Result" then
        for _, fighter in ipairs(fighters or {}) do
            if fighter.hp <= 0 then
                local foot = ground(fighter, origin)
                self:dust(foot, ZERO, start, self.low and 1.38 or 2.65, false)
                self:layer("chips", foot + FEET, UP * 0.08, nil, 0.72, 1.90,
                    start, 0.30, {optional = true, arc = 0.26, spin = -9})
            end
        end
    else
        self:contact(kind, event, from, to, marked, start)
    end
    if age >= self.config.Feedback.SparkClear then return end
    local impact = kind == "Hit" or kind == "Block" or kind == "Parry" or kind == "Counter"
    if not self.low and impact then
        local strong = kind == "Parry" or kind == "Counter" or (kind == "Hit" and event.grade == "Perfect")
        self.impulse = math.max(self.impulse, (strong and 0.12 or 0.047) * math.exp(-22 * age))
        if strong then self.freezeUntil = math.max(self.freezeUntil, start + self.config.Feedback.HitStop) end
    end
    local sound = self.sounds[kind]
    if sound then
        sound:Stop()
        sound:Play()
    end
end

function Feedback:step(now, dt)
    self.impulse *= math.exp(-22 * dt)
    local camera = workspace.CurrentCamera
    for slot, effect in pairs(self.active) do
        local t = (now - effect.start) / effect.duration
        if t >= 1 or (self.low and effect.optional) then
            slot.gui.Enabled = false
            self.active[slot] = nil
        elseif t >= 0 then
            local progress = 1 - (1 - t) ^ 2
            local position = effect.position + effect.travel * progress + UP * (effect.arc * 4 * t * (1 - t))
            local size = effect.size + (effect.endSize - effect.size) * progress
            local angle = effect.rotate + effect.spin * t
            if camera and effect.aim then
                local view = camera.CFrame:VectorToObjectSpace(effect.aim)
                if view.X * view.X + view.Y * view.Y > 0.0025 then
                    angle += math.deg(math.atan2(-view.Y, view.X))
                end
            end
            local fade = math.clamp((t - 0.34) / 0.66, 0, 1)
            local transparency = 1 - effect.opacity * (1 - fade * fade)
            slot.part.Position = position
            slot.gui.Size = UDim2.fromScale(size, size)
            slot.layer.Rotation = angle
            if slot.image then
                slot.image.ImageTransparency = transparency
            else
                for _, piece in ipairs(slot.visibleShape) do piece.BackgroundTransparency = transparency end
            end
            slot.gui.Enabled = true
        end
    end
end

function Feedback:destroy()
    self:clear()
    for _, slot in ipairs(self.pool) do slot.part:Destroy() end
    if self.atlas then self.atlas:Destroy() end
    for _, sound in pairs(self.sounds) do sound:Destroy() end
end

return Feedback
