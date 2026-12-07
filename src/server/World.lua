local World = {}
local function part(parent,name,size,cf,color,material)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
    p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.CanTouch=false; p.Parent=parent
    return p
end
function World.create(origin, id)
    local model=Instance.new("Model"); model.Name="DuelCourt_"..id
    local function make(name,size,position,color,material)
        return part(model,name,size,CFrame.new(origin+position),color,material)
    end
    local sand=Color3.fromRGB(231,210,170)
    local clay=Color3.fromRGB(188,98,70)
    local wood=Color3.fromRGB(112,79,55)
    local green=Color3.fromRGB(123,155,85)
    make("Meadow",Vector3.new(46,1,46),Vector3.new(0,-0.6,0),green)
    local ring=make("TrainingRing",Vector3.new(1,32,32),Vector3.zero,sand)
    ring.Shape=Enum.PartType.Cylinder; ring.CFrame=CFrame.new(origin)*CFrame.Angles(0,0,math.pi/2)
    for i=0,31 do
        local angle=i*math.pi/16
        local p=make("RingBorder",Vector3.new(3.1,0.25,0.5),Vector3.new(math.sin(angle)*16,0.45,math.cos(angle)*16),clay)
        p.CFrame=CFrame.new(p.Position)*CFrame.Angles(0,angle,0)
    end
    for _,x in ipairs({-12,12}) do
        make("DojoPost",Vector3.new(0.8,8,0.8),Vector3.new(x,4,-19),wood)
    end
    make("GateBeam",Vector3.new(27,0.9,1.5),Vector3.new(0,7.6,-19),wood)
    make("TiledRoof",Vector3.new(29,0.8,4),Vector3.new(0,8.3,-19),clay)
    make("RoofRidge",Vector3.new(25,0.5,1.2),Vector3.new(0,8.9,-19),clay)
    for i=1,9 do
        local x=(i-5)*3
        make("RoofTile",Vector3.new(0.12,0.08,4.05),Vector3.new(x,8.75,-19),wood)
    end
    for _,x in ipairs({-20,20}) do
        for _,z in ipairs({-12,4,16}) do
            make("TreeTrunk",Vector3.new(0.8,4,0.8),Vector3.new(x,2,z),wood)
            local crown=make("TreeCrown",Vector3.new(4.5,4,4.5),Vector3.new(x,5,z),green)
            crown.CFrame=crown.CFrame*CFrame.Angles(0,0.4,0.2)
        end
    end
    for _,z in ipairs({-5,5}) do
        make("StartMark",Vector3.new(2,0.04,0.12),Vector3.new(0,0.53,z),clay)
    end
    model.Parent=workspace
    return model
end
return World
