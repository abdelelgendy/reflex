-- Procedural jointed presentation proxy. Production R15 animation assets come after M1 playtesting.
local Rig={}
Rig.__index=Rig
local function make(model,name,size,color)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color
    p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
    p.Material=Enum.Material.SmoothPlastic; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=model; return p
end
-- Costume geometry follows the existing pose anchors through rigid local welds.
-- Anchors keep their combat animation dimensions and never collide with the arena.
local function detail(anchor, name, size, color, offset, material, shape)
    local part = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    if shape == "Cylinder" then part.Shape = Enum.PartType.Cylinder end
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.CastShadow = size.Magnitude >= 0.8
    part.CFrame = anchor.CFrame * offset
    part.Parent = anchor
    local weld = Instance.new("Weld")
    weld.Part0, weld.Part1 = anchor, part
    weld.C0 = offset
    weld.Parent = part
    return part
end

local function strip(anchor, name, x0, y0, x1, y1, z, width, depth, tone, material)
    local dx, dy = x1 - x0, y1 - y0
    local offset = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, z)
        * CFrame.Angles(0, 0, -math.atan2(dx, dy))
    return detail(anchor, name, Vector3.new(width, math.sqrt(dx * dx + dy * dy), depth),
        tone, offset, material)
end

local inkDojo = {
    name = "Ink Dojo",
    robe = Color3.fromRGB(54, 57, 70), lapel = Color3.fromRGB(92, 94, 109),
    skirt = Color3.fromRGB(64, 66, 79), fold = Color3.fromRGB(86, 88, 102),
    sash = Color3.fromRGB(39, 40, 49), trim = Color3.fromRGB(91, 90, 101),
}
local jadeCourtyard = {
    name = "Jade Courtyard",
    robe = Color3.fromRGB(91, 124, 98), lapel = Color3.fromRGB(235, 221, 186),
    skirt = Color3.fromRGB(82, 113, 88), fold = Color3.fromRGB(119, 146, 111),
    sash = Color3.fromRGB(56, 79, 63), trim = Color3.fromRGB(207, 193, 146),
}

local function dress(parts, look)
    parts.Scarf.Transparency = 1
    -- Broad matte planes keep the collar and folds readable at duel-camera distance.
    local hair = parts.Hair
    detail(hair, "CrownLock", Vector3.new(0.48, 0.37, 0.83), Color3.fromRGB(63, 53, 48),
        CFrame.new(-0.15, 0.18, -0.04) * CFrame.Angles(0.14, -0.46, -0.15), nil, "Wedge")
    detail(hair, "TempleLock", Vector3.new(0.40, 0.37, 0.64), Color3.fromRGB(58, 49, 46),
        CFrame.new(0.46, 0.015, -0.12) * CFrame.Angles(-0.2, -0.29, -0.32), nil, "Wedge")
    detail(hair, "NapeLock", Vector3.new(0.47, 0.43, 0.53), Color3.fromRGB(69, 58, 51),
        CFrame.new(-0.27, -0.03, 0.43) * CFrame.Angles(0.32, 0.26, 2.8), nil, "Wedge")
    -- The short under-collar ends at the crossing; the over-collar runs to the sash.
    strip(parts.Torso, "UnderCollar", -0.36, 0.64, -0.015, 0.20, -0.439, 0.13, 0.047, look.lapel)
    strip(parts.Torso, "CrossCollar", 0.38, 0.64, -0.48, -0.60, -0.46, 0.14, 0.057, look.lapel)
    detail(parts.Torso, "BackCollar", Vector3.new(0.82, 0.13, 0.15), look.lapel,
        CFrame.new(0, 0.57, 0.375))
    detail(parts.Belt, "SashKnot", Vector3.new(0.32, 0.24, 0.15), look.fold,
        CFrame.new(-0.30, -0.015, -0.48) * CFrame.Angles(0, 0, -0.14))
    strip(parts.Waist, "SashEnd", -0.29, 0.38, -0.47, -0.40, -0.479, 0.16, 0.07, look.fold)
    -- These two short cloth ends also expose the waistline from the player's camera.
    strip(parts.Belt, "BackSashLeft", -0.24, 0.07, -0.42, -0.30, 0.495, 0.19, 0.105, look.fold)
    strip(parts.Belt, "BackSashRight", -0.22, 0.045, 0.04, -0.41, 0.504, 0.16, 0.095, look.fold)
    if look == jadeCourtyard then
        detail(parts.Belt, "JadeClasp", Vector3.new(0.075, 0.22, 0.22),
            Color3.fromRGB(147, 186, 145), CFrame.new(0.35, 0, -0.47)
            * CFrame.Angles(0, math.pi / 2, 0), Enum.Material.SmoothPlastic, "Cylinder")
    end
    for _, sideName in ipairs({"L", "R"}) do
        local sign = sideName == "L" and -1 or 1
        local forearm, thigh = parts[sideName.."Forearm"], parts[sideName.."Thigh"]
        local cuffHeight = look == jadeCourtyard and 0.25 or 0.12
        detail(forearm, "Cuff", Vector3.new(0.55, cuffHeight, 0.60), look.lapel,
            CFrame.new(0, -0.36 + cuffHeight / 2, 0))
        local panel = CFrame.new(sign * 0.026, -0.20, 0) * CFrame.Angles(0, 0, sign * 0.045)
        detail(thigh, "SplitRobe", Vector3.new(0.77, 1.40, 0.84), look.skirt, panel)
        detail(thigh, "FrontPleat", Vector3.new(0.085, 1.28, 0.025), look.fold,
            panel * CFrame.new(sign * 0.12, -0.03, -0.42))
        detail(thigh, "BackPleat", Vector3.new(0.085, 1.28, 0.025), look.fold,
            panel * CFrame.new(sign * 0.12, -0.03, 0.42))
        if look == jadeCourtyard then
            detail(thigh, "WovenHem", Vector3.new(0.775, 0.065, 0.847), look.trim,
                panel * CFrame.new(0, -0.625, 0))
        end
    end
