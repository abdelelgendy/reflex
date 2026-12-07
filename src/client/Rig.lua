-- Procedural jointed presentation proxy. Production R15 animation assets come after M1 playtesting.
local Rig={}
Rig.__index=Rig
local function make(model,name,size,color)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color
    p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
    p.Material=Enum.Material.SmoothPlastic; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=model; return p
end
function Rig.new(id,side,parent)
    local self=setmetatable({id=id,parts={},position=nil,lastAttack=nil},Rig)
    self.model=Instance.new("Model"); self.model.Name="Fighter_"..id; self.model.Parent=parent
    local cloth=side==1 and Color3.fromRGB(194,101,59) or Color3.fromRGB(76,82,119)
    local dark=Color3.fromRGB(51,42,39); local skin=Color3.fromRGB(224,178,134)
    local specs={
        Torso={Vector3.new(1.65,1.25,0.85),cloth},Waist={Vector3.new(1.45,0.65,0.8),cloth},
        Belt={Vector3.new(1.7,0.22,0.93),dark},Head={Vector3.new(1.18,1.1,1.0),skin},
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
            local sword=hand*CFrame.Angles(-math.pi/2,0,0)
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
