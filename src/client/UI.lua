local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local Art = require(script.Parent.UIArt)

local UI = {}
UI.__index = UI

local ink = Color3.fromRGB(23, 25, 30)
local edge = Color3.fromRGB(105, 113, 124)
local cream = Color3.fromRGB(255, 248, 237)
local jade = Color3.fromRGB(156, 207, 181)
local vermilion = Color3.fromRGB(192, 80, 66)
local dim = Color3.fromRGB(183, 185, 185)
local full = UDim2.fromScale(1, 1)
local zero = UDim2.fromOffset(0, 0)
local centered = Vector2.new(0.5, 0.5)

local function create(class, name, parent, properties)
    local object = Instance.new(class)
    object.Name = name
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function frame(name, parent, position, size, z)
    return create("Frame", name, parent, {
        Position = position, Size = size, BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = false, ZIndex = z or 1,
    })
end

local function surface(object, fill, radius, edge)
    object.BackgroundColor3 = fill
    object.BackgroundTransparency = 0
    create("UICorner", "Corner", object, {CornerRadius = UDim.new(0, radius)})
    if edge then
        create("UIStroke", "Edge", object, {
            Color = edge, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end
end

local function label(parent, name, content, size, position, bounds, color, alignment)
    return create("TextLabel", name, parent, {
        Text = content, Font = Enum.Font.GothamBold, TextSize = size, TextColor3 = color or cream,
        Position = position, Size = bounds, TextXAlignment = alignment or Enum.TextXAlignment.Center,
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 6,
    })
end

local function fit(labelObject, minimum, maximum)
    labelObject.TextScaled = true
    create("UITextSizeConstraint", "TypeLimits", labelObject, {MinTextSize = minimum, MaxTextSize = maximum})
end

local function art(parent, key, position, bounds, z)
    local piece = Art.place(parent, key, position, bounds, z or 2)
    piece.Active = false
    return piece
end

-- The actual TextButton owns the input and its public Text property. Artwork and
-- the styled label are noninteractive children; input code can change Text directly.
local function button(parent, name, content, position, bounds)
    local object = create("TextButton", name, parent, {
        Text = content, TextTransparency = 1, Position = position, Size = bounds,
        BackgroundTransparency = 1, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4,
    })
    create("UIScale", "PressScale", object, {Scale = 1})
    return object
end

local function copyButtonText(buttonObject, display)
    display.Text = buttonObject.Text
    buttonObject:GetPropertyChangedSignal("Text"):Connect(function()
        display.Text = buttonObject.Text
    end)
end

local function menuButton(parent, name, content, key, position, width, height, prominent)
    local object = button(parent, name, content, position, UDim2.fromOffset(width, height))
    art(object, prominent and "primary" or "secondary", zero, full)
    local iconSize = prominent and 31 or 26
    local labelStart = iconSize + 21
    local available = width - labelStart - 19
    art(object, key, UDim2.new(0, 15, 0.5, -iconSize / 2), UDim2.fromOffset(iconSize, iconSize), 4)
    local display = label(object, "Action", "", 18, UDim2.fromOffset(labelStart, 4),
        UDim2.new(0, available, 1, -8), cream)
    display.Font = prominent and Enum.Font.GothamBold or Enum.Font.GothamMedium
    local maxSize = prominent and 19 or 17
    local function updateText()
        local measured = TextService:GetTextSize(object.Text, maxSize, display.Font, Vector2.new(10000, height))
        display.TextSize = math.clamp(math.floor(maxSize * available / math.max(measured.X, 1)), 12, maxSize)
        display.Text = object.Text
    end
    updateText()
    object:GetPropertyChangedSignal("Text"):Connect(updateText)
    return object
end

local function healthPanel(parent, isPlayer, maximum)
    local w, h = 366, 65
    local frameX = isPlayer and -460 or 94
    local panel = frame(isPlayer and "PlayerHealth" or "RivalHealth", parent,
        UDim2.new(0.5, frameX, 0, 18), UDim2.fromOffset(w, h))
    art(panel, isPlayer and "playerBar" or "rivalBar", zero, full)
    art(panel, isPlayer and "playerCrest" or "rivalCrest",
        UDim2.fromOffset(isPlayer and 8 or w - 59, 7), UDim2.fromOffset(50, 50), 4)

    local left = isPlayer and 67 or 16
    local width = w - 83
    local alignment = isPlayer and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
    local hpWidth = 76
    local name = label(panel, "Fighter", isPlayer and "You" or "Rival", 19,
        UDim2.fromOffset(left + (isPlayer and 0 or hpWidth), 8),
        UDim2.fromOffset(width - hpWidth, 25), cream, alignment)
    name.TextTruncate = Enum.TextTruncate.AtEnd
    local hp = label(panel, "Health", maximum .. " HP", 17,
        UDim2.fromOffset(left + (isPlayer and width - hpWidth or 0), 9),
        UDim2.fromOffset(hpWidth, 23), cream,
        isPlayer and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left)
    local track = frame("HealthTrack", panel, UDim2.fromOffset(left, 38), UDim2.fromOffset(width, 13), 5)
    surface(track, ink, 3)
    track.ClipsDescendants = true
    local anchor = isPlayer and 0 or 1
    local function bar(name, color)
        local fill = frame(name, track, UDim2.fromScale(anchor, 0), full, name == "Current" and 3 or 2)
        fill.AnchorPoint = Vector2.new(anchor, 0)
        fill.BackgroundTransparency = 0
        fill.BackgroundColor3 = color
        return fill
    end
    return {name = name, label = hp, trail = bar("Previous", dim),
        fill = bar("Current", isPlayer and jade or vermilion), hp = maximum}
end

local function actionButton(parent, name, key, position, diameter, primary)
    local object = button(parent, name, name, position, UDim2.fromOffset(diameter, diameter))
    object.AnchorPoint = centered
    art(object, primary and "primaryRing" or "secondaryRing", zero, full)
    local iconSize = primary and 62 or 47
    local iconPos = UDim2.new(0.5, -iconSize / 2, 0, primary and 18 or 12)
    local iconBounds = UDim2.fromOffset(iconSize, iconSize)
    local glyph = art(object, key, iconPos, iconBounds, 4)
    local counterGlyph
    if primary then
        counterGlyph = art(object, "counter", iconPos, iconBounds, 4)
        counterGlyph.Visible = false
    end
    local title = label(object, "Action", "", primary and 24 or 19, UDim2.new(0.07, 0, 0.47, 0),
        UDim2.new(0.86, 0, 0.24, 0), cream)
    copyButtonText(object, title)
    local hint = label(object, "Input", "", primary and 14 or 13, UDim2.new(0.1, 0, 0.675, 0),
        UDim2.new(0.8, 0, 0.15, 0), dim)
    hint.Font = Enum.Font.GothamMedium
    local progress
    if not primary then
        progress = frame("Cooldown", object, UDim2.fromScale(0.32, 0.835), UDim2.fromScale(0.36, 0.028), 5)
        surface(progress, ink, 2)
        progress.Visible = false
        local fill = frame("Progress", progress, zero, full, 2)
        surface(fill, cream, 2)
    end
    return object, {glyph = glyph, counter = counterGlyph, title = title, hint = hint, progress = progress}
end

local function makeMeter(parent, config)
    local meter = create("CanvasGroup", "TimingGauge", parent, {
        Position = UDim2.new(0.5, -180, 1, -102), Size = UDim2.fromOffset(360, 74),
        BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1, Active = false, ZIndex = 4,
    })
    art(meter, "gauge", zero, full)
    local caption = label(meter, "ReleaseHint", "Release in red", 17,
        UDim2.fromOffset(16, 8), UDim2.new(1, -32, 0, 25))
    fit(caption, 12, 17)
    local track = frame("Bands", meter, UDim2.fromOffset(24, 42), UDim2.new(1, -48, 0, 14), 5)
    surface(track, edge, 3)
    local function band(name, from, to, color)
        local region = frame(name, track, UDim2.fromScale(from / config.PrepareLimit, 0),
            UDim2.fromScale((to - from) / config.PrepareLimit, 1), 2)
        region.BackgroundColor3 = color
        region.BackgroundTransparency = 0
    end
    band("Good", config.GoodMin, config.GoodMax, dim)
    band("Perfect", config.PerfectMin, config.PerfectMax, vermilion)
    local marker = frame("ReleasePointer", track, UDim2.fromScale(0, 0.5), UDim2.fromOffset(5, 24), 5)
    marker.AnchorPoint = centered
    surface(marker, cream, 2, ink)
    meter.Visible = false
    return meter, caption, marker
end

function UI.new(playerGui, config)
    local self = setmetatable({}, UI)
    self.config = config
    self.gui = create("ScreenGui", "ReflexRivalsHUD", playerGui, {
        ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
    })
    local backdrop = create("ScreenGui", "ReflexRivalsBackdrop", playerGui, {
        ResetOnSpawn = false, DisplayOrder = self.gui.DisplayOrder - 1,
        ScreenInsets = Enum.ScreenInsets.None, ClipToDeviceSafeArea = false,
    })
    self.shade = frame("Shade", backdrop, zero, full)
    self.shade.BackgroundColor3 = ink
    self.shade.Visible = false
    local holder = frame("Viewport", self.gui, zero, full)
    self.canvas = frame("SafeCanvas", holder, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1280, 720))
    self.canvas.AnchorPoint = centered
    self.scale = create("UIScale", "ViewportScale", self.canvas, {Scale = 1})
    self.combat = frame("Duel", self.canvas, zero, full)
    self.health = {healthPanel(self.combat, true, config.Health), healthPanel(self.combat, false, config.Health)}
    local clock = frame("MatchClock", self.combat, UDim2.new(0.5, -77, 0, 13), UDim2.fromOffset(154, 80))
    art(clock, "clock", zero, full)
    self.mode = label(clock, "Mode", "Practice", 15, UDim2.fromOffset(8, 9), UDim2.new(1, -16, 0, 21), dim)
    self.timer = label(clock, "Time", "0:03", 32, UDim2.fromOffset(7, 29), UDim2.new(1, -14, 0, 39))

    self.queuePos = UDim2.fromOffset(24, 101)
    self.practicePos = UDim2.fromOffset(24, 164)
    self.queue = menuButton(self.combat, "Queue", "Duel queue", "queue", self.queuePos, 178, 54)
    self.practice = menuButton(self.combat, "Practice", "Practice", "practice", self.practicePos, 178, 54)
    self.lowFX = menuButton(self.combat, "Effects", "Full FX", "fx", UDim2.new(1, -192, 0, 101), 168, 54)

    self.stick = button(self.combat, "Move", "", UDim2.new(0, 117, 1, -127), UDim2.fromOffset(166, 166))
    self.stick.AnchorPoint = centered
    self.stickFace = art(self.stick, "stickBase", zero, full)
    self.knob = frame("Thumb", self.stick, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(63, 63), 4)
    self.knob.AnchorPoint = centered
    art(self.knob, "stickCap", zero, full)
    self.moveHint = label(self.combat, "MoveInput", "Move · WASD", 15, UDim2.new(0, 38, 1, -57), UDim2.fromOffset(126, 31))
    surface(self.moveHint, ink, 7)
    self.moveHint.BackgroundTransparency = 0.18

    self.attack, self.attackFace = actionButton(self.combat, "Attack", "attack", UDim2.new(1, -110, 1, -135), 162, true)
    self.parry, self.parryFace = actionButton(self.combat, "Parry", "parry", UDim2.new(1, -251, 1, -191), 118, false)
    self.dodge, self.dodgeFace = actionButton(self.combat, "Dodge", "dodge", UDim2.new(1, -269, 1, -65), 110, false)
    self.counterTrack = frame("CounterWindow", self.attack, UDim2.fromScale(0.30, 0.84), UDim2.fromScale(0.40, 0.035), 5)
    surface(self.counterTrack, ink, 2)
    self.counterTrack.ClipsDescendants = true
    self.counterFill = frame("TimeLeft", self.counterTrack, zero, full, 2)
    surface(self.counterFill, vermilion, 2)
    self.counterTrack.Visible = false

    self.tipPanel = frame("HintPanel", self.combat, UDim2.new(0.5, -190, 1, -88), UDim2.fromOffset(380, 56), 3)
    art(self.tipPanel, "tip", zero, full)
    self.tip = label(self.tipPanel, "Instruction", "Approach your rival.", 19, UDim2.fromOffset(21, 5), UDim2.new(1, -42, 1, -10))
    self.tip.Font = Enum.Font.GothamMedium
    self.tip.TextWrapped = true
    fit(self.tip, 15, 19)
    self.meter, self.meterLabel, self.marker = makeMeter(self.combat, config)
    self.callout = label(self.combat, "Outcome", "", 28, UDim2.new(0.5, -180, 0, 103), UDim2.fromOffset(360, 45), cream)
    self.callout.TextStrokeColor3 = ink
    self.callout.TextStrokeTransparency = 1
    self.callout.TextTransparency = 1
    self.calloutScale = create("UIScale", "Pop", self.callout, {Scale = 1})

    self.result = frame("Results", self.canvas, zero, full, 10)
    self.result.Visible = false
    self.result.Active = true
    local panel = frame("Verdict", self.result, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(482, 344), 2)
    panel.AnchorPoint = centered
    art(panel, "result", zero, full)
    self.resultPanel = panel
    self.resultPanelScale = create("UIScale", "Entrance", panel, {Scale = 1})
    local crest = frame("OutcomeCrest", panel, UDim2.new(0.5, 0, 0, 39), UDim2.fromOffset(38, 38), 4)
    crest.AnchorPoint = centered
    self.crestScale = create("UIScale", "Settle", crest, {Scale = 1})
    self.winCrest = art(crest, "win", zero, full, 4)
    self.lossCrest = art(crest, "loss", zero, full, 4)
    self.drawCrest = art(crest, "rematch", zero, full, 4)
    self.resultTitle = label(panel, "VerdictTitle", "Victory", 34, UDim2.fromOffset(34, 67), UDim2.new(1, -68, 0, 43))
    self.resultTitle.Font = Enum.Font.GothamBold
    self.resultReason = label(panel, "FinishReason", "", 17, UDim2.fromOffset(30, 112), UDim2.new(1, -60, 0, 25), dim)
    self.resultReason.Font = Enum.Font.GothamMedium
    local function scoreColumn(x, prefix, fighterName)
        local name = label(panel, prefix .. "Name", fighterName, 15, UDim2.fromOffset(x, 138), UDim2.fromOffset(204, 21), dim)
        name.Font = Enum.Font.GothamMedium
        name.TextTruncate = Enum.TextTruncate.AtEnd
        local hp = label(panel, prefix .. "Health", "100 HP", 20, UDim2.fromOffset(x, 156), UDim2.fromOffset(204, 25))
        return name, hp
    end
    local _, yourHealth = scoreColumn(28, "Your", "You")
    self.scoreLeft = yourHealth
    self.rivalScoreName, self.scoreRight = scoreColumn(250, "Rival", "Rival")
    self.rematch = menuButton(panel, "Rematch", "Rematch", "rematch", UDim2.fromOffset(119, 190), 244, 53, true)
    local divider = frame("ScoreDivider", panel, UDim2.fromOffset(43, 181), UDim2.new(1, -86, 0, 1), 3)
    divider.BackgroundTransparency = 0.57
    divider.BackgroundColor3 = edge
    self.burst = frame("OutcomeParticles", panel, UDim2.new(0.5, 0, 0, 39), UDim2.fromOffset(0, 0), 3)
    self.particles = {}
    for i = 1, 8 do
        local spark = frame("PaperSpark", self.burst, zero, UDim2.fromOffset(4, 7), 3)
        spark.AnchorPoint = centered
        spark.Rotation = 45
        spark.Visible = false
        spark.BackgroundColor3 = i % 3 == 0 and vermilion or cream
        self.particles[i] = spark
    end
    self.meterAmount = 0
    self.meterGoal = false
    self.meterFrom = 0
    self.meterAt = -math.huge
    self.counterAt = -math.huge
    self.pressTweens = {}
    for _, action in ipairs({self.queue, self.practice, self.lowFX, self.rematch}) do
        action.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonA then
                self:press(action)
            end
        end)
        action.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonA then
                self:release(action)
            end
        end)
        action.MouseLeave:Connect(function() self:release(action) end)
    end
    self.lastCallout = -math.huge
    self.touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local draggingStick = false
    local function updateStick()
        local visible = self.touch or draggingStick
        self.stickFace.Visible = visible
        self.knob.Visible = visible
        self.moveHint.Visible = not visible
    end
    local function setInput(input)
        if input == Enum.UserInputType.Touch then
            self.touch = true
        elseif input == Enum.UserInputType.Keyboard or input == Enum.UserInputType.MouseButton1
            or input == Enum.UserInputType.MouseMovement then
            self.touch = false
        end
        updateStick()
    end
    setInput(UserInputService:GetLastInputType())
    local inputConnection = UserInputService.LastInputTypeChanged:Connect(setInput)
    self.stick.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingStick = true
            updateStick()
        end
    end)
    local function releaseStick()
        draggingStick = false
        updateStick()
    end
    local releaseConnection = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then releaseStick() end
    end)
    local focusConnection = UserInputService.WindowFocusReleased:Connect(releaseStick)
    local function resize()
        local viewport = holder.AbsoluteSize
        if viewport.X <= 0 or viewport.Y <= 0 then return end
        local desktopScale = math.min(viewport.X / 1280, viewport.Y / 720)
        local scale = math.min(viewport.X / 960, viewport.Y / 496, math.max(0.84, desktopScale))
        local width = viewport.X / scale
        self.scale.Scale = scale
        self.canvas.Size = UDim2.fromOffset(width, viewport.Y / scale)
        local buttonHeight = math.max(54, math.ceil(44 / scale))
        for _, control in ipairs({self.queue, self.practice, self.lowFX, self.rematch}) do
            control.Size = UDim2.fromOffset(control.Size.X.Offset, buttonHeight)
        end
        local extra = buttonHeight - 54
        self.practicePos = UDim2.fromOffset(24, 164 + extra)
        self.resultRow = 263 + extra
        self.queue.Position = self.result.Visible and UDim2.fromOffset(55, self.resultRow) or self.queuePos
        self.practice.Position = self.result.Visible and UDim2.fromOffset(249, self.resultRow) or self.practicePos
        self.resultPanel.Size = UDim2.fromOffset(482, 344 + extra * 2)
        local promptWidth = math.clamp(width - 660, 250, 380)
        self.tipPanel.Size = UDim2.fromOffset(promptWidth, 56)
        self.tipPanel.Position = UDim2.new(0.5, -promptWidth / 2, 1, -88)
        local meterWidth = math.min(360, promptWidth)
        self.meter.Size = UDim2.fromOffset(meterWidth, 74)
        self.meter.Position = UDim2.new(0.5, -meterWidth / 2, 1, -102)
    end
    self.resultRow = 263
    holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()
    self.gui.Destroying:Connect(function()
        backdrop:Destroy()
        inputConnection:Disconnect()
        releaseConnection:Disconnect()
        focusConnection:Disconnect()
    end)
    return self