end

local function fitKatana(parts)
    local blade, guard, grip = parts.Sword, parts.Guard, parts.Grip
    blade.Transparency, guard.Transparency = 1, 1
    local steel = Color3.fromRGB(185, 202, 217)
    local bright = Color3.fromRGB(229, 236, 240)
    local brass = Color3.fromRGB(187, 148, 81)
    local metal = Enum.Material.Metal
    grip.Color = Color3.fromRGB(49, 52, 77)
    -- All blade coordinates are relative to the existing 2.45-stud animation anchor.
    strip(blade, "BladeHeel", -0.046, -1.225, -0.033, 0.028, 0, 0.235, 0.105, steel, metal)
    strip(blade, "BladeBelly", -0.033, 0.015, 0.041, 0.896, 0, 0.224, 0.105, steel, metal)
    detail(blade, "BladeTip", Vector3.new(0.104, 0.355, 0.217), steel,
        CFrame.new(0.058, 1.047, 0) * CFrame.Angles(0, math.pi / 2, 0), metal, "Wedge")
    -- A bright edge wraps both faces; the colored plane stays readable when orbiting.
    strip(blade, "PolishedEdgeHeel", -0.147, -1.222, -0.134, 0.028, 0, 0.035, 0.111, bright, metal)
    strip(blade, "PolishedEdgeBelly", -0.134, 0.015, -0.058, 0.878, 0, 0.035, 0.111, bright, metal)
    detail(guard, "RoundTsuba", Vector3.new(0.135, 0.60, 0.45), brass,
        CFrame.Angles(0, 0, math.pi / 2), metal, "Cylinder")
    detail(grip, "Pommel", Vector3.new(0.065, 0.28, 0.265), brass,
        CFrame.new(0, -0.33, 0) * CFrame.Angles(0, 0, math.pi / 2), metal, "Cylinder")
    for _, y in ipairs({-0.225, 0.22}) do
        detail(grip, "GripBinding", Vector3.new(0.267, 0.05, 0.256), Color3.fromRGB(106, 107, 133),
            CFrame.new(0, y, 0) * CFrame.Angles(0, 0, -0.12))
    end
end

