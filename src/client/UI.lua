local TweenService=game:GetService("TweenService")
local UI={}
local ink=Color3.fromRGB(51,42,39)
local cream=Color3.fromRGB(247,231,199)
local clay=Color3.fromRGB(188,98,70)
local gold=Color3.fromRGB(229,185,91)
local function create(class,props,parent)
    local object=Instance.new(class)
    for k,v in pairs(props) do object[k]=v end
    object.Parent=parent
    return object
end
local function corners(object,radius)
    create("UICorner",{CornerRadius=UDim.new(0,radius)},object)
end
local function outline(object,width,color)
    return create("UIStroke",{Thickness=width,Color=color or ink,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},object)
end
local function label(parent,name,text,size,position,dimensions)
    return create("TextLabel",{Name=name,Text=text,TextColor3=ink,TextSize=size,Font=Enum.Font.GothamBold,
        BackgroundTransparency=1,Position=position,Size=dimensions,TextWrapped=true},parent)
end
local function button(parent,name,text,position,dimensions,round)
    local b=create("TextButton",{Name=name,Text=text,TextColor3=ink,TextSize=22,
        Font=Enum.Font.GothamBold,BackgroundColor3=cream,BorderSizePixel=0,AutoButtonColor=false,
        Position=position,Size=dimensions,AnchorPoint=Vector2.new(0.5,0.5)},parent)
    corners(b,round and 100 or 14); outline(b,3)
    create("UIScale",{Name="PressScale",Scale=1},b)
    return b
