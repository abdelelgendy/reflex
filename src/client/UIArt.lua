-- Panels and controls are native shapes. One shared alpha atlas supplies the glyphs.
local AssetService = game:GetService("AssetService")
local Art = {}
local atlas
local attempted = false

local function decode(data)
    local length = data.width * data.height
    assert(length > 0 and length <= 1024 * 1024 and #data.palette % 8 == 0)
    assert(#data.palette <= 256 * 8 and #data.pixels % 4 == 0)
    local colors = {}
    for i = 1, #data.palette, 8 do
        local r = tonumber(data.palette:sub(i, i + 1), 16)
        local g = tonumber(data.palette:sub(i + 2, i + 3), 16)
        local b = tonumber(data.palette:sub(i + 4, i + 5), 16)
        local a = tonumber(data.palette:sub(i + 6, i + 7), 16)
        -- buffer.writeu32 uses little-endian byte order.
        colors[(i - 1) / 8] = r + g * 256 + b * 65536 + a * 16777216
    end
    local pixels = buffer.create(length * 4)
    local cursor = 0
    for i = 1, #data.pixels, 4 do
        local count = tonumber(data.pixels:sub(i, i + 1), 16)
        local index = tonumber(data.pixels:sub(i + 2, i + 3), 16)
        local rgba = colors[index]
        assert(count and count > 0 and rgba and cursor + count <= length)
        if rgba ~= 0 then
            for j = cursor, cursor + count - 1 do
                buffer.writeu32(pixels, j * 4, rgba)
            end
        end
        cursor += count
    end
    assert(cursor == length)
    return pixels
end

local function getAtlas()
    if attempted then return atlas and not atlas.disabled and atlas or nil end
    attempted = true
    local image
    local ok, assets = pcall(function()
        local module = script.Parent:FindFirstChild("UIAtlasData") or script.Parent:WaitForChild("UIAtlasData", 2)
        if not module then return nil end
        local data = require(module)
        local size = Vector2.new(data.width, data.height)
        image = AssetService:CreateEditableImage({Size = size})
        if not image then return nil end
        image:WritePixelsBuffer(Vector2.zero, size, decode(data))
        return {image = image, content = Content.fromObject(image), rects = data.rects}
    end)
    if ok then
        atlas = assets
    elseif image then
        image:Destroy()
    end
    return atlas
end

local night = Color3.fromRGB(23, 25, 30)
local charcoal = Color3.fromRGB(32, 35, 42)
local slate = Color3.fromRGB(105, 113, 124)
local ivory = Color3.fromRGB(255, 248, 237)
local vermilion = Color3.fromRGB(172, 61, 50)

local function inert(object)
    object.BackgroundTransparency = 1
    object.BorderSizePixel = 0
    object.Active = false
    object.Interactable = false
    object.Selectable = false
end

local function round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius
    corner.Parent = object
end

local function outline(object, color, thickness, transparency)
    local edge = Instance.new("UIStroke")
    edge.Color = color
    edge.Thickness = thickness
    edge.Transparency = transparency or 0
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    edge.Parent = object
end

local function mark(root, name, x, y, width, height, angle, color)
    local child = Instance.new("Frame")
    inert(child)
    child.Name = name
    child.AnchorPoint = Vector2.new(0.5, 0.5)
    child.Position = UDim2.fromScale(x, y)
    child.Size = UDim2.fromScale(width, height)
    child.BackgroundColor3 = color or ivory
    child.BackgroundTransparency = 0
    child.ZIndex = root.ZIndex
    child.Rotation = angle or 0
    child.Parent = root
    return child
end

local function circle(root, name, x, y, diameter, color)
    local body = mark(root, name, x, y, diameter, diameter, 0, color)
    round(body, UDim.new(0.5, 0))
    return body
end

local function ring(root, key)
    if key == "stickCap" then
        circle(root, "Thumb", 0.5, 0.5, 0.78, ivory)
        return
    end
    local stick = key == "stickBase"
    local primary = key == "primaryRing"
    local disc = circle(root, "TouchZone", 0.5, 0.5, 0.96, charcoal)
    disc.BackgroundTransparency = stick and 0.49 or 0.14
    outline(disc, primary and ivory or slate, primary and 1.6 or 1.25, primary and 0.20 or 0.08)
    if stick then
        for i = 0, 3 do
            local angle = i * math.pi / 2
            local tick = mark(root, "Direction", 0.5 + 0.39 * math.sin(angle),
                0.5 - 0.39 * math.cos(angle), 0.018, 0.061, i * 90, ivory)
            tick.BackgroundTransparency = 0.40
        end
    end
end

local panelColors = {
    playerBar = charcoal, rivalBar = charcoal, clock = night, tip = charcoal,
    result = night, primary = vermilion, secondary = charcoal, gauge = night,
}
local function panel(root, key)
    local fill = mark(root, "Surface", 0.5, 0.5, 1, 1, 0, panelColors[key])
    round(fill, UDim.new(0, key == "result" and 10 or 6))
    if key == "tip" then
        fill.BackgroundTransparency = 0.15
    elseif key == "playerBar" or key == "rivalBar" then
        fill.BackgroundTransparency = 0.08
    end
    if key ~= "primary" then
        outline(fill, slate, 1, key == "result" and 0.16 or 0.46)
    end
end

-- The same silhouettes are available in native GUI geometry when EditableImage
-- allocation fails. Shapes contain no text; the control supplies its own label.
local glyphs = {}
local function blade(root, x, y, angle)
    local axis = mark(root, "Axis", x, y, 0.28, 0.88, angle)
    axis.BackgroundTransparency = 1
    mark(axis, "Blade", 0.5, 0.36, 0.30, 0.65)
    mark(axis, "Guard", 0.5, 0.70, 0.83, 0.09)
    mark(axis, "Grip", 0.5, 0.83, 0.30, 0.19)
end
function glyphs.attack(root)
    blade(root, 0.5, 0.5, 42)
end
function glyphs.counter(root)
    blade(root, 0.46, 0.53, -42)
    blade(root, 0.54, 0.53, 42)
end
function glyphs.parry(root)
    mark(root, "ShieldTop", 0.5, 0.37, 0.63, 0.33)
    mark(root, "ShieldPoint", 0.5, 0.52, 0.44, 0.44, 45)
end
function glyphs.dodge(root)
    for _, x in ipairs({0.32, 0.63}) do
        mark(root, "ChevronTop", x, 0.36, 0.12, 0.43, -42)
        mark(root, "ChevronBottom", x, 0.64, 0.12, 0.43, 42)
    end
end
function glyphs.playerCrest(root)
    mark(root, "LeftWing", 0.34, 0.45, 0.095, 0.54, -45)
    mark(root, "RightWing", 0.66, 0.45, 0.095, 0.54, 45)
    mark(root, "Stem", 0.50, 0.65, 0.10, 0.20)
end
function glyphs.rivalCrest(root)
    for i = 0, 2 do
        mark(root, "Claw", 0.28 + i * 0.21, 0.49, 0.10, 0.51 - 0.06 * i, 23)
    end
end
function glyphs.win(root)
    mark(root, "LeftArm", 0.30, 0.55, 0.12, 0.34, -42)
    mark(root, "RightArm", 0.60, 0.47, 0.12, 0.64, 42)
end
function glyphs.loss(root)
    mark(root, "Cross", 0.50, 0.49, 0.10, 0.68, 45)
    mark(root, "Cross", 0.50, 0.49, 0.10, 0.68, -45)
end
function glyphs.rematch(root)
    local path = circle(root, "Loop", 0.50, 0.52, 0.59, ivory)
    path.BackgroundTransparency = 1
    outline(path, ivory, 2)
    mark(root, "Arrowhead", 0.74, 0.34, 0.17, 0.17, 45)
end
function glyphs.queue(root)
    for i, x in ipairs({0.30, 0.68}) do
        local y = i == 1 and 0.30 or 0.38
        circle(root, "Head", x, y, 0.24, ivory)
        local shoulders = mark(root, "Shoulders", x, y + 0.31, 0.40, 0.24)
        round(shoulders, UDim.new(0.35, 0))
    end
end
function glyphs.practice(root)
    mark(root, "Crossbeam", 0.5, 0.23, 0.78, 0.10)
    mark(root, "Lintel", 0.5, 0.37, 0.63, 0.075)
    mark(root, "Post", 0.29, 0.56, 0.085, 0.59)
    mark(root, "Post", 0.71, 0.56, 0.085, 0.59)
end
function glyphs.fx(root)
    for i, x in ipairs({0.27, 0.50, 0.73}) do
        mark(root, "Track", x, 0.49, 0.055, 0.64)
        circle(root, "Setting", x, i == 2 and 0.61 or 0.36, 0.18, ivory)
    end
end

local function atlasGlyph(key)
    local assets = getAtlas()
    local rect = assets and assets.rects[key]
    if not rect then return nil end
    local image = Instance.new("ImageLabel")
    inert(image)
    image.ScaleType = Enum.ScaleType.Fit
    image.ImageRectOffset = Vector2.new(rect[1], rect[2])
    image.ImageRectSize = Vector2.new(rect[3], rect[4])
    if pcall(function() image.ImageContent = assets.content end) then
        assets.used = true
        return image
    end
    image:Destroy()
    assets.disabled = true
    if not assets.used then
        assets.image:Destroy()
        atlas = nil
    end
    return nil
end

function Art.place(parent, key, position, size, zIndex)
    local depth = zIndex or (parent:IsA("GuiObject") and parent.ZIndex or 1)
    local glyph = glyphs[key]
    local layer = glyph and atlasGlyph(key)
    if not layer then
        layer = Instance.new("Frame")
        inert(layer)
        layer.ZIndex = depth
        if glyph then
            glyph(layer)
        elseif panelColors[key] then
            panel(layer, key)
        elseif key == "primaryRing" or key == "secondaryRing" or key == "stickBase" or key == "stickCap" then
            ring(layer, key)
        end
    end
    layer.Name = "Art_" .. key
    layer.AnchorPoint = Vector2.zero
    layer.Position = position
    layer.Size = size
    layer.ZIndex = depth
    layer.Parent = parent
    return layer
end

return Art