function Rig.new(id,side,parent)
    local self=setmetatable({id=id,parts={},position=nil,lastAttack=nil},Rig)
    self.model=Instance.new("Model"); self.model.Name="Fighter_"..id; self.model.Parent=parent
    local look = side == 1 and inkDojo or jadeCourtyard
    local cloth = look.robe
    self.model:SetAttribute("Outfit", look.name)
    self.model:SetAttribute("Weapon", "Silver Steel Katana")
    local dark=Color3.fromRGB(51,42,39); local skin=Color3.fromRGB(224,178,134)
    local specs={
        Torso={Vector3.new(1.65,1.25,0.85),cloth},Waist={Vector3.new(1.45,0.65,0.8),cloth},
        Belt={Vector3.new(1.7,0.22,0.93),look.sash},Head={Vector3.new(1.18,1.1,1.0),skin},
        Hair={Vector3.new(1.27,0.42,1.08),dark},Fringe={Vector3.new(0.65,0.38,0.2),dark},
        EyeL={Vector3.new(0.12,0.12,0.04),dark},EyeR={Vector3.new(0.12,0.12,0.04),dark},
        Sword={Vector3.new(0.36,2.45,0.16),Color3.fromRGB(233,224,196)},
        Guard={Vector3.new(0.85,0.18,0.36),Color3.fromRGB(179,141,75)},
        Grip={Vector3.new(0.26,0.7,0.25),dark},Scarf={Vector3.new(0.8,0.22,1.4),cloth},
    }
    for _,sideName in ipairs({"L","R"}) do
        specs[sideName.."UpperArm"]={Vector3.new(0.6,0.85,0.65),cloth}
        specs[sideName.."Forearm"]={Vector3.new(0.53,0.75,0.58),cloth}
        specs[sideName.."Hand"]={Vector3.new(0.5,0.4,0.5),skin}
        specs[sideName.."Thigh"]={Vector3.new(0.65,0.85,0.7),dark}
        specs[sideName.."Shin"]={Vector3.new(0.6,0.8,0.65),dark}
        specs[sideName.."Foot"]={Vector3.new(0.7,0.35,1.0),dark}
    end
    for name,spec in pairs(specs) do self.parts[name]=make(self.model,name,spec[1],spec[2]) end
    dress(self.parts, look)
    fitKatana(self.parts)
    return self