end
function UI.new(playerGui,config)
    local self=setmetatable({}, {__index=UI})
    self.config = config
    self.gui=create("ScreenGui",{Name="ReflexRivalsHUD",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},playerGui)
    local holder=create("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},self.gui)
    self.canvas=create("Frame",{Name="SafeCanvas",Size=UDim2.fromOffset(1280,720),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundTransparency=1},holder)
    self.scale=create("UIScale",{Scale=1},self.canvas)
    local function resize() self.scale.Scale=math.min(holder.AbsoluteSize.X/1280,holder.AbsoluteSize.Y/720) end
    holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize); resize()
    self.health={}
    for i=1,2 do
        local frame=create("Frame",{Size=UDim2.fromOffset(330,77),Position=UDim2.new(i==1 and 0 or 1,i==1 and 36 or -36,0,26),AnchorPoint=Vector2.new(i==1 and 0 or 1,0),BackgroundColor3=cream,BorderSizePixel=0},self.canvas)
        corners(frame,14); outline(frame,2)
        local name=label(frame,"Name","FIGHTER",19,UDim2.fromOffset(14,6),UDim2.fromOffset(302,25))
        name.TextXAlignment=i==1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
        local track=create("Frame",{Size=UDim2.fromOffset(300,16),Position=UDim2.fromOffset(15,40),BackgroundColor3=ink,BorderSizePixel=0,ClipsDescendants=true},frame)
        corners(track,5)
        local trail=create("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=gold,BorderSizePixel=0},track)
        local fill=create("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=i==1 and Color3.fromRGB(119,153,85) or clay,BorderSizePixel=0},track)
        local hp=label(frame,"HP","100 / 100",11,UDim2.fromOffset(15,60),UDim2.fromOffset(300,14))
        self.health[i]={name=name,fill=fill,trail=trail,label=hp,hp=100}
    end
    self.timer=label(self.canvas,"Timer","03",34,UDim2.new(0.5,-70,0,28),UDim2.fromOffset(140,48))
    self.mode=label(self.canvas,"Mode","PRACTICE",14,UDim2.new(0.5,-100,0,76),UDim2.fromOffset(200,24))
    self.tip=label(self.canvas,"Tip","Hold ATTACK. Release in the gold zone.",20,UDim2.new(0.5,-290,0,107),UDim2.fromOffset(580,35))
    self.queue=button(self.canvas,"Queue","DUEL QUEUE",UDim2.fromOffset(138,161),UDim2.fromOffset(204,64))
    self.practice=button(self.canvas,"Practice","PRACTICE",UDim2.fromOffset(343,161),UDim2.fromOffset(176,64))
    self.lowFX=button(self.canvas,"LowFX","FX: FULL",UDim2.new(1,-132,0,161),UDim2.fromOffset(190,64))
    self.attack=button(self.canvas,"Attack","ATTACK\nHOLD / RELEASE",UDim2.new(1,-112,1,-115),UDim2.fromOffset(140,140),true)
    self.attack.TextSize=21
    self.counterTrack=create("Frame",{Name="CounterWindow",Visible=false,BorderSizePixel=0,
        BackgroundColor3=ink,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.73),
        Size=UDim2.fromScale(0.58,0.045)},self.attack)
    self.counterFill=create("Frame",{BorderSizePixel=0,BackgroundColor3=cream,
        Size=UDim2.fromScale(1,1)},self.counterTrack)
    self.parry=button(self.canvas,"Parry","PARRY\n[F]",UDim2.new(1,-270,1,-106),UDim2.fromOffset(118,118),true)
    self.dodge=button(self.canvas,"Dodge","DODGE\n[SPACE]",UDim2.new(1,-407,1,-98),UDim2.fromOffset(112,112),true)
    self.dodge.TextSize=18
    self.stick=button(self.canvas,"Move","",UDim2.fromOffset(122,608),UDim2.fromOffset(156,156),true)
    self.stick.BackgroundTransparency=0.35
    self.knob=create("Frame",{Size=UDim2.fromOffset(62,62),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundColor3=cream,BorderSizePixel=0,Active=false},self.stick)
    corners(self.knob,100); outline(self.knob,2)
    label(self.canvas,"MoveHint","MOVE / WASD",15,UDim2.fromOffset(35,690),UDim2.fromOffset(174,22))
    self.meter=create("Frame",{Name="TimingMeter",Visible=false,Size=UDim2.fromOffset(310,80),AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,-55,1,-66),BackgroundColor3=cream,BorderSizePixel=0},self.canvas)
    corners(self.meter,12); outline(self.meter,2)
    self.meterLabel=label(self.meter,"MeterLabel","RELEASE IN GOLD",16,UDim2.fromOffset(8,6),UDim2.fromOffset(294,24))
    local track=create("Frame",{Position=UDim2.fromOffset(15,40),Size=UDim2.fromOffset(280,20),BackgroundColor3=Color3.fromRGB(182,170,151),BorderSizePixel=0},self.meter)
    create("Frame",{Position=UDim2.fromScale(0.35/0.9,0),Size=UDim2.fromScale(0.40/0.9,1),BackgroundColor3=Color3.fromRGB(161,177,129),BorderSizePixel=0},track)
    create("Frame",{Position=UDim2.fromScale(0.48/0.9,0),Size=UDim2.fromScale(0.14/0.9,1),BackgroundColor3=gold,BorderSizePixel=0},track)
    self.marker=create("Frame",{Size=UDim2.fromOffset(5,30),Position=UDim2.fromScale(0,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=ink,BorderSizePixel=0},track)
    self.callout=label(self.canvas,"Outcome","",30,UDim2.new(0.5,-220,0,207),UDim2.fromOffset(440,58))
    self.callout.TextStrokeColor3=cream; self.callout.TextStrokeTransparency=0.15
    self.calloutScale=create("UIScale",{Scale=1},self.callout)
    self.result=create("Frame",{Name="Results",Visible=false,Size=UDim2.fromOffset(520,276),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=cream,BorderSizePixel=0,ZIndex=5},self.canvas)
    corners(self.result,20); outline(self.result,3)
    self.resultTitle=label(self.result,"ResultTitle","MATCH COMPLETE",32,UDim2.fromOffset(20,24),UDim2.fromOffset(480,50))
    self.resultReason=label(self.result,"Reason","",18,UDim2.fromOffset(20,83),UDim2.fromOffset(480,42))
    self.rematch=button(self.result,"Rematch","REMATCH",UDim2.fromOffset(260,178),UDim2.fromOffset(300,70))
    self.resultHint=label(self.result,"ResultHint","Practice and duel queue stay available above.",15,UDim2.fromOffset(20,235),UDim2.fromOffset(480,24))
    self.lastCallout=0; self.snapshot=nil
    return self
end
function UI:press(button)
    TweenService:Create(button.PressScale,TweenInfo.new(0.06),{Scale=0.94}):Play()
end
function UI:release(button)
    TweenService:Create(button.PressScale,TweenInfo.new(0.09),{Scale=1}):Play()
end
function UI:announce(text,now)
    self.callout.Text=text; self.callout.TextTransparency=0; self.callout.TextStrokeTransparency=0.15
    self.lastCallout=now; self.calloutScale.Scale=1.04
end
function UI:setSnapshot(snapshot)
    self.snapshot=snapshot
    local indices={snapshot.you,3-snapshot.you}
    for slot,index in ipairs(indices) do
        local data=snapshot.fighters[index]; local bar=self.health[slot]
        bar.name.Text=slot==1 and "YOU" or snapshot.names[index]
        bar.label.Text=data.hp.." / 100"
        bar.fill.Size=UDim2.fromScale(data.hp/100,1)
        if data.hp~=bar.hp then
            if bar.tween then bar.tween:Cancel() end
            bar.tween=TweenService:Create(bar.trail,TweenInfo.new(0.25),{Size=bar.fill.Size}); bar.tween:Play()
            bar.hp=data.hp
        end
    end
    self.mode.Text=string.upper(snapshot.mode)..(snapshot.phase=="Overtime" and " / OVERTIME" or "")
    self.queue.Text=snapshot.queued and "WAITING • CANCEL" or "DUEL QUEUE"
    self.result.Visible=snapshot.phase=="Result"
    if snapshot.result then
        local won=snapshot.result.winner==snapshot.fighters[snapshot.you].id
        self.resultTitle.Text=snapshot.result.winner==0 and "DRAW" or (won and "VICTORY" or "GOOD DUEL")
        self.resultReason.Text=snapshot.result.reason.."  •  "..(won and "Keep your timing sharp." or "Read the wind-up. Try the parry again.")
        self.rematch.Text=snapshot.rematch and "WAITING FOR RIVAL" or "REMATCH"
    end
end
function UI:step(now,heldAt,cancelled)
    local s=self.snapshot
    if not s then return end
    local f=s.fighters[s.you]
    if s.phase=="Result" and s.mode=="Duel" and now-(s.result.at or now)>10 then
        self.rematch.Text="OFFER EXPIRED"
    end
    local active=s.phase=="Fight" or s.phase=="Overtime"
    local remaining=s.phase=="Countdown" and math.max(0,s.starts-now) or math.max(0,s.ends-now)
    self.timer.Text=string.format("%02d",math.ceil(remaining))
    local counter=active and f.state=="CounterReady" and now<=f.counterUntil
    self.counterTrack.Visible=counter
    if counter then
        self.counterFill.Size=UDim2.fromScale(math.clamp((f.counterUntil-now)/self.config.CounterWindow,0,1),1)
    end
    self.attack.Text=counter and "COUNTER!" or "ATTACK\nHOLD / RELEASE"
    self.attack.BackgroundColor3=counter and gold or cream
    local pr=math.max(0,f.parryReady-now)
    local dr=math.max(0,f.dodgeReady-now)
    self.parry.Text=pr>0 and string.format("PARRY\n%.1fs",pr) or "PARRY\n[F]"
    self.dodge.Text=dr>0 and string.format("DODGE\n%.1fs",dr) or "DODGE\n[SPACE]"
    self.parry.BackgroundColor3=pr>0 and Color3.fromRGB(194,183,163) or cream
    self.dodge.BackgroundColor3=dr>0 and Color3.fromRGB(194,183,163) or cream
    self.meter.Visible=heldAt~=nil and active
    if heldAt then
        self.marker.Position=UDim2.fromScale(math.clamp((now-heldAt)/0.9,0,1),0.5)
        self.meterLabel.Text=cancelled and "RELEASE TO CANCEL" or "RELEASE IN GOLD • DRAG UP TO CANCEL"
        self.meterLabel.TextSize=cancelled and 16 or 12
    end
    if s.phase=="Countdown" then self.tip.Text="Get ready. Approach your rival after GO."
    elseif counter then self.tip.Text="PERFECT PARRY — tap COUNTER now!"
    elseif s.phase=="Result" then self.tip.Text="One more duel?"
    else
        local o=s.fighters[3-s.you]
        local d=math.sqrt((f.x-o.x)^2+(f.z-o.z)^2)
        self.tip.Text=d>7 and "Move closer — your sword reaches 7 studs." or "Hold and release to strike. Tap PARRY just before contact."
    end
    local age=now-self.lastCallout
    local fade=math.clamp((age-0.18)/0.27,0,1)
    self.callout.TextTransparency=fade; self.callout.TextStrokeTransparency=0.15+0.85*fade
    self.calloutScale.Scale=1+0.04*math.max(0,1-age/0.12)
end
return UI