end

local function easeOut(amount)
    return 1 - (1 - math.clamp(amount, 0, 1)) ^ 3
end

local function buttonScale(self, object, target, duration)
    if self.pressTweens[object] then self.pressTweens[object]:Cancel() end
    if self.reduced then
        object.PressScale.Scale = 1
    else
        local tween = TweenService:Create(object.PressScale, TweenInfo.new(duration), {Scale = target})
        self.pressTweens[object] = tween
        tween:Play()
    end
end

function UI:press(object)
    buttonScale(self, object, 0.95, self.config.Feedback.Press)
end

function UI:release(object)
    buttonScale(self, object, 1, self.config.Feedback.Release)
end

local function stopBurst(self)
    self.burstAt = nil
    for _, spark in ipairs(self.particles) do spark.Visible = false end
end

local function startBurst(self, parent, position, now, radius)
    stopBurst(self)
    if self.reduced then return end
    self.burst.Parent = parent
    self.burst.Position = position
    self.burstRadius = radius
    self.burstAt = now
end

local function updateBurst(self, now)
    if not self.burstAt then return end
    local elapsed = math.clamp((now - self.burstAt) / 0.30, 0, 1)
    if elapsed >= 1 then
        stopBurst(self)
        return
    end
    local travel = self.burstRadius * (0.50 + 0.50 * easeOut(elapsed))
    for i, spark in ipairs(self.particles) do
        local angle = (i - 0.5) * math.pi / 4
        local extent = i % 2 == 0 and 1 or 0.84
        spark.Position = UDim2.fromOffset(math.cos(angle) * travel * extent, math.sin(angle) * travel * 0.57)
        spark.Size = UDim2.fromOffset(2, 5 - elapsed * 2)
        spark.Rotation = math.deg(angle) + 90
        spark.BackgroundTransparency = 0.1 + 0.9 * elapsed
        spark.Visible = true
    end