end
function Rig:render(fighter,opponent,origin,now,dt,freezeUntil)
    local target=origin+Vector3.new(fighter.x,0.5,fighter.z)
    local old=self.position or target
    self.position=old:Lerp(target,1-math.exp(-22*dt))
    local moving=(self.position-old).Magnitude/math.max(dt,0.001)>0.4
    local other=origin+Vector3.new(opponent.x,0.5,opponent.z)
    local direction=Vector3.new(other.X-self.position.X,0,other.Z-self.position.Z)
    if direction.Magnitude<0.01 then direction=Vector3.new(0,0,-1) end
    local base=CFrame.lookAt(self.position,self.position+direction)
    local poseTime=now
    if freezeUntil and now<freezeUntil then poseTime=self.lastPoseTime or now else self.lastPoseTime=now end
    if fighter.attack then self.lastAttack=fighter.attack end
    local right,left,lean=-0.3,-0.2,0
    local attack=self.lastAttack
    if attack and now >= attack.contact and now < freezeUntil then
        poseTime = attack.contact
    elseif attack and not fighter.attack and now < attack.contact and fighter.state == "Staggered" then
        self.lastAttack = nil
        attack = nil
    end
    if attack and poseTime<attack.contact+0.45 then
        local windup=attack.counter and 0.25 or 0.55
        local progress=math.clamp((poseTime-(attack.contact-windup))/windup,0,1)
        if poseTime<attack.contact then
            -- Finish the forward swing at contact so the pose hold has a readable silhouette.
            local anticipation = math.min(progress / 0.7, 1)
            local swing = math.clamp((progress - 0.7) / 0.3, 0, 1)
            swing = swing * swing * (3 - 2 * swing)
            right = -0.7 - 1.9 * anticipation + 3.55 * swing
            lean = -0.12 * anticipation + 0.26 * swing
        else
            local follow=math.clamp((poseTime-attack.contact)/0.45,0,1)
            right=0.95-1.25*follow; lean=0.14*(1-follow)
        end
        left=-0.75
    elseif fighter.state=="Preparing" then right=-1.2;left=-0.5
    elseif fighter.state=="Defending" or fighter.state=="CounterReady" then right=-1.5;left=-1.35
    elseif fighter.state=="Staggered" then lean=-0.24;right=-0.1 end
    -- While resting, angle the blade across the camera and carry the hand forward.
    -- The wrist and shoulder offsets reach zero before the existing contact pose.
    local guardTarget = fighter.state == "Neutral" and 1 or 0
    if fighter.state == "Preparing" then guardTarget = 0.30 end
    if fighter.state == "Defending" or fighter.state == "CounterReady" then guardTarget = 0.55 end
    self.guardBlend = self.guardBlend or guardTarget
    self.guardBlend += (guardTarget - self.guardBlend) * (1 - math.exp(-16 * dt))
    local guard = self.guardBlend
    if attack then
        local untilContact = attack.contact - poseTime
        if untilContact >= 0 then
            guard = math.min(guard, math.clamp((untilContact - 0.10) / 0.12, 0, 1))
        elseif untilContact > -0.45 then
            guard = 0
        end
    end
    right += 0.64 * guard
    if fighter.state=="Dodging" then lean=-0.30 end
    if fighter.hp<=0 then base=base*CFrame.new(0,0.3,0)*CFrame.Angles(0,0,1.25) end
    local torso=base*CFrame.new(0,2.7,0)*CFrame.Angles(lean,0,0)
    local function pose(name,cf) self.parts[name].CFrame=cf end
    pose("Torso",torso*CFrame.new(0,0.4,0)); pose("Waist",base*CFrame.new(0,2.15,0))
    pose("Belt",base*CFrame.new(0,2.45,0))
    local head=torso*CFrame.new(0,1.6,0)
    pose("Head",head);pose("Hair",head*CFrame.new(0,0.48,0.04))
    pose("Fringe",head*CFrame.new(-0.30,0.3,-0.5)*CFrame.Angles(0,0,-0.3))
    pose("EyeL",head*CFrame.new(-0.25,0.03,-0.515));pose("EyeR",head*CFrame.new(0.25,0.03,-0.515))
    pose("Scarf",torso*CFrame.new(0,0.95,0.75)*CFrame.Angles(0.2,0,0))
    for _,side in ipairs({{name="L",sign=-1,angle=left},{name="R",sign=1,angle=right}}) do
        local shoulder=torso*CFrame.new(side.sign*1.0,0.8,0)*CFrame.Angles(side.angle,0,side.sign*0.12)
        pose(side.name.."UpperArm",shoulder*CFrame.new(0,-0.35,0))
        local elbow=shoulder*CFrame.new(0,-0.77,0)*CFrame.Angles(-0.35,0,0)
        pose(side.name.."Forearm",elbow*CFrame.new(0,-0.3,0))
        local hand=elbow*CFrame.new(0,-0.78,0)
        pose(side.name.."Hand",hand)
        if side.name=="R" then
            local sword = hand * CFrame.Angles(-math.pi / 2 + 0.98 * guard, 0, 0)
                * CFrame.Angles(0, 0, -0.63 * guard)
            pose("Grip",sword);pose("Guard",sword*CFrame.new(0,0.38,0));pose("Sword",sword*CFrame.new(0,1.65,0))
        end
        local stride=moving and math.sin(poseTime*11)*0.25*side.sign or 0
        local hip=base*CFrame.new(side.sign*0.4,1.95,0)*CFrame.Angles(stride,0,0)
        pose(side.name.."Thigh",hip*CFrame.new(0,-0.4,0))
        pose(side.name.."Shin",hip*CFrame.new(0,-1.18,0))
        pose(side.name.."Foot",hip*CFrame.new(0,-1.7,-0.14))
    end
end
function Rig:destroy() self.model:Destroy() end
return Rig