end

function UI:setReducedEffects(enabled)
    self.reduced = enabled
    if enabled then
        stopBurst(self)
        self.crestScale.Scale = 1
        self.resultPanelScale.Scale = 1
        self.calloutScale.Scale = 1
        self.counterAt = -math.huge
        for object, tween in pairs(self.pressTweens) do
            tween:Cancel()
            object.PressScale.Scale = 1
        end
    end
end

function UI:announce(content, now)
    self.lastCallout = now
    self.callout.Text = content:sub(1, 1):upper() .. content:sub(2):lower()
    self.callout.TextTransparency = 0
    self.callout.TextStrokeTransparency = 0.16
    self.calloutScale.Scale = self.reduced and 1 or 0.96
    if not self.result.Visible and (content == "PERFECT PARRY" or content == "PERFECT STRIKE") then
        startBurst(self, self.combat, UDim2.new(0.5, 0, 0, 125), now, 116)
    end
end

function UI:setSnapshot(snapshot)
    local changedMatch = not self.snapshot or self.snapshot.matchId ~= snapshot.matchId
    self.snapshot = snapshot
    local you = snapshot.you
    local rival = 3 - you
    for slot, index in ipairs({you, rival}) do
        local fighter = snapshot.fighters[index]
        local bar = self.health[slot]
        bar.name.Text = slot == 1 and "You" or snapshot.names[index]
        bar.label.Text = string.format("%d HP", fighter.hp)
        local size = UDim2.fromScale(math.clamp(fighter.hp / self.config.Health, 0, 1), 1)
        if changedMatch or bar.hp ~= fighter.hp then
            if bar.tween then bar.tween:Cancel() end
            bar.fill.Size = size
            if changedMatch or fighter.hp > bar.hp then
                bar.trail.Size = size
            else
                bar.tween = TweenService:Create(bar.trail, TweenInfo.new(self.config.Feedback.HealthTrail), {Size = size})
                bar.tween:Play()
            end
            bar.hp = fighter.hp
        end
    end
    if changedMatch then
        self.lastCallout = -math.huge
        self.counterAt = -math.huge
        self.hadCounter = false
        self.meterAmount = 0
        self.meterFrom = 0
        self.meterGoal = false
        self.meterAt = -math.huge
        stopBurst(self)
        self.knob.Position = UDim2.fromScale(0.5, 0.5)
    end
    self.mode.Text = snapshot.phase == "Overtime" and "Overtime" or snapshot.mode
    self.queue.Text = snapshot.queued and "Cancel queue" or "Duel queue"

    local finished = snapshot.phase == "Result"
    if finished ~= self.result.Visible then
        self.resultAt = snapshot.time
        self.combat.Visible = not finished
        self.result.Visible = finished
        self.shade.Visible = finished
        self.queue.Parent = finished and self.resultPanel or self.combat
        self.practice.Parent = finished and self.resultPanel or self.combat
        self.queue.Position = finished and UDim2.fromOffset(55, self.resultRow) or self.queuePos
        self.practice.Position = finished and UDim2.fromOffset(249, self.resultRow) or self.practicePos
        if finished then
            startBurst(self, self.resultPanel, UDim2.new(0.5, 0, 0, 39), snapshot.time, 45)
        end
    end
    if finished and snapshot.result then
        local result = snapshot.result
        local draw = result.winner == 0
        local won = not draw and result.winner == snapshot.fighters[you].id
        self.winCrest.Visible = won
        self.lossCrest.Visible = not (won or draw)
        self.drawCrest.Visible = draw
        self.resultTitle.Text = draw and "Draw" or (won and "Victory" or "Defeat")
        self.resultTitle.TextColor3 = cream
        self.resultReason.Text = result.reason == "Draw" and "Equal health at the final bell" or result.reason
        self.rivalScoreName.Text = snapshot.names[rival]
        self.scoreLeft.Text = string.format("%d HP", snapshot.fighters[you].hp)
        self.scoreRight.Text = string.format("%d HP", snapshot.fighters[rival].hp)
    end
end

local function defenseHint(face, cooldown, duration, instruction)
    face.progress.Visible = cooldown > 0
    if cooldown > 0 then
        face.progress.Progress.Size = UDim2.fromScale(math.clamp(1 - cooldown / duration, 0, 1), 1)
        face.hint.Text = string.format("%.1f s", math.ceil(cooldown * 10) / 10)
        face.hint.TextColor3 = dim
        face.title.TextColor3 = dim
    else
        face.hint.Text = instruction
        face.hint.TextColor3 = dim
        face.title.TextColor3 = cream
    end
end

function UI:step(now, heldAt, cancelled)
    local snapshot = self.snapshot
    if not snapshot then return end
    updateBurst(self, now)
    if snapshot.phase == "Result" then
        local elapsed = math.max(0, now - (self.resultAt or now))
        local enter = self.reduced and 1 or easeOut(elapsed / 0.16)
        self.resultPanelScale.Scale = 0.97 + 0.03 * enter
        self.shade.BackgroundTransparency = 1 - 0.46 * enter
        self.crestScale.Scale = self.reduced and 1 or 1 - 0.12 * (1 - easeOut(elapsed / 0.22))
        local expired = snapshot.mode == "Duel" and snapshot.result
            and snapshot.result.at and now - snapshot.result.at > 10
        self.rematch.Text = expired and "Offer expired" or (snapshot.rematch and "Waiting for rival" or "Rematch")
        self.rematch.Interactable = not expired and not snapshot.rematch
        return
    end

    local fighter = snapshot.fighters[snapshot.you]
    local countdown = snapshot.phase == "Countdown"
    local active = snapshot.phase == "Fight" or snapshot.phase == "Overtime"
    local time = math.ceil(math.max(0, (countdown and snapshot.starts or snapshot.ends) - now))
    self.timer.Text = countdown and tostring(time) or string.format("%d:%02d", math.floor(time / 60), time % 60)

    local counter = active and fighter.state == "CounterReady" and now <= fighter.counterUntil
    if counter and not self.hadCounter then self.counterAt = now end
    self.hadCounter = counter
    self.attack.Text = counter and "Counter" or "Attack"
    self.attackFace.glyph.Visible = not counter
    self.attackFace.counter.Visible = counter
    self.attackFace.title.TextColor3 = cream
    self.attackFace.hint.Text = counter and (self.touch and "Tap" or "Click") or (heldAt and "Release" or "Hold")
    self.counterTrack.Visible = counter
    if counter then
        self.counterFill.Size = UDim2.fromScale(math.clamp((fighter.counterUntil - now) / self.config.CounterWindow, 0, 1), 1)
        local progress = math.clamp((now - self.counterAt) / 0.16, 0, 1)
        local size = 62 + (self.reduced and 0 or 4 * math.sin(progress * math.pi))
        self.attackFace.counter.Size = UDim2.fromOffset(size, size)
        self.attackFace.counter.Position = UDim2.new(0.5, -size / 2, 0, 18 - (size - 62) / 2)
    end
    defenseHint(self.parryFace, math.max(0, fighter.parryReady - now), self.config.ParryCooldown, self.touch and "Tap" or "F")
    defenseHint(self.dodgeFace, math.max(0, fighter.dodgeReady - now), self.config.DodgeCooldown, self.touch and "Tap" or "Space")
    local preparing = active and heldAt ~= nil
    if preparing ~= self.meterGoal then
        self.meterFrom = self.meterAmount
        self.meterAt = now
        self.meterGoal = preparing
    end
    local meterProgress = self.reduced and 1 or easeOut((now - self.meterAt) / 0.09)
    self.meterAmount = self.meterFrom + ((preparing and 1 or 0) - self.meterFrom) * meterProgress
    self.meter.Visible = preparing or self.meterAmount > 0.01
    self.meter.GroupTransparency = 1 - self.meterAmount
    self.meter.Position = UDim2.new(0.5, -self.meter.Size.X.Offset / 2, 1, -102 + 5 * (1 - self.meterAmount))
    self.tipPanel.Visible = not self.meter.Visible
    if preparing then
        self.marker.Position = UDim2.fromScale(math.clamp((now - heldAt) / self.config.PrepareLimit, 0, 1), 0.5)
        self.meterLabel.Text = cancelled and "Release to cancel" or "Release in red · Swipe up to cancel"
    elseif countdown then
        self.tip.Text = "Get ready. Move on GO."
    elseif counter then
        self.tip.Text = "Your opening. Tap Counter."
    else
        local opponent = snapshot.fighters[3 - snapshot.you]
        local distance = math.sqrt((fighter.x - opponent.x)^2 + (fighter.z - opponent.z)^2)
        self.tip.Text = distance > self.config.Reach and "Move closer to reach your rival."
            or "Hold and release to strike."
    end
    local age = now - self.lastCallout
    local fx = self.config.Feedback
    local fade = math.clamp((age - fx.CalloutHold) / (fx.CalloutEnd - fx.CalloutHold), 0, 1)
    self.callout.TextTransparency = fade
    self.callout.TextStrokeTransparency = 0.16 + 0.84 * fade
    self.calloutScale.Scale = self.reduced and 1 or 0.96 + 0.04 * easeOut(age / 0.09)
end

return UI
